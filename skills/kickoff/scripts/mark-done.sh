#!/usr/bin/env bash
# agent-kickoff: mark the current git repo as onboarded, so the session hook
# stops offering the kickoff skill here. Shared by Claude Code and Codex.
#   mark-done.sh          mark the repo that contains the current directory
#   mark-done.sh --undo   offer kickoff again for this repo
set -u
STATE_DIR="${AGENT_KICKOFF_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/agent-kickoff}"

root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "agent-kickoff: not a git repository" >&2; exit 1; }
key=$(printf '%s' "$root" | tr '/ ' '%_')   # must match hooks/session-start.sh

if [[ "${1:-}" == "--undo" ]]; then
  rm -f "$STATE_DIR/$key.done"
  echo "agent-kickoff: kickoff will be offered again for $root"
  exit 0
fi

mkdir -p "$STATE_DIR"
printf '%s\t%s\n' "$root" "$(date +%F)" > "$STATE_DIR/$key.done"
echo "agent-kickoff: marked $root as onboarded"
