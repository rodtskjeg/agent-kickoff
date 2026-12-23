# Using agent-kickoff with OpenAI Codex

Codex reads the same `SKILL.md` format as Claude Code, and its `SessionStart` hook receives the same JSON
fields (`session_id`, `cwd`, `source`) and adds a hook's stdout to the model's context. So one hook script
and one set of skills serve both tools.

## Install

```bash
git clone https://github.com/rodtskjeg/agent-kickoff.git && cd agent-kickoff
./install.sh --codex            # add --snippet to append the Task intake rules to ~/.codex/AGENTS.md
```

This puts the skills in `~/.agents/skills/` (Codex's user skill folder) and registers the hook in
`$CODEX_HOME/hooks.json` (default `~/.codex/hooks.json`).

**Trust the hook once.** Codex doesn't run new, non-managed hooks until you review them: start Codex, run
`/hooks` and trust the `agent-kickoff` entry.

## Use
- Type `$` to mention a skill (`$intake`, `$about-me`, `$kickoff`, `$brief`) or run `/skills`.
- The project memory file in Codex is `AGENTS.md`. If your team uses both tools, `kickoff` suggests
  writing `AGENTS.md` plus a one-line `CLAUDE.md` containing `@AGENTS.md`, so there's one source of truth.

## Skills only, through the Codex plugin marketplace
Codex can also read this repo's marketplace file:

```bash
codex plugin marketplace add rodtskjeg/agent-kickoff
codex plugin add agent-kickoff@agent-kickoff
```

This was tested with Codex CLI 0.162: the skills appear as `agent-kickoff:kickoff` and
`agent-kickoff:brief`. The plugin's hook registration is written for Claude Code, so for the session hook in
Codex use `./install.sh --codex`. If both end up registered, the hook prints its note only once per session.

## Differences from Claude Code

| | Claude Code | Codex |
|---|---|---|
| Skills folder (user) | `~/.claude/skills/` | `~/.agents/skills/` |
| Invoke a skill | `/kickoff` | `$kickoff` |
| Hook config | `~/.claude/settings.json` | `~/.codex/hooks.json` |
| Hook trust step | none | `/hooks` → trust once |
| Memory file | `CLAUDE.md` | `AGENTS.md` |
| Deny rules for secret files | `permissions.deny` | sandbox + a written rule in `AGENTS.md` |
