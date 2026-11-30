#!/usr/bin/env bash
# Install (or remove) the cron jobs: check every 10 min, clean up daily at 3:17.
#   .agents/install-cron.sh             # install / refresh
#   .agents/install-cron.sh --uninstall
set -euo pipefail
. "$(dirname "$0")/config.sh"

TAG="# agent-swarm:$REPO_NAME"
current="$(crontab -l 2>/dev/null | grep -v "$TAG" || true)"

if [ "${1:-}" = "--uninstall" ]; then
  printf '%s\n' "$current" | sed '/^$/d' | crontab -
  echo "removed cron jobs for $REPO_NAME"; exit 0
fi

new="$current
*/10 * * * * cd '$REPO_ROOT' && ./.agents/check-agents.sh >> .agents/logs/cron.log 2>&1 $TAG
17 3 * * * cd '$REPO_ROOT' && ./.agents/cleanup.sh >> .agents/logs/cron.log 2>&1 $TAG"
printf '%s\n' "$new" | sed '/^$/d' | crontab -

echo "installed:"; crontab -l | grep "$TAG"
