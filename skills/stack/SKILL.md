---
name: stack
description: Tool advisor - audit the installed plugins, skills and MCP servers against the current project, then suggest what to add (from a vetted catalog) and what to switch off for this repo only to save tokens. Applies changes after one yes, with undo. Use when the user types /stack, asks which tools or plugins to use, wants to save tokens or context, or accepts the "tools for this repo" step of kickoff.
---

# stack: the right tools for this project, and nothing extra

Every enabled plugin costs context in every session, whether this project needs it or not. This skill
checks what is installed, what the project actually is, and proposes a short list of changes.
It never installs or toggles anything without one explicit "yes".

Scripts live next to this file: `scripts/audit.sh` (read-only facts as JSON) and `scripts/toggle.sh`
(per-repo enable/disable with undo). The catalog is `catalog.json`.

## 1. Audit (read-only)

Run from the project directory:

```bash
bash <this-skill-dir>/scripts/audit.sh
```

It prints JSON: `signals` (files, docs, languages, frameworks, web UI, code), `installed` plugins with
`always_on_tokens` and `relevant` true/false/null, `always_on_total`, `suggest` (catalog tools that
match a signal and are not installed), `on_request` (tools to mention only when the user's goal calls
for them), `consider_disable` (enabled plugins that don't fit this project), `unrated` (enabled plugins
the catalog doesn't know, with their cost).

If `jq` is missing, say so and stop. If the `claude` command is missing (e.g. in Codex), the audit still
gives signals and suggestions; skip the plugin parts.

## 2. Judge, don't just copy

The script matches simple signals. You add judgement:
- **Disable candidates**: list `consider_disable`. For `unrated` plugins, decide from their name and the
  project; list only clear mismatches (e.g. video or slide tools in a backend repo). Never suggest
  disabling something the user mentioned, or this plugin (agent-kickoff).
- **Add candidates**: at most 3 from `suggest`, the ones that fit the user's goal. Drop one if it
  overlaps with an installed tool (see `overlaps` in the catalog). Mention an `on_request` tool only if
  the user asked for that need (memory across sessions, shorter answers, cost tracking, packing a repo
  for a chat app).
- If the user profile says they are learning a codebase, prefer understanding tools over
  answer-shortening ones.

## 3. Propose one table, then ask once

```
Tools for <repo> (<signals in a few words>). Always-on now: ~<total> tokens per session.

| Change | Tool | Why | Effect |
|---|---|---|---|
| Disable here | vercel | no Vercel or Next.js in this repo | -5,652 tokens per session |
| Add | context7 | Flutter changes fast; current docs | needs Node 22.13+, signs in (OAuth), queries context7.com |
| Keep | understand-anything | 225 files, you're new here | |
```

Under the table, for every **add**: what it installs (hooks, MCP server, background service, network,
API key), from the catalog's `adds` and `warning`, plus license and repo link. Do not hide a
background service, telemetry or a sign-in.

Then ask one question (AskUserQuestion when available), e.g.
"Apply: disable vercel here, install context7?" with options: all of it (recommended) / only the
disables / let me pick / none.

## 4. Apply (only after yes)

- **Disable / enable for this repo only (Claude Code):**
  `bash <this-skill-dir>/scripts/toggle.sh disable <plugin@marketplace> ...`
  It runs `claude plugin disable --scope local` in the repo root, so only this repo changes; the
  setting lives in `.claude/settings.local.json`, which the script keeps out of git. Global settings
  and other repos are untouched.
- **Install**: show the exact commands from the catalog's `install.claude` / `install.codex` and run
  them only if the user said yes to that tool. Slash commands such as `/plugin install` can't be run
  from a script: ask the user to type them. Never invent an install command; if the catalog has none
  for this tool, link its docs.
- **Codex**: there is no verified per-project plugin switch. Suggest only, and show
  `codex plugin` commands for the user to run.

## 5. Verify and hand over

- Re-run the audit and show the new always-on total next to the old one.
- Say: "Run /reload-plugins (or start a new session) for this to take effect."
- Undo, any time: `bash <this-skill-dir>/scripts/toggle.sh undo` (`status` lists the changes).
- Say what you could not verify (e.g. MCP servers' token cost isn't in the numbers; installs not yet
  tested in this session).

## Rules
- Facts from the audit and catalog only; if a number is unknown, say "unknown", don't estimate.
- The catalog was verified on the date in `catalog_verified`; if it is older than ~3 months, say so.
- Never disable for all repos (`--scope user`) unless the user asks for exactly that.
- Never install anything as a side effect of intake, kickoff or another skill: they point here.
