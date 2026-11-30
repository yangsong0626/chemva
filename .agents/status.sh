#!/usr/bin/env bash
# One-line-per-task overview.  Add -v to see the full JSON.
. "$(dirname "$0")/config.sh"
if [ "${1:-}" = "-v" ]; then cat "$REGISTRY" 2>/dev/null || echo "[]"; else reg table; fi
