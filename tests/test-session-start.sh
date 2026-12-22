#!/usr/bin/env bash
# Tests for hooks/session-start.sh and skills/kickoff/scripts/mark-done.sh
# Run: bash tests/test-session-start.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$ROOT/hooks/session-start.sh"
MARK="$ROOT/skills/kickoff/scripts/mark-done.sh"
TMP="$(mktemp -d)"
export AGENT_KICKOFF_STATE_DIR="$TMP/state"   # never touch the real state dir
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

out=$(run "$TMP/repo/sub" startup)
check "new repo: kickoff offered"             "$out" "NEW PROJECT" yes
check "new repo: Claude Code syntax named"    "$out" "/kickoff" yes
check "new repo: Codex syntax named"          "$out" '$kickoff' yes
check "new repo: reports no memory files"     "$out" "no CLAUDE.md or AGENTS.md" yes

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

out=$(printf 'not json' | bash "$HOOK"; echo "exit=$?")
check "garbage input: does not fail the session" "$out" "exit=0" yes

out=$(cd "$TMP/plain" && bash "$MARK" 2>&1; echo "exit=$?")
check "mark-done outside a repo: clear error" "$out" "not a git repository" yes

echo "---"; echo "$n checks, $([[ $fail == 0 ]] && echo 'all passed' || echo 'FAILURES')"
exit $fail
