#!/usr/bin/env bash
# Runs inside the tmux session. Launches the agent interactively with the task
# prompt, so you (or the monitor) can type into it mid-task with tmux send-keys.
set -uo pipefail
. "$(dirname "$0")/config.sh"

ID="$1"
AGENT="$(reg get "$ID" agent)"
PROMPT_FILE="$(reg get "$ID" promptFile)"
PROMPT="$(cat "$PROMPT_FILE")"

echo "[$(ts)] starting $AGENT for $ID (attempt $(reg get "$ID" attempts))"

CMD="$(reg get "$ID" agentCmd)"     # saved by spawn.sh
$CMD "$PROMPT"
code=$?

echo "[$(ts)] $AGENT exited with code $code"
echo "$code" > "$LOG_DIR/$ID.exit"
