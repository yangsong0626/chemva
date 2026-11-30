# Shared settings for the agent swarm. Sourced by every script; don't run directly.
# Personal overrides (tokens, models) go in .agents/.env, which git ignores.
# Written for macOS's bash 3.2, so no bash-4 features.

# cron starts with a bare PATH; add the usual places tmux/gh/claude/codex live
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$HOME/.npm-global/bin:$HOME/bin"

SWARM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Main checkout (not a worktree), even if a script is called from inside one
REPO_ROOT="$(cd "$(git -C "$SWARM_DIR" rev-parse --path-format=absolute --git-common-dir)/.." && pwd)"
REPO_NAME="$(basename "$REPO_ROOT")"
SWARM_DIR="$REPO_ROOT/.agents"

[ -f "$SWARM_DIR/.env" ] && . "$SWARM_DIR/.env"

WORKTREE_ROOT="${WORKTREE_ROOT:-$(dirname "$REPO_ROOT")/${REPO_NAME}-worktrees}"
REGISTRY="$SWARM_DIR/active-tasks.json"
LOG_DIR="$SWARM_DIR/logs"
BASE_BRANCH="${BASE_BRANCH:-main}"

MAX_ATTEMPTS="${MAX_ATTEMPTS:-3}"        # respawns before giving up and pinging you
STALL_MINUTES="${STALL_MINUTES:-30}"     # no terminal output for this long -> ping you

# Agent commands. Full permissions, so only use this on side-project repos.
CLAUDE_CMD="${CLAUDE_CMD:-claude --dangerously-skip-permissions}"
CODEX_CMD="${CODEX_CMD:-codex --dangerously-bypass-approvals-and-sandbox}"
CLAUDE_MODEL="${CLAUDE_MODEL:-}"         # empty = your Claude Code default
CODEX_MODEL="${CODEX_MODEL:-}"           # empty = your Codex default

# Optional command run in a fresh worktree (Chemva is static, so nothing by default)
SETUP_CMD="${SETUP_CMD:-}"

PY="${PY:-python3}"
reg() { "$PY" "$SWARM_DIR/lib/registry.py" "$REGISTRY" "$@"; }

mkdir -p "$LOG_DIR"

ts() { date "+%Y-%m-%d %H:%M:%S"; }

# Telegram if configured, else a macOS notification; always logged.
notify() {
  msg="$1"
  echo "[$(ts)] NOTIFY: $msg" >> "$LOG_DIR/notify.log"
  echo "NOTIFY: $msg"
  if [ -n "${TELEGRAM_BOT_TOKEN:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ]; then
    curl -s -m 15 "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
      --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
      --data-urlencode "text=[${REPO_NAME}] ${msg}" > /dev/null || true
  elif command -v osascript > /dev/null 2>&1; then
    esc=$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g')
    osascript -e "display notification \"$esc\" with title \"${REPO_NAME} agents\"" || true
  fi
}

session_name() { echo "agent-$1"; }
