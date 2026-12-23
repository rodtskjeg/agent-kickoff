# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [1.2.0] - 2026-12-23

### Added
- `stack` skill: a tool advisor. It audits installed plugins (with their always-on token cost) against
  the project's signals, suggests at most 3 tools from a vetted catalog, and proposes switching off
  plugins this repo doesn't need, all in one table and applied after one yes.
- `skills/stack/scripts/audit.sh`: read-only JSON facts (project signals, installed plugins and their
  token cost, matches, disable candidates).
- `skills/stack/scripts/toggle.sh`: enable/disable plugins for this repo only
  (`claude plugin … --scope local`), kept out of git, with `status` and `undo`.
- `skills/stack/catalog.json`: 10 vetted tools (Graphify, Understand-Anything, Context7, Serena,
  claude-mem, caveman, superpowers, agent-skills, Repomix, ccusage) with install commands from their
  READMEs, what each adds (hooks, MCP, network, background services), license and overlaps.
- Weekly catalog freshness workflow: opens an issue if a listed repo is missing, archived, unlicensed
  or inactive for 180 days. `tests/validate.sh` checks the catalog schema.
- Start menu lists /stack inside git repos; kickoff offers it as its last setup step.

## [1.1.0] - 2026-12-23

### Added
- `intake` skill: a general start for any task (lookup, explanation, writing, decision, research, coding).
  Checks context first, then just does it, states an assumption, asks up to 4 multiple-choice questions,
  or confirms a risky step; restates goal and out-of-scope for an explicit yes; then applies a playbook
  per task type and finishes with evidence and what is unverified.
- `about-me` skill: a one-time profile interview that fills only the gaps and saves a short profile to the
  global `CLAUDE.md` / `AGENTS.md` after your OK.
- Adaptive start menu in the session hook: full menu for the first 5 sessions, then one line; lists
  about-me only while no profile exists and kickoff only in repos you haven't onboarded to; a real task in
  the first message gets routing instead of the menu.
- claude.ai app support: a personal-preferences text and skill zips (`scripts/package-skills.sh`).

### Changed
- `install.sh` / `uninstall.sh` handle every skill in the repo; uninstall keeps your about-me profile.
- The Task intake snippet now points to the intake skill.

## [1.0.0] - 2026-12-22

### Added
- `kickoff` skill: read-only repo scan, short interview, workflow table with the repo's real commands, optional setup.
- `brief` skill: task interview (GOAL … DONE WHEN), `SPEC.md` for features, hand-over to the matching workflow.
- Session-start hook shared by Claude Code and OpenAI Codex: routes the task, offers kickoff in new repos, prints once per session.
- Claude Code plugin and marketplace manifests (`/plugin marketplace add rodtskjeg/agent-kickoff`).
- `install.sh` / `uninstall.sh` for Claude Code and Codex: merge-not-overwrite, backups, dry run, exact uninstall.
- Optional deny rules (`.env` files, force-push) and Task intake rules for `CLAUDE.md` / `AGENTS.md`.
- Tests for the hook and the installer, static validation, CI on macOS and Linux.
- Best-practices guide in English and Russian (PDF and Markdown).

[1.2.0]: https://github.com/rodtskjeg/agent-kickoff/releases/tag/v1.2.0
[1.1.0]: https://github.com/rodtskjeg/agent-kickoff/releases/tag/v1.1.0
[1.0.0]: https://github.com/rodtskjeg/agent-kickoff/releases/tag/v1.0.0
