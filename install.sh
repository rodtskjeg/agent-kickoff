#!/usr/bin/env bash
# agent-kickoff installer for Claude Code and OpenAI Codex (manual install).
# Claude Code users can instead install it as a plugin, see README.md.
#
#   ./install.sh [--claude] [--codex] [--deny-rules] [--snippet] [--dry-run] [--yes]
#
#   --claude       install for Claude Code (skills in ~/.claude/skills, hook in ~/.claude/settings.json)
#   --codex        install for Codex (skills in ~/.agents/skills, hook in $CODEX_HOME/hooks.json)
#                  With neither flag, installs for every tool it finds.
#   --deny-rules   Claude Code: also block reading .env files and `git push --force`
#   --snippet      also append the "Task intake" rules to ~/.claude/CLAUDE.md / ~/.codex/AGENTS.md
#   --dry-run      only show what would change
#   --yes          don't ask for confirmation
#
# Safe by design: merges into existing JSON with jq, backs up every file it changes,
# never overwrites a skill folder it did not install, and can be re-run any number of times.
# Everything it adds is recorded so uninstall.sh removes exactly that.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
AGENTS_SKILLS="$HOME/.agents/skills"
SHARE="${XDG_DATA_HOME:-$HOME/.local/share}/agent-kickoff"
MANIFEST="$SHARE/manifest.json"
HOOK_CMD="bash \"$SHARE/session-start.sh\""
DENY_RULES='["Read(**/.env)","Read(**/.env.*)","Bash(git push --force:*)","Bash(git push -f:*)"]'
STAMP="$(date +%Y%m%d-%H%M%S)"
BEGIN='<!-- agent-kickoff:begin -->'; END='<!-- agent-kickoff:end -->'

want_claude=0; want_codex=0; deny=0; snippet=0; dry=0; yes=0
for a in "$@"; do
  case "$a" in
    --claude) want_claude=1 ;; --codex) want_codex=1 ;;
    --deny-rules) deny=1 ;; --snippet) snippet=1 ;;
    --dry-run) dry=1 ;; --yes|-y) yes=1 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "unknown option: $a (see --help)" >&2; exit 2 ;;
  esac
done
if [[ $want_claude == 0 && $want_codex == 0 ]]; then
  [[ -d "$CLAUDE_DIR" ]] || command -v claude >/dev/null 2>&1 && want_claude=1
  [[ -d "$CODEX_DIR" ]] || command -v codex >/dev/null 2>&1 && want_codex=1
  if [[ $want_claude == 0 && $want_codex == 0 ]]; then
    echo "Neither Claude Code nor Codex found. Use --claude or --codex." >&2; exit 1
  fi
