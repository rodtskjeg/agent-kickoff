#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are used inside eval'd check strings
# Tests for install.sh / uninstall.sh, run against a throwaway HOME.
# Run: bash tests/test-install.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"; unset CODEX_HOME XDG_STATE_HOME XDG_DATA_HOME
mkdir -p "$HOME/.claude" "$HOME/.codex"
fail=0; n=0
ok()  { n=$((n+1)); if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; fail=1; fi; }

# An existing user config that must survive untouched.
cat > "$HOME/.claude/settings.json" <<'EOF'
{ "model": "opus", "permissions": { "defaultMode": "auto", "deny": ["Read(./secrets.txt)"] },
  "hooks": { "SessionStart": [ { "hooks": [ { "type": "command", "command": "echo mine" } ] } ] } }
EOF
printf '# My rules\n- be nice\n' > "$HOME/.claude/CLAUDE.md"
cp "$HOME/.claude/settings.json" "$TMP/settings.orig"

# --- dry run writes nothing ----------------------------------------------------------
bash "$ROOT/install.sh" --claude --codex --deny-rules --snippet --dry-run > "$TMP/dry.txt" 2>&1; rc=$?
ok "dry-run: exit 0"                      '[[ $rc -eq 0 ]]'
ok "dry-run: settings unchanged"          'cmp -s "$HOME/.claude/settings.json" "$TMP/settings.orig"'
ok "dry-run: no skills copied"            '[[ ! -e "$HOME/.claude/skills/kickoff" ]]'
ok "dry-run: says what it would do"       'grep -q "would" "$TMP/dry.txt"'

# --- real install ----------------------------------------------------------------------
bash "$ROOT/install.sh" --claude --codex --deny-rules --snippet --yes > "$TMP/install.txt" 2>&1; rc=$?
ok "install: exit 0"                        '[[ $rc -eq 0 ]]'
S="$HOME/.claude/settings.json"
ok "claude: skills copied"                  '[[ -f "$HOME/.claude/skills/kickoff/SKILL.md" && -f "$HOME/.claude/skills/brief/SKILL.md" ]]'
ok "claude: every repo skill copied"         '(for d in "$ROOT"/skills/*/; do [[ -f "$HOME/.claude/skills/$(basename "$d")/SKILL.md" ]] || exit 1; done)'
ok "codex: every repo skill copied"          '(for d in "$ROOT"/skills/*/; do [[ -f "$HOME/.agents/skills/$(basename "$d")/SKILL.md" ]] || exit 1; done)'
ok "claude: mark-done script copied"        '[[ -x "$HOME/.claude/skills/kickoff/scripts/mark-done.sh" ]]'
ok "claude: hook registered once"           '[[ $(jq "[.hooks.SessionStart[].hooks[].command | select(contains(\"agent-kickoff\"))] | length" "$S") -eq 1 ]]'
ok "claude: user hook kept"                 'jq -e ".hooks.SessionStart[].hooks[] | select(.command==\"echo mine\")" "$S" >/dev/null'
ok "claude: other settings kept"            '[[ $(jq -r .model "$S") == opus && $(jq -r .permissions.defaultMode "$S") == auto ]]'
ok "claude: deny rules added, user rule kept" '[[ $(jq "[.permissions.deny[] | select(. == \"Read(**/.env)\" or . == \"Read(./secrets.txt)\")] | length" "$S") -eq 2 ]]'
ok "claude: backup made"                    'ls "$HOME/.claude/" | grep -q "settings.json.agent-kickoff-backup"'
ok "claude: snippet appended, own text kept" 'grep -q "be nice" "$HOME/.claude/CLAUDE.md" && grep -q "agent-kickoff:begin" "$HOME/.claude/CLAUDE.md"'
ok "codex: skills in ~/.agents/skills"      '[[ -f "$HOME/.agents/skills/kickoff/SKILL.md" && -f "$HOME/.agents/skills/brief/SKILL.md" ]]'
ok "codex: hooks.json has SessionStart"     'jq -e ".hooks.SessionStart[].hooks[] | select(.command | contains(\"agent-kickoff\"))" "$HOME/.codex/hooks.json" >/dev/null'
ok "codex: AGENTS.md snippet"               'grep -q "agent-kickoff:begin" "$HOME/.codex/AGENTS.md"'
ok "shared hook script installed"           '[[ -x "$HOME/.local/share/agent-kickoff/session-start.sh" ]]'
ok "install: reminds to trust hook in Codex" 'grep -q "/hooks" "$TMP/install.txt"'

