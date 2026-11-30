#!/usr/bin/env bash
# Remove worktrees, local branches and tmux sessions for finished tasks.
#   .agents/cleanup.sh            # merged + closed tasks (cron runs this daily)
#   .agents/cleanup.sh <task-id>  # one task, whatever its status (e.g. to abandon it)
# Needs permission to delete files in the repo's parent folder.
set -uo pipefail
. "$(dirname "$0")/config.sh"

if [ $# -ge 1 ]; then IDS="$*"; else IDS="$(reg ids merged closed)"; fi

for id in $IDS; do
  wt="$(reg get "$id" worktree)"; branch="$(reg get "$id" branch)"
  tmux kill-session -t "$(session_name "$id")" 2>/dev/null || true
  if [ -n "$wt" ] && [ -d "$wt" ]; then
    git -C "$REPO_ROOT" worktree remove --force "$wt" && echo "removed worktree $wt"
  fi
  if [ -n "$branch" ]; then git -C "$REPO_ROOT" branch -D "$branch" >/dev/null 2>&1 && echo "deleted local branch $branch"; fi
  reg remove "$id"
  rm -f "$LOG_DIR/$id.exit"
  echo "cleaned $id (log kept at .agents/logs/$id.log)"
done
git -C "$REPO_ROOT" worktree prune
