#!/usr/bin/env bash
# agent-kickoff stack toggle: enable or disable Claude Code plugins for THIS repo only.
#   toggle.sh disable <plugin@marketplace>...   e.g. toggle.sh disable vercel@claude-plugins-official
#   toggle.sh enable  <plugin@marketplace>...
#   toggle.sh status                             changes made here by agent-kickoff
#   toggle.sh undo                               remove those changes (plugins inherit your global setting again)
#
# Uses `claude plugin <enable|disable> --scope local`, which writes .claude/settings.local.json in the
# repo: personal, never committed. If git does not already ignore that file, it is added to
# .git/info/exclude (local to your clone, never committed). Every change is recorded in
# $AGENT_KICKOFF_STATE_DIR/stack/ so undo restores exactly what was there before.
# The agent runs this only after the user said yes.
set -euo pipefail
STATE_DIR="${AGENT_KICKOFF_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/agent-kickoff}"
action="${1:-}"; shift || true

root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "agent-kickoff: not a git repository" >&2; exit 1; }
cd "$root"
key=$(printf '%s' "$root" | tr '/ ' '%_')
LOG="$STATE_DIR/stack/$key.log"
LOCAL=".claude/settings.local.json"

keep_out_of_git() {
  if ! git check-ignore -q "$LOCAL" 2>/dev/null; then
    exclude="$(git rev-parse --git-path info/exclude)"
    mkdir -p "$(dirname "$exclude")"
    printf '%s\n' "/$LOCAL" >> "$exclude"
    echo "  - added /$LOCAL to $exclude so it is never committed"
  fi
}

case "$action" in
  enable|disable)
    [[ $# -gt 0 ]] || { echo "usage: toggle.sh $action <plugin@marketplace>..." >&2; exit 2; }
    command -v claude >/dev/null 2>&1 || { echo "agent-kickoff: the claude command was not found" >&2; exit 1; }
    for id in "$@"; do
      [[ "$id" =~ ^[A-Za-z0-9._-]+@[A-Za-z0-9._-]+$ ]] || { echo "agent-kickoff: not a plugin id: $id" >&2; exit 2; }
    done
    mkdir -p "$(dirname "$LOG")"
    for id in "$@"; do
      claude plugin "$action" "$id" --scope local >/dev/null
      printf '%s\t%s\t%s\n' "$action" "$id" "$(date +%F)" >> "$LOG"
      echo "  - ${action}d $id for this repo only"
    done
    keep_out_of_git
    echo "Run /reload-plugins (or start a new session) for this to take effect. Undo: toggle.sh undo"
    ;;
  status)
    if [[ -s "$LOG" ]]; then echo "agent-kickoff changes in $root:"; cat "$LOG"
    else echo "No changes by agent-kickoff in $root."; fi
    ;;
  undo)
    [[ -s "$LOG" ]] || { echo "No changes by agent-kickoff in $root."; exit 0; }
    if [[ -f "$LOCAL" ]]; then
      cp "$LOCAL" "$LOCAL.agent-kickoff-backup-$(date +%Y%m%d-%H%M%S)"
      ids=$(cut -f2 "$LOG" | sort -u | jq -R . | jq -cs .)
      jq --argjson ids "$ids" '
        if .enabledPlugins then
          .enabledPlugins |= with_entries(select(.key as $k | $ids | index($k) | not))
          | if (.enabledPlugins | length) == 0 then del(.enabledPlugins) else . end
        else . end' "$LOCAL" > "$LOCAL.tmp" && mv "$LOCAL.tmp" "$LOCAL"
      rm -f "$LOCAL".agent-kickoff-backup-*
    fi
    cut -f2 "$LOG" | sort -u | sed 's/^/  - restored /'
    rm -f "$LOG"
    echo "Done. Run /reload-plugins (or start a new session) for this to take effect."
    ;;
  *) sed -n '2,13p' "$0"; exit 2 ;;
esac