# Hook as registered actually runs and prints the note.
CMD=$(jq -r '.hooks.SessionStart[].hooks[] | select(.command | contains("agent-kickoff")) | .command' "$S")
OUT=$(printf '{"session_id":"t1","cwd":"%s","source":"startup"}' "$TMP" | eval "$CMD")
ok "registered hook command runs"           '[[ "$OUT" == *"SESSION ONBOARDING"* ]]'

# --- idempotent -------------------------------------------------------------------------
bash "$ROOT/install.sh" --claude --codex --deny-rules --snippet --yes >/dev/null 2>&1
ok "reinstall: still one claude hook"       '[[ $(jq "[.hooks.SessionStart[].hooks[].command | select(contains(\"agent-kickoff\"))] | length" "$S") -eq 1 ]]'
ok "reinstall: still one codex hook"        '[[ $(jq "[.hooks.SessionStart[].hooks[].command | select(contains(\"agent-kickoff\"))] | length" "$HOME/.codex/hooks.json") -eq 1 ]]'
ok "reinstall: deny rules not duplicated"   '[[ $(jq "[.permissions.deny[] | select(. == \"Read(**/.env)\")] | length" "$S") -eq 1 ]]'
ok "reinstall: one snippet block"           '[[ $(grep -c "agent-kickoff:begin" "$HOME/.claude/CLAUDE.md") -eq 1 ]]'

# --- refuses to overwrite a foreign skill with the same name ----------------------------
mkdir -p "$TMP/h2/.claude/skills/kickoff"; echo "someone else's" > "$TMP/h2/.claude/skills/kickoff/SKILL.md"
HOME="$TMP/h2" bash "$ROOT/install.sh" --claude --yes > "$TMP/h2.txt" 2>&1; rc=$?
ok "foreign skill: install stops"           '[[ $rc -ne 0 ]] && grep -q "someone else" "$TMP/h2/.claude/skills/kickoff/SKILL.md"'

mkdir -p "$HOME/.claude/skills/my-own"; echo "mine" > "$HOME/.claude/skills/my-own/SKILL.md"

# --- uninstall restores ------------------------------------------------------------------
bash "$ROOT/uninstall.sh" --yes > "$TMP/un.txt" 2>&1; rc=$?
ok "uninstall: exit 0"                      '[[ $rc -eq 0 ]]'
ok "uninstall: no agent-kickoff in settings" '! grep -q "agent-kickoff" "$S"'
ok "uninstall: user hook still there"       'jq -e ".hooks.SessionStart[].hooks[] | select(.command==\"echo mine\")" "$S" >/dev/null'
ok "uninstall: user deny rule kept, ours gone" '[[ $(jq -c .permissions.deny "$S") == "[\"Read(./secrets.txt)\"]" ]]'
ok "uninstall: settings equal original"     '[[ $(jq -S . "$S") == "$(jq -S . "$TMP/settings.orig")" ]]'
ok "uninstall: skills removed"              '[[ ! -e "$HOME/.claude/skills/kickoff" && ! -e "$HOME/.agents/skills/brief" ]]'
ok "uninstall: every repo skill removed"     '(for d in "$ROOT"/skills/*/; do n=$(basename "$d"); [[ ! -e "$HOME/.claude/skills/$n" && ! -e "$HOME/.agents/skills/$n" ]] || exit 1; done)'
ok "uninstall: unrelated user skill kept"    '[[ -f "$HOME/.claude/skills/my-own/SKILL.md" ]]'
ok "uninstall: snippet removed, own text kept" '! grep -q "agent-kickoff" "$HOME/.claude/CLAUDE.md" && grep -q "be nice" "$HOME/.claude/CLAUDE.md"'
ok "uninstall: codex hook removed"          '! grep -qs "agent-kickoff" "$HOME/.codex/hooks.json"'

echo "---"; echo "$n checks, $([[ $fail == 0 ]] && echo 'all passed' || echo 'FAILURES')"
exit $fail
