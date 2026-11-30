#!/usr/bin/env bash
# Start a coding agent on its own branch + worktree + tmux session.
#
#   .agents/spawn.sh <task-id> <claude|codex> "what to do"
#   .agents/spawn.sh <task-id> <claude|codex> -f path/to/task.md
#
# task-id: lowercase letters, digits, dashes (e.g. fix-scatter-legend)
set -euo pipefail
. "$(dirname "$0")/config.sh"

usage() { sed -n '2,7p' "$0"; exit 1; }
[ $# -ge 3 ] || usage

ID="$1"; AGENT="$2"; shift 2
case "$ID" in *[!a-z0-9-]*|"") echo "task-id must be lowercase letters, digits and dashes"; exit 1;; esac
case "$AGENT" in claude|codex) ;; *) echo "agent must be claude or codex"; exit 1;; esac

if [ "$1" = "-f" ]; then
  [ -f "${2:-}" ] || { echo "no such file: ${2:-}"; exit 1; }
  TASK="$(cat "$2")"
else
  TASK="$*"
fi

BRANCH="feat/$ID"
WT="$WORKTREE_ROOT/$ID"
SESSION="$(session_name "$ID")"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "tmux session $SESSION already exists. Attach with: tmux attach -t $SESSION"; exit 1
fi

# 1. Worktree on a fresh branch from the latest base
mkdir -p "$WORKTREE_ROOT"
git -C "$REPO_ROOT" fetch -q origin "$BASE_BRANCH" 2>/dev/null || echo "(fetch failed, using local $BASE_BRANCH)"
if git -C "$REPO_ROOT" rev-parse -q --verify "origin/$BASE_BRANCH" >/dev/null; then BASE_REF="origin/$BASE_BRANCH"; else BASE_REF="$BASE_BRANCH"; fi

if [ -d "$WT" ]; then
  echo "reusing existing worktree $WT"
elif git -C "$REPO_ROOT" rev-parse -q --verify "$BRANCH" >/dev/null; then
  git -C "$REPO_ROOT" worktree add -q "$WT" "$BRANCH"
else
  git -C "$REPO_ROOT" worktree add -q "$WT" -b "$BRANCH" "$BASE_REF"
fi
if [ -n "$SETUP_CMD" ]; then (cd "$WT" && eval "$SETUP_CMD"); fi

# 2. Prompt = task + house rules + definition of done
PROMPT_FILE="$LOG_DIR/$ID.prompt.md"
{
  echo "# Task: $ID"
  echo
  echo "$TASK"
  echo
  sed -e "s#{{BRANCH}}#$BRANCH#g" -e "s#{{BASE}}#$BASE_BRANCH#g" "$SWARM_DIR/prompts/definition-of-done.md"
} > "$PROMPT_FILE"

# 3. Register before launching so the monitor sees it right away.
#    The exact command is saved, because tmux sessions don't inherit this shell's env.
if [ "$AGENT" = claude ]; then CMD="$CLAUDE_CMD${CLAUDE_MODEL:+ --model $CLAUDE_MODEL}"; else CMD="$CODEX_CMD${CODEX_MODEL:+ --model $CODEX_MODEL}"; fi
reg add "$ID" agent="$AGENT" agentCmd="$CMD" branch="$BRANCH" worktree="$WT" tmuxSession="$SESSION" \
  description="$(printf '%s' "$TASK" | head -n1 | cut -c1-100)" \
  promptFile="$PROMPT_FILE" paneChangedAt="$(date +%s)"

# 4. Launch in tmux with the whole terminal logged
tmux new-session -d -s "$SESSION" -x 220 -y 50 -c "$WT" "'$SWARM_DIR/run-agent.sh' '$ID'"
tmux pipe-pane -t "$SESSION" -o "cat >> '$LOG_DIR/$ID.log'"

echo "Started $AGENT on $BRANCH"
echo "  worktree:  $WT"
echo "  watch:     tmux attach -t $SESSION    (detach: Ctrl-b then d)"
echo "  redirect:  .agents/redirect.sh $ID \"Stop. Do X instead.\""
echo "  status:    .agents/status.sh"
