#!/usr/bin/env bash
# shellcheck disable=SC2034,SC2329  # variables and q() are used inside eval'd check strings
# Tests for skills/stack/scripts/audit.sh and toggle.sh, with a stub `claude` command.
# Run: bash tests/test-stack.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
AUDIT="$ROOT/skills/stack/scripts/audit.sh"
TOGGLE="$ROOT/skills/stack/scripts/toggle.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home" AGENT_KICKOFF_STATE_DIR="$TMP/state" STUB="$TMP/stub"
unset CODEX_HOME XDG_CONFIG_HOME
mkdir -p "$HOME" "$STUB" "$TMP/bin"
JQ_DIR=$(dirname "$(command -v jq)"); GIT_DIR_=$(dirname "$(command -v git)")
export PATH="$TMP/bin:$JQ_DIR:$GIT_DIR_:/usr/bin:/bin:/usr/sbin:/sbin"   # no real claude/codex
git config --global user.email t@example.com; git config --global user.name t

# --- stub `claude` ---------------------------------------------------------------------
cat > "$TMP/bin/claude" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$STUB/calls.log"
case "$1 $2" in
  "plugin list") cat "$STUB/list.json" ;;
  "plugin details") printf 'Projected token cost\n  Always-on:   ~%s tok   added to every session\n' "$(cat "$STUB/tokens-$3" 2>/dev/null || echo 0)" ;;
  "plugin disable"|"plugin enable")
    v=false; [[ "$2" == enable ]] && v=true
    mkdir -p .claude; f=.claude/settings.local.json; [[ -f $f ]] || echo '{}' > $f
    jq --arg id "$3" --argjson v $v '.enabledPlugins[$id]=$v' $f > $f.t && mv $f.t $f ;;
esac
EOF
chmod +x "$TMP/bin/claude"
cat > "$STUB/list.json" <<'EOF'
[ {"id":"vercel@claude-plugins-official","enabled":true,"scope":"user"},
  {"id":"superpowers@claude-plugins-official","enabled":true,"scope":"user"},
  {"id":"ui-ux-pro-max@ui-ux-pro-max-skill","enabled":true,"scope":"user"},
  {"id":"ui-ux-pro-max@ui-ux-pro-max-skill","enabled":true,"scope":"user"},
  {"id":"mystery@somewhere","enabled":true,"scope":"user"},
  {"id":"off-already@x","enabled":false,"scope":"user"},
  {"id":"cc-plugin-verbs@builtin","enabled":true,"scope":"user"} ]
EOF
echo 5,652 > "$STUB/tokens-vercel"; echo 848 > "$STUB/tokens-superpowers"
echo 403 > "$STUB/tokens-ui-ux-pro-max"; echo 1,200 > "$STUB/tokens-mystery"

fail=0; n=0
ok() { n=$((n+1)); if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; fail=1; fi; }
q() { jq -e "$1" "$TMP/out.json" >/dev/null 2>&1; }

# --- repos -----------------------------------------------------------------------------
mk() { mkdir -p "$TMP/$1"; git -C "$TMP/$1" init -q; }
mk flutter; printf 'name: app\ndependencies:\n  flutter:\n    sdk: flutter\n' > "$TMP/flutter/pubspec.yaml"
mkdir -p "$TMP/flutter/lib"; for i in 1 2 3 4 5; do echo "void f$i(){}" > "$TMP/flutter/lib/f$i.dart"; done
mk next; echo '{"dependencies":{"next":"15.0.0","react":"19.0.0"}}' > "$TMP/next/package.json"; echo '{}' > "$TMP/next/vercel.json"
mkdir -p "$TMP/next/app"; for i in 1 2 3; do echo "export const a$i=1" > "$TMP/next/app/p$i.tsx"; done
mk big; mkdir -p "$TMP/big/src"; for i in $(seq 1 320); do echo "x=$i" > "$TMP/big/src/m$i.py"; done
for r in flutter next big; do git -C "$TMP/$r" add -A; git -C "$TMP/$r" commit -qm init; done

# --- audit: Flutter app ------------------------------------------------------------------
(cd "$TMP/flutter" && bash "$AUDIT") > "$TMP/out.json" 2>"$TMP/err.txt"; rc=$?
ok "audit: exit 0 and valid JSON"                 '[[ $rc -eq 0 ]] && jq empty "$TMP/out.json"'
ok "audit: detects flutter and dart"              'q ".signals.frameworks | index(\"flutter\")" && q ".signals.langs | index(\"dart\")"'
ok "audit: reads always-on tokens (5,652 -> 5652)" 'q ".installed[] | select(.id==\"vercel@claude-plugins-official\") | .always_on_tokens == 5652"'
ok "audit: duplicate plugin rows counted once"    'q "[.installed[] | select(.id==\"ui-ux-pro-max@ui-ux-pro-max-skill\")] | length == 1"'
ok "audit: total always-on of enabled plugins"    'q ".always_on_total == 8103"'
ok "audit: flutter app -> consider disabling vercel" 'q ".consider_disable[] | select(.id==\"vercel@claude-plugins-official\")"'
ok "audit: flutter app -> keep ui-ux-pro-max"     '! q ".consider_disable[] | select(.id==\"ui-ux-pro-max@ui-ux-pro-max-skill\")"'
ok "audit: coding repo -> keep superpowers"       '! q ".consider_disable[] | select(.id==\"superpowers@claude-plugins-official\")"'
ok "audit: unknown plugin listed as unrated"      'q ".unrated[] | select(.id==\"mystery@somewhere\" and .always_on_tokens==1200)"'
ok "audit: built-in 0-token plugins not listed"  '! q ".unrated[] | select(.id==\"cc-plugin-verbs@builtin\")"'
ok "audit: disabled plugin not flagged"           '! q ".consider_disable[] | select(.id==\"off-already@x\")"'
ok "audit: flutter app -> suggests context7"      'q ".suggest[] | select(.id==\"context7\")"'
ok "audit: small repo -> no graphify"             '! q ".suggest[] | select(.id==\"graphify\")"'
ok "audit: installed superpowers not suggested"   '! q ".suggest[] | select(.id==\"superpowers\")"'
ok "audit: suggestion says why"                   'q ".suggest[] | select(.id==\"context7\") | .matched == \"framework:flutter\""'

