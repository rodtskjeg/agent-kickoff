#!/usr/bin/env bash
# agent-kickoff uninstaller: removes exactly what install.sh added.
#   ./uninstall.sh [--yes] [--purge]
#   --purge   also delete the record of onboarded repos (~/.local/state/agent-kickoff)
# Plugin installs are removed with `/plugin uninstall agent-kickoff` (Claude Code)
# or `codex plugin remove agent-kickoff` (Codex) instead.
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
AGENTS_SKILLS="$HOME/.agents/skills"
SHARE="${XDG_DATA_HOME:-$HOME/.local/share}/agent-kickoff"
STATE="${AGENT_KICKOFF_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/agent-kickoff}"
MANIFEST="$SHARE/manifest.json"
STAMP="$(date +%Y%m%d-%H%M%S)"
BEGIN='<!-- agent-kickoff:begin -->'; END='<!-- agent-kickoff:end -->'

yes=0; purge=0
for a in "$@"; do
  case "$a" in --yes|-y) yes=1 ;; --purge) purge=1 ;; -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;; esac
done
command -v jq >/dev/null 2>&1 || { echo "jq is required." >&2; exit 1; }

if [[ $yes == 0 ]]; then
  printf 'Remove agent-kickoff skills, hooks and rules it added? [y/N] '
  read -r answer < /dev/tty || answer=n
  [[ "$answer" =~ ^[Yy] ]] || { echo "Nothing changed."; exit 0; }
fi

backup() { [[ -f "$1" ]] && cp "$1" "$1.agent-kickoff-backup-$STAMP"; return 0; }

remove_hook() { # file
  local f=$1
  [[ -f "$f" ]] && grep -q "agent-kickoff" "$f" || return 0
  backup "$f"
  jq '
    if .hooks.SessionStart then
      .hooks.SessionStart |= ( map(.hooks |= map(select((.command // "") | contains("agent-kickoff") | not)))
                               | map(select((.hooks | length) > 0)) )
      | if (.hooks.SessionStart | length) == 0 then del(.hooks.SessionStart) else . end
      | if (.hooks | length) == 0 then del(.hooks) else . end
    else . end' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  echo "  - removed the hook from $f"
}
remove_skills() { # root: remove every skill folder that carries the agent-kickoff marker
  local d
  for d in "$1"/*/; do
    [[ -f "$d.agent-kickoff" ]] || continue
    rm -rf "${d:?}"; echo "  - removed skill ${d%/}"
  done
  return 0
}
remove_snippet() { # file
  local f=$1
  [[ -f "$f" ]] && grep -qF "$BEGIN" "$f" || return 0
  backup "$f"
  awk -v b="$BEGIN" -v e="$END" '
    $0==b {skip=1; next} $0==e {skip=0; next} !skip {lines[++n]=$0}
    END { while (n>0 && lines[n]=="") n--; for (i=1;i<=n;i++) print lines[i] }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  echo "  - removed the Task intake rules from $f"
}

echo "Claude Code:"
remove_skills "$CLAUDE_DIR/skills"
remove_hook "$CLAUDE_DIR/settings.json"
if [[ -f "$MANIFEST" && -f "$CLAUDE_DIR/settings.json" ]]; then
  added=$(jq -c '.claude_deny_added // []' "$MANIFEST")
  if [[ "$added" != "[]" ]]; then
    f="$CLAUDE_DIR/settings.json"; backup "$f"
    jq --argjson a "$added" '
      if .permissions.deny then .permissions.deny -= $a
        | if (.permissions.deny | length) == 0 then del(.permissions.deny) else . end
      else . end' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
    echo "  - removed the deny rules agent-kickoff added"
  fi
fi
remove_snippet "$CLAUDE_DIR/CLAUDE.md"

echo "Codex:"
remove_skills "$AGENTS_SKILLS"
remove_hook "$CODEX_DIR/hooks.json"
if [[ -f "$CODEX_DIR/hooks.json" ]] && [[ $(jq 'length' "$CODEX_DIR/hooks.json") == 0 ]]; then
  rm -f "$CODEX_DIR/hooks.json"; echo "  - removed the now-empty $CODEX_DIR/hooks.json"
fi
remove_snippet "$CODEX_DIR/AGENTS.md"

rm -rf "$SHARE"
[[ $purge == 1 ]] && rm -rf "$STATE" && echo "  - deleted the onboarded-repos record"
echo "Done. Backups of changed files end in .agent-kickoff-backup-$STAMP"
