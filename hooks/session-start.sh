#!/usr/bin/env bash
# agent-kickoff: SessionStart hook for Claude Code and OpenAI Codex.
#
# On every new or cleared session it prints a short onboarding note. Both tools add a
# SessionStart hook's stdout to the model's context. The note contains:
#   - a start menu (full for the first sessions, then one line) that only lists what is
#     relevant: about-me while no profile exists, kickoff in a repo not yet onboarded;
#   - routing rules for the first reply (task type, workflow, when to suggest intake).
#
#   session-start.sh        reads the hook JSON on stdin (same format in both tools)
#
# It never writes into the project. It writes only to $AGENT_KICKOFF_STATE_DIR:
# a per-session lock (so the note prints once even if the hook is registered twice)
# and a session counter. Which repos are onboarded is written by the kickoff skill.
# A hook must never break a session, so every failure path exits 0.
set -u

STATE_DIR="${AGENT_KICKOFF_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/agent-kickoff}"
FULL_MENU_SESSIONS="${AGENT_KICKOFF_FULL_MENU_SESSIONS:-5}"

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

mkdir -p "$STATE_DIR" 2>/dev/null

# Print once per session: mkdir is atomic, so a second registration of this hook stays quiet.
if [[ -n "$session_id" ]]; then
  locks="$STATE_DIR/sessions"
  mkdir -p "$locks" 2>/dev/null
  find "$locks" -mindepth 1 -maxdepth 1 -mtime +2 -exec rm -rf {} + 2>/dev/null
  safe_id=$(printf '%s' "$session_id" | tr -c 'A-Za-z0-9._-' '_')
  mkdir "$locks/$safe_id-${source_field:-startup}" 2>/dev/null || exit 0
fi

# Session counter: only real new sessions count, not /clear.
count=$(cat "$STATE_DIR/session-count" 2>/dev/null || echo 0)
[[ "$count" =~ ^[0-9]+$ ]] || count=0
if [[ "${source_field:-startup}" == startup ]]; then
  count=$((count + 1))
  printf '%s\n' "$count" > "$STATE_DIR/session-count" 2>/dev/null
fi

# --- what is relevant right now -------------------------------------------------------
has_profile=0
for f in "$HOME/.claude/CLAUDE.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"; do
  if [[ -f "$f" ]] && grep -qiE '^#+[[:space:]]*about me|agent-kickoff:about-me:begin' "$f" 2>/dev/null; then
    has_profile=1
  fi
done

root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || root=""
new_repo=0
if [[ -n "$root" ]]; then
  key=$(printf '%s' "$root" | tr '/ ' '%_')
  [[ -f "$STATE_DIR/$key.done" ]] || new_repo=1
fi

# --- the note -------------------------------------------------------------------------
if [[ "$count" -le "$FULL_MENU_SESSIONS" ]]; then mode=full; else mode=compact; fi

echo "SESSION ONBOARDING (agent-kickoff). Applies to your FIRST reply in this session only."
echo "Commands: Claude Code \`/name\` (plugin install: \`/agent-kickoff:name\`), Codex \`\$name\`, e.g. /intake or \$intake."
echo
if [[ $mode == full ]]; then
  echo "START MENU (full). If the first message is only a greeting or names no task, show this menu"
  echo "(keep it this short), then ask what they want to work on:"
  [[ $has_profile == 0 ]] && echo "  /about-me  - one-time profile so every answer fits you (not set up yet)"
  [[ $new_repo == 1 ]]    && echo "  /kickoff   - get onboarded to this repo (new for you)"
  echo "  /intake    - any task: I ask the right questions first, then use best practices for it"
  echo "  /brief     - coding task -> SPEC.md"
  [[ -n "$root" ]]        && echo "  /stack     - check which plugins and tools fit this repo (add / switch off to save tokens)"
  echo "  Or just tell me what you're working on."
else
  line="(/intake any task · /brief code spec"
  [[ $new_repo == 1 ]] && line="$line · /kickoff new repo"
  [[ $has_profile == 0 ]] && line="$line · /about-me not set up yet"
  line="$line)"
  echo "START MENU (compact). If the first message names no task, end your reply with this one line: $line"
fi
cat <<'EOF'

If the first message is a real task: handle it, but start with 1-2 lines of routing:
- name the task type (lookup, explanation, writing, decision, research, bug, feature, refactor, review, learning);
- for a non-trivial task whose goal, scope or "done" check is unclear, offer intake
  ("Want me to ask a few questions first?"); for coding specs, brief;
- if a skill or tool that is already installed fits this task, name it;
- if the user can choose, recommend a model and effort level in one line.
Quick questions: just answer, no menu and no routing.
EOF

if [[ $new_repo == 1 ]]; then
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
Offer the kickoff skill (Claude Code \`/kickoff\`, Codex \`\$kickoff\`; \`agent-kickoff:kickoff\` when installed
as a plugin): a short project interview, a workflow with this repo's real commands, and optional setup.
Only offer it; do not start it unless the user agrees.
EOF
fi
exit 0
