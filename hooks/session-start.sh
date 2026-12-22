#!/usr/bin/env bash
# agent-kickoff: SessionStart hook for Claude Code and OpenAI Codex.
#
# On every new or cleared session it prints a short onboarding note. Both tools add a
# SessionStart hook's stdout to the model's context. In a git repo the user has not
# onboarded to yet, the note also asks the agent to offer the kickoff skill.
#
#   session-start.sh        reads the hook JSON on stdin (same format in both tools)
#
# It never writes into the project. Its only write is a per-session lock in
# $AGENT_KICKOFF_STATE_DIR/sessions, so the note is printed once per session even if the
# hook is registered twice (plugin + installer). Which repos are onboarded is written
# only by skills/kickoff/scripts/mark-done.sh.
# A hook must never break a session, so every failure path exits 0.
set -u

STATE_DIR="${AGENT_KICKOFF_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/agent-kickoff}"

# --- read the JSON input (jq if present, otherwise a plain-text fallback) ---------
input=$(cat 2>/dev/null || true)
json_field() { # name
  if [[ -z "${AGENT_KICKOFF_NO_JQ:-}" ]] && command -v jq >/dev/null 2>&1; then
    printf '%s' "$input" | jq -r --arg k "$1" '.[$k] // empty' 2>/dev/null
  else
    printf '%s' "$input" | tr -d '\n' | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p"
  fi
}
source_field=$(json_field source)
cwd=$(json_field cwd)
session_id=$(json_field session_id)
[[ -z "$cwd" || ! -d "$cwd" ]] && cwd="$PWD"

# Only when the context is fresh; stay quiet on resume, compaction and fork.
case "${source_field:-startup}" in startup|clear) ;; *) exit 0 ;; esac

# Print once per session: mkdir is atomic, so a second registration of this hook stays quiet.
if [[ -n "$session_id" ]]; then
  locks="$STATE_DIR/sessions"
  mkdir -p "$locks" 2>/dev/null
  find "$locks" -mindepth 1 -maxdepth 1 -mtime +2 -exec rm -rf {} + 2>/dev/null
  safe_id=$(printf '%s' "$session_id" | tr -c 'A-Za-z0-9._-' '_')
  mkdir "$locks/$safe_id-${source_field:-startup}" 2>/dev/null || exit 0
fi

# Skill names: Claude Code /kickoff, Codex $kickoff; with a plugin install, prefixed agent-kickoff:
brief='the brief skill (Claude Code `/brief`, Codex `$brief`)'
kickoff='the kickoff skill (Claude Code `/kickoff`, Codex `$kickoff`; `agent-kickoff:kickoff` when installed as a plugin)'

cat <<EOF
SESSION ONBOARDING (agent-kickoff):
In your first reply this session, briefly route the user's task before working on it:
- Name the task type: bug, feature, refactor, review, learning the codebase, research, docs, or trivial.
- Propose the matching workflow in 2-4 lines:
  bug: reproduce, write a failing test, find the root cause, then fix;
  feature or refactor: clarify with $brief first, then plan, test-first, review in a fresh session;
  review: a fresh session that did not write the code, against the spec, skip style;
  learning: read-only, trace one real request end to end, cite file:line;
  trivial: just do it.
  If the superpowers skills are installed, name the one that fits (systematic-debugging, brainstorming, writing-plans).
- If the user can choose, recommend a model and reasoning effort in one line.
- For a non-trivial task whose goal, scope or "done" check is unclear, suggest $brief instead of starting.
If the first message is only a greeting, show this menu of task types and ask what they want to work on.
Keep it short, and skip the routing entirely for quick questions.
EOF

root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || exit 0
key=$(printf '%s' "$root" | tr '/ ' '%_')
[[ -f "$STATE_DIR/$key.done" ]] && exit 0

have=(); missing=()
if [[ -f "$root/CLAUDE.md" || -f "$root/.claude/CLAUDE.md" ]]; then have+=(CLAUDE.md); else missing+=(CLAUDE.md); fi
if [[ -f "$root/AGENTS.md" ]]; then have+=(AGENTS.md); else missing+=(AGENTS.md); fi
if [[ ${#have[@]} -eq 0 ]]; then
  note="The repo has no CLAUDE.md or AGENTS.md yet."
elif [[ ${#missing[@]} -eq 0 ]]; then
  note="The repo has CLAUDE.md and AGENTS.md (review them during kickoff)."
else
  note="The repo has ${have[0]} (review it during kickoff) and no ${missing[0]}."
fi

cat <<EOF

NEW PROJECT: the user has not been onboarded to this repo ($root). $note
In your first reply, offer to run $kickoff: a short project interview, a recommended
workflow with this repo's real commands, and optional setup. Only offer it; do not
start it unless the user agrees.
EOF
exit 0