fi
command -v jq >/dev/null 2>&1 || { echo "jq is required (brew install jq / apt install jq)." >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git is required." >&2; exit 1; }

DRY=1   # first pass only describes; the second pass applies
say() { if [[ $DRY == 1 ]]; then echo "  would: $*"; else echo "  - $*"; fi; }

backup() { # file
  [[ -f "$1" && ! -f "$1.agent-kickoff-backup-$STAMP" ]] && cp "$1" "$1.agent-kickoff-backup-$STAMP"
  return 0
}
json_edit() { # file jq-filter [jq args...]  -> edits in place, creating {} if missing
  local f=$1 filter=$2; shift 2
  [[ -f "$f" ]] || { mkdir -p "$(dirname "$f")"; echo '{}' > "$f"; }
  backup "$f"
  jq "$@" "$filter" "$f" > "$f.tmp.$$" && mv "$f.tmp.$$" "$f"
}
manifest_add() { # key json-value   (arrays are merged as sets)
  mkdir -p "$SHARE"; [[ -f "$MANIFEST" ]] || echo '{}' > "$MANIFEST"
  jq --arg k "$1" --argjson v "$2" \
    'if ($v|type)=="array" then .[$k] = (((.[$k] // []) + $v) | unique) else .[$k] = $v end' \
    "$MANIFEST" > "$MANIFEST.tmp" && mv "$MANIFEST.tmp" "$MANIFEST"
}

check_skill_target() { # dir -> fails if a foreign skill lives there
  local d=$1
  if [[ -e "$d" && ! -f "$d/.agent-kickoff" ]]; then
    echo "Stop: $d already exists and was not installed by agent-kickoff. Rename or remove it, then re-run." >&2
    exit 1
  fi
}
copy_skills() { # target-root
  local t=$1 s d
  for d in "$SRC"/skills/*/; do
    s=$(basename "$d")
    check_skill_target "$t/$s"
    say "copy skill '$s' to $t/$s"
    if [[ $DRY == 0 ]]; then
      rm -rf "${t:?}/${s:?}"; mkdir -p "$t"; cp -R "$SRC/skills/$s" "$t/$s"
      touch "$t/$s/.agent-kickoff"; chmod +x "$t/$s"/scripts/*.sh 2>/dev/null || true
    fi
  done
}
add_hook() { # settings-or-hooks.json
  local f=$1
  if [[ -f "$f" ]] && jq -e '[.hooks.SessionStart[]?.hooks[]?.command // empty] | any(contains("agent-kickoff"))' "$f" >/dev/null 2>&1; then
    say "SessionStart hook already registered in $f (unchanged)"; return
  fi
  say "register the SessionStart hook in $f (backup first)"
  [[ $DRY == 1 ]] && return
  json_edit "$f" '.hooks.SessionStart = ((.hooks.SessionStart // []) + [{"matcher":"startup|clear","hooks":[{"type":"command","command":$cmd,"timeout":10}]}])' --arg cmd "$HOOK_CMD"
}
add_snippet() { # memory-file
  local f=$1
  if [[ -f "$f" ]] && grep -qF "$BEGIN" "$f"; then say "Task intake rules already in $f (unchanged)"; return; fi
  say "append the Task intake rules to $f (backup first)"
  [[ $DRY == 1 ]] && return
  mkdir -p "$(dirname "$f")"; backup "$f"
  { [[ -s "$f" ]] && printf '\n'; echo "$BEGIN"; cat "$SRC/templates/task-intake.md"; echo "$END"; } >> "$f"
}

do_all() {
  say "install the session hook script to $SHARE/session-start.sh"
  if [[ $DRY == 0 ]]; then
    mkdir -p "$SHARE"; cp "$SRC/hooks/session-start.sh" "$SHARE/session-start.sh"; chmod +x "$SHARE/session-start.sh"
  fi
  if [[ $want_claude == 1 ]]; then
    echo "Claude Code:"
    copy_skills "$CLAUDE_DIR/skills"
    add_hook "$CLAUDE_DIR/settings.json"
    if [[ $deny == 1 ]]; then
      local f="$CLAUDE_DIR/settings.json" added
      added=$( ( [[ -f "$f" ]] && cat "$f" || echo '{}' ) | jq -c --argjson r "$DENY_RULES" '$r - (.permissions.deny // [])')
      if [[ "$added" == "[]" ]]; then say "deny rules already present (unchanged)"
      else
        say "add deny rules $added to $f"
        if [[ $DRY == 0 ]]; then
          json_edit "$f" '.permissions.deny = ((.permissions.deny // []) + $a)' --argjson a "$added"
          manifest_add claude_deny_added "$added"
        fi
      fi
    fi
    [[ $snippet == 1 ]] && add_snippet "$CLAUDE_DIR/CLAUDE.md"
    [[ $DRY == 0 ]] && manifest_add claude true
  fi
  if [[ $want_codex == 1 ]]; then
    echo "Codex:"
    copy_skills "$AGENTS_SKILLS"
    add_hook "$CODEX_DIR/hooks.json"
    [[ $snippet == 1 ]] && add_snippet "$CODEX_DIR/AGENTS.md"
    [[ $DRY == 0 ]] && manifest_add codex true
  fi
  return 0
}

echo "agent-kickoff install plan:"
DRY=1; do_all
[[ $dry == 1 ]] && { echo "(dry run: nothing was changed)"; exit 0; }
if [[ $yes == 0 ]]; then
  printf 'Apply these changes? [y/N] '
  read -r answer < /dev/tty || answer=n
  [[ "$answer" =~ ^[Yy] ]] || { echo "Nothing changed."; exit 0; }
fi
echo "Installing:"
DRY=0; do_all
echo
echo "Done. Start a NEW session to load it (hooks and skills are read at session start)."
[[ $want_claude == 1 ]] && echo "  Claude Code: type 'hi' in any git repo; /hooks should list the agent-kickoff hook."
[[ $want_codex == 1 ]] && echo "  Codex: run /hooks once and trust the agent-kickoff hook (Codex asks before running new hooks); skills are \$kickoff and \$brief."
echo "  Remove everything with ./uninstall.sh"