mk sh; for i in 1 2 3; do echo "echo $i" > "$TMP/sh/s$i.sh"; done; git -C "$TMP/sh" add -A; git -C "$TMP/sh" commit -qm i
(cd "$TMP/sh" && bash "$AUDIT") > "$TMP/out.json"
ok "audit: shell scripts count as code"           'q ".signals.code == true"'

# --- audit: Next.js app on Vercel -----------------------------------------------------------
(cd "$TMP/next" && bash "$AUDIT") > "$TMP/out.json"
ok "audit: next app -> web_ui and next detected"  'q ".signals.web_ui == true and (.signals.frameworks | index(\"next\"))"'
ok "audit: next app -> keep vercel"               '! q ".consider_disable[] | select(.id==\"vercel@claude-plugins-official\")"'

# --- audit: big repo ------------------------------------------------------------------------
(cd "$TMP/big" && bash "$AUDIT") > "$TMP/out.json"
ok "audit: big repo -> suggests graphify"         'q ".suggest[] | select(.id==\"graphify\" and .matched==\"files>=300\")"'
mkdir -p "$HOME/.claude/skills/graphify"
(cd "$TMP/big" && bash "$AUDIT") > "$TMP/out.json"
ok "audit: graphify already installed -> not suggested" '! q ".suggest[] | select(.id==\"graphify\")"'

# --- audit without the claude command -------------------------------------------------------
mv "$TMP/bin/claude" "$TMP/claude.off"
(cd "$TMP/flutter" && bash "$AUDIT") > "$TMP/out.json"; rc=$?
ok "audit: works without claude installed"        '[[ $rc -eq 0 ]] && q ".tools.claude == false and (.signals.frameworks | index(\"flutter\"))"'
mv "$TMP/claude.off" "$TMP/bin/claude"

# --- toggle ---------------------------------------------------------------------------------
: > "$STUB/calls.log"
(cd "$TMP/flutter/lib" && bash "$TOGGLE" disable vercel@claude-plugins-official) > "$TMP/t.txt" 2>&1; rc=$?
S="$TMP/flutter/.claude/settings.local.json"
ok "toggle: exit 0"                               '[[ $rc -eq 0 ]]'
ok "toggle: runs claude with --scope local from the repo root" 'grep -q "^plugin disable vercel@claude-plugins-official --scope local$" "$STUB/calls.log"'
ok "toggle: plugin disabled in this repo only"    'jq -e ".enabledPlugins[\"vercel@claude-plugins-official\"] == false" "$S" >/dev/null'
ok "toggle: local settings kept out of git"       'git -C "$TMP/flutter" check-ignore -q .claude/settings.local.json'
ok "toggle: git status stays clean"               '[[ -z $(git -C "$TMP/flutter" status --porcelain) ]]'
ok "toggle: change recorded"                      '(cd "$TMP/flutter" && bash "$TOGGLE" status) | grep -q "disable.*vercel@claude-plugins-official"'
jq -s '.[0] * .[1]' <(echo '{"permissions":{"allow":["Bash(ls)"]}}') "$S" > "$S.t" && mv "$S.t" "$S"
(cd "$TMP/flutter" && bash "$TOGGLE" undo) > "$TMP/t.txt" 2>&1; rc=$?
ok "undo: exit 0"                                 '[[ $rc -eq 0 ]]'
ok "undo: vercel setting removed (inherits global again)" '! jq -e ".enabledPlugins[\"vercel@claude-plugins-official\"]" "$S" >/dev/null 2>&1'
ok "undo: other local settings kept"              'jq -e ".permissions.allow[0] == \"Bash(ls)\"" "$S" >/dev/null'
ok "undo: nothing left to undo"                   '(cd "$TMP/flutter" && bash "$TOGGLE" status) | grep -q "No changes"'
out=$(cd "$TMP" && bash "$TOGGLE" disable x@y 2>&1); rc=$?
ok "toggle: refuses outside a git repo"           '[[ $rc -ne 0 && "$out" == *"not a git repository"* ]]'
out=$(cd "$TMP/flutter" && bash "$TOGGLE" disable "bad id;rm" 2>&1); rc=$?
ok "toggle: rejects a malformed plugin id"        '[[ $rc -ne 0 ]]'

echo "---"; echo "$n checks, $([[ $fail == 0 ]] && echo 'all passed' || echo 'FAILURES')"
exit $fail
