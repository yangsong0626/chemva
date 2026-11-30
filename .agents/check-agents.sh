#!/usr/bin/env bash
# The babysitter. cron runs this every 10 minutes (see install-cron.sh).
# Pure shell + gh: it never calls an LLM, so it costs no tokens. For each active task:
#   - PR merged/closed            -> mark it, stop watching
#   - PR open, CI failing/conflict -> tell the agent to fix it (or respawn it)
#   - PR open, CI pending          -> wait
#   - PR open, CI green (or no CI) -> ping you once: ready to review
#   - no PR, agent exited          -> respawn with the reason added to the prompt
#   - no PR, terminal silent for STALL_MINUTES -> ping you once (it's probably asking something)
# After MAX_ATTEMPTS respawns it stops and pings you instead.
set -uo pipefail
. "$(dirname "$0")/config.sh"

LOCK="$SWARM_DIR/.check.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  # stale lock from a crashed run?
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +30 2>/dev/null)" ]; then rmdir "$LOCK"; mkdir "$LOCK"; else exit 0; fi
fi
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

log() { echo "[$(ts)] $*"; }

# Read one field from a JSON object on stdin
jf() { "$PY" -c 'import json,sys
try: d=json.load(sys.stdin)
except Exception: d={}
if isinstance(d,list): d=d[0] if d else {}
v=d.get(sys.argv[1],"")
print("" if v is None else v)' "$1"; }

start_session() {   # (re)launch the agent for $1 in its existing worktree
  local id="$1" session wt
  session="$(session_name "$id")"; wt="$(reg get "$id" worktree)"
  tmux kill-session -t "$session" 2>/dev/null || true
  tmux new-session -d -s "$session" -x 220 -y 50 -c "$wt" "'$SWARM_DIR/run-agent.sh' '$id'"
  tmux pipe-pane -t "$session" -o "cat >> '$LOG_DIR/$id.log'"
}

handle_failure() {  # $1 id, $2 reason
  local id="$1" reason="$2" attempts session pf
  attempts=$(( $(reg get "$id" attempts) + 1 ))
  session="$(session_name "$id")"
  if [ "$attempts" -gt "$MAX_ATTEMPTS" ]; then
    reg set "$id" status=failed note="gave up: $reason"
    notify "❌ $id needs you: $reason (tried $MAX_ATTEMPTS times). tmux attach -t $session"
    return
  fi
  reg set "$id" attempts="$attempts" status=running note="retry: $reason" paneChangedAt="$(date +%s)"
  if tmux has-session -t "$session" 2>/dev/null; then
    log "$id: nudging live agent: $reason"
    tmux send-keys -t "$session" -l "Monitor: $reason. Fix this on branch $(reg get "$id" branch), push, and make sure the PR checks pass."
    sleep 0.3; tmux send-keys -t "$session" Enter
  else
    log "$id: respawning (attempt $attempts): $reason"
    pf="$(reg get "$id" promptFile)"
    {
      echo
      echo "## Retry $attempts: the previous attempt failed"
      echo
      echo "Reason: $reason"
      echo "The branch may already contain work from the earlier attempt. Run git log and git status first and continue from there instead of starting over."
    } >> "$pf"
    start_session "$id"
  fi
}

check_task() {
  local id="$1" branch session pr num state url sha mergeable checks fails pending now hash oldhash changed
  branch="$(reg get "$id" branch)"; session="$(session_name "$id")"

  pr="$(gh pr list --head "$branch" --state all --limit 1 \
        --json number,state,url,headRefOid,mergeable 2>/dev/null || echo '[]')"
  num="$(echo "$pr" | jf number)"

  if [ -n "$num" ]; then
    state="$(echo "$pr" | jf state)"; url="$(echo "$pr" | jf url)"
    sha="$(echo "$pr" | jf headRefOid)"; mergeable="$(echo "$pr" | jf mergeable)"
    [ "$(reg get "$id" pr)" = "$num" ] || reg set "$id" pr="$num" prUrl="$url"

    case "$state" in
      MERGED) reg set "$id" status=merged note="merged" completedAt="$(date +%s)"; log "$id: merged"; return;;
      CLOSED) reg set "$id" status=closed note="PR closed without merge"; log "$id: closed"; return;;
    esac

    # Each failing commit is handled once, so the agent gets time to push a fix
    if [ "$mergeable" = "CONFLICTING" ]; then
      if [ "$(reg get "$id" handledFailSha)" != "$sha" ]; then
        reg set "$id" handledFailSha="$sha"
        handle_failure "$id" "PR #$num has merge conflicts with $BASE_BRANCH; rebase onto origin/$BASE_BRANCH"
      fi
      return
    fi

    checks="$(gh pr checks "$num" --json name,bucket 2>/dev/null || true)"
    fails="$(echo "${checks:-[]}" | "$PY" -c 'import json,sys
try: c=json.load(sys.stdin)
except Exception: c=[]
print(", ".join(x["name"] for x in c if x.get("bucket") in ("fail","cancel")))')"
    pending="$(echo "${checks:-[]}" | "$PY" -c 'import json,sys
try: c=json.load(sys.stdin)
except Exception: c=[]
print(sum(1 for x in c if x.get("bucket")=="pending"))')"

    if [ -n "$fails" ]; then
      if [ "$(reg get "$id" handledFailSha)" != "$sha" ]; then
        reg set "$id" handledFailSha="$sha"
        handle_failure "$id" "CI failed on PR #$num: $fails (see: gh pr checks $num)"
      fi
    elif [ "${pending:-0}" -gt 0 ] || [ "$mergeable" = "UNKNOWN" ]; then
      reg set "$id" status=pr_open note="PR #$num, CI running"
    else
      if [ "$(reg get "$id" readySha)" != "$sha" ]; then
        reg set "$id" status=ready readySha="$sha" note="ready for review"
        if [ -z "$checks" ] || [ "$checks" = "[]" ]; then extra=" (no CI on this repo yet)"; else extra=""; fi
        notify "✅ $id: PR #$num ready for review$extra $url"
      fi
    fi
    return
  fi

  # No PR yet
  if ! tmux has-session -t "$session" 2>/dev/null; then
    handle_failure "$id" "agent exited without opening a PR (exit code $(cat "$LOG_DIR/$id.exit" 2>/dev/null || echo '?'))"
    return
  fi

  # Alive but silent? Hash the visible screen; unchanged for a long time = waiting on something
  now="$(date +%s)"
  hash="$(tmux capture-pane -p -t "$session" -S -60 2>/dev/null | cksum | cut -d' ' -f1)"
  oldhash="$(reg get "$id" paneHash)"
  if [ "$hash" != "$oldhash" ]; then
    reg set "$id" paneHash="$hash" paneChangedAt="$now" stallNotified=false
  else
    changed="$(reg get "$id" paneChangedAt)"; changed="${changed:-$now}"
    if [ $(( (now - changed) / 60 )) -ge "$STALL_MINUTES" ] && [ "$(reg get "$id" stallNotified)" != "True" ]; then
      reg set "$id" stallNotified=true note="quiet for ${STALL_MINUTES}+ min"
      notify "⏸ $id has been quiet for ${STALL_MINUTES}+ min with no PR. Probably waiting on you: tmux attach -t $session"
    fi
  fi
}

command -v gh >/dev/null || { notify "check-agents: gh CLI not found on PATH"; exit 1; }

for id in $(reg ids running pr_open ready); do
  check_task "$id"
done
