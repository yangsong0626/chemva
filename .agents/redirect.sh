#!/usr/bin/env bash
# Type a message into a running agent without killing it.
#   .agents/redirect.sh <task-id> "Stop. Focus on the scatter plot first, not the PPT export."
set -euo pipefail
. "$(dirname "$0")/config.sh"

[ $# -ge 2 ] || { sed -n '2,3p' "$0"; exit 1; }
ID="$1"; shift
SESSION="$(session_name "$ID")"
tmux has-session -t "$SESSION" 2>/dev/null || { echo "no running session for $ID"; exit 1; }

# Literal text, then Enter as a separate key so the agent's input box submits it
tmux send-keys -t "$SESSION" -l "$*"
sleep 0.3
tmux send-keys -t "$SESSION" Enter
echo "sent to $SESSION"
