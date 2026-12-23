#!/usr/bin/env bash
# Tests for hooks/session-start.sh and skills/kickoff/scripts/mark-done.sh
# Run: bash tests/test-session-start.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$ROOT/hooks/session-start.sh"
MARK="$ROOT/skills/kickoff/scripts/mark-done.sh"
TMP="$(mktemp -d)"
export AGENT_KICKOFF_STATE_DIR="$TMP/state"   # never touch the real state dir
export HOME="$TMP/home"; unset CODEX_HOME; mkdir -p "$HOME/.claude"   # never read the real profile
trap 'rm -rf "$TMP"' EXIT
fail=0; n=0
check() { # name, haystack, needle, expect(yes|no)
  n=$((n+1))
  if [[ "$2" == *"$3"* ]]; then got=yes; else got=no; fi
  if [[ "$got" == "$4" ]]; then echo "PASS $1"; else echo "FAIL $1 (expected '$3' present=$4)"; fail=1; fi
}

run() { # cwd source [session_id]  (random session id unless given)
  printf '{"session_id":"%s","cwd":"%s","source":"%s","hook_event_name":"SessionStart"}' "${3:-s$RANDOM$RANDOM}" "$1" "$2" | bash "$HOOK"
}

mkdir -p "$TMP/plain" "$TMP/repo/sub"
git -C "$TMP/repo" init -q

out=$(run "$TMP/plain" startup)
check "non-repo: routing note shown"   "$out" "SESSION ONBOARDING" yes
check "non-repo: no kickoff offer"     "$out" "NEW PROJECT" no
check "non-repo: no /stack in menu"    "$out" "/stack " no

out=$(run "$TMP/repo/sub" startup)
check "new repo: kickoff offered"             "$out" "NEW PROJECT" yes
check "new repo: Claude Code syntax named"    "$out" "/kickoff" yes
check "new repo: Codex syntax named"          "$out" '$kickoff' yes
check "new repo: reports no memory files"     "$out" "no CLAUDE.md or AGENTS.md" yes
check "repo: /stack offered in full menu"     "$out" "/stack " yes

out=$(run "$TMP/repo/sub" startup same-session)
check "first hook in a session prints"        "$out" "SESSION ONBOARDING" yes
out=$(run "$TMP/repo/sub" startup same-session)
check "second hook, same session: silent (plugin + installer both registered)" "$out" "SESSION ONBOARDING" no

out=$(run "$TMP/repo" clear)
check "clear: routing shown" "$out" "SESSION ONBOARDING" yes
out=$(run "$TMP/repo" resume)
check "resume: silent" "$out" "SESSION ONBOARDING" no
out=$(run "$TMP/repo" compact)
check "compact: silent" "$out" "SESSION ONBOARDING" no

(cd "$TMP/repo/sub" && bash "$MARK" >/dev/null)
out=$(run "$TMP/repo" startup)
check "after mark-done: no kickoff offer (shared by both tools)" "$out" "NEW PROJECT" no
check "after mark-done: routing still shown" "$out" "SESSION ONBOARDING" yes

touch "$TMP/repo/AGENTS.md"; rm -rf "$AGENT_KICKOFF_STATE_DIR"
out=$(run "$TMP/repo" startup)
check "sees existing AGENTS.md" "$out" "has AGENTS.md" yes
check "AGENTS.md only: says CLAUDE.md missing" "$out" "no CLAUDE.md" yes

out=$(AGENT_KICKOFF_NO_JQ=1 run "$TMP/repo/sub" resume)
check "no-jq fallback: resume still silent" "$out" "SESSION ONBOARDING" no
out=$(AGENT_KICKOFF_NO_JQ=1 run "$TMP/repo/sub" startup)
check "no-jq fallback: kickoff offered" "$out" "NEW PROJECT" yes

# --- v1.1: start menu --------------------------------------------------------------------
rm -rf "$AGENT_KICKOFF_STATE_DIR"
out=$(run "$TMP/plain" startup)
check "menu: full menu for a new user"            "$out" "START MENU (full)" yes
check "menu: offers /intake"                      "$out" "/intake" yes
check "menu: offers /about-me when no profile"    "$out" "/about-me" yes
check "menu: task-first rule present"             "$out" "real task" yes
check "menu: Codex syntax explained"              "$out" '$intake' yes

printf '# Me\n\n## About me\n- dev\n' > "$HOME/.claude/CLAUDE.md"
out=$(run "$TMP/plain" startup)
check "profile via '## About me' heading: no /about-me" "$out" "/about-me" no

rm "$HOME/.claude/CLAUDE.md"; mkdir -p "$HOME/.codex"
printf '<!-- agent-kickoff:about-me:begin -->\nx\n<!-- agent-kickoff:about-me:end -->\n' > "$HOME/.codex/AGENTS.md"
out=$(run "$TMP/plain" startup)
check "profile via marker in Codex AGENTS.md: no /about-me" "$out" "/about-me" no

rm -rf "$AGENT_KICKOFF_STATE_DIR"
for _ in 1 2 3 4 5; do run "$TMP/plain" startup >/dev/null; done
out=$(run "$TMP/plain" startup)
check "6th session: compact menu"                 "$out" "START MENU (compact)" yes
check "compact menu still names /intake"          "$out" "/intake" yes
out=$(run "$TMP/plain" clear)
check "/clear does not count as a new session"    "$(cat "$AGENT_KICKOFF_STATE_DIR/session-count")" "6" yes

rm "$HOME/.codex/AGENTS.md"
out=$(run "$TMP/plain" startup)
check "compact menu keeps /about-me while profile missing" "$out" "/about-me" yes

out=$(printf 'not json' | bash "$HOOK"; echo "exit=$?")
check "garbage input: does not fail the session" "$out" "exit=0" yes

out=$(cd "$TMP/plain" && bash "$MARK" 2>&1; echo "exit=$?")
check "mark-done outside a repo: clear error" "$out" "not a git repository" yes

echo "---"; echo "$n checks, $([[ $fail == 0 ]] && echo 'all passed' || echo 'FAILURES')"
exit $fail
