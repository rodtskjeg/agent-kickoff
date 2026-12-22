# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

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

[1.0.0]: https://github.com/rodtskjeg/agent-kickoff/releases/tag/v1.0.0
