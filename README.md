<p align="center">
  <img src="docs/assets/cover.png" alt="agent-kickoff: your coding agent asks the right questions before it works" width="100%">
</p>

<p align="center">
  <a href="https://github.com/rodtskjeg/agent-kickoff/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/rodtskjeg/agent-kickoff/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
  <img alt="Claude Code plugin" src="https://img.shields.io/badge/Claude_Code-plugin-ff8a3d">
  <img alt="Works with Codex" src="https://img.shields.io/badge/OpenAI_Codex-supported-7dd3fc">
  <img alt="Agent Skills" src="https://img.shields.io/badge/Agent_Skills-SKILL.md-56d364">
</p>

<p align="center">
  <b>Your coding agent asks the right questions before it works, and keeps only the tools your repo needs.</b><br>
  A start menu, task intake for any kind of work, project onboarding, coding briefs and a token-saving tool advisor for <b>Claude Code</b>, <b>OpenAI Codex</b> and the <b>claude.ai</b> app.
</p>

---

Coding agents fail in predictable ways: they start building before the goal is clear, they guess at
commands the repo already documents, and they call work "done" without running anything.
**agent-kickoff** builds the fix into your agent:

- 🧭 **Every session starts with a plan.** A short start menu on your first message, then the agent names
  the task type, suggests the matching workflow and a model/effort level, before it does any work.
- 🙋 **Any task, not just code.** `intake` checks what it already knows, asks up to 4 multiple-choice
  questions only when the answers change the result, and then applies the best-practice playbook for
  research, lookups, writing, decisions, learning or coding.
- 👤 **It learns who you are, once.** `about-me` runs a 3-minute profile interview and saves it to your
  global memory file, so every later answer fits your level, language and rules.
- 🗺️ **New repo? Get onboarded.** `kickoff` scans the repo, asks you a few short questions, and gives you a
  workflow table with *this repo's* real test, lint and build commands.
- 📝 **Unclear task? Get a brief.** `brief` interviews you until there is a goal, a scope and a runnable
  "done" check, then writes `SPEC.md` and hands over to plan → tests → build.
- 🧰 **Only the tools this repo needs.** `stack` shows what each installed plugin costs per session,
  switches off the ones this repo doesn't need (for this repo only, with undo), and suggests at most
  three vetted tools such as Graphify, Context7 or Understand-Anything, with what each one installs.
- 🔒 **Hard rules stay hard.** Optional deny rules block reading `.env` files and force-pushing.

No servers, no network calls, no telemetry: Markdown skills and a few small Bash scripts.

## Quick start

**Claude Code** (plugin, recommended)

```text
/plugin marketplace add rodtskjeg/agent-kickoff
/plugin install agent-kickoff@agent-kickoff
```

**OpenAI Codex** (or a manual install for either tool)

```bash
git clone https://github.com/rodtskjeg/agent-kickoff.git
cd agent-kickoff
./install.sh --codex --dry-run   # see exactly what will change
./install.sh --codex             # then run /hooks in Codex once and trust the hook
```

Then **start a new session** and type `hi`: you get a short start menu. Using the claude.ai app?
See [docs/claude-app.md](docs/claude-app.md).

## How it works

<p align="center"><img src="docs/assets/how-it-works.svg" alt="New session → session hook routes the task: new repo → kickoff; unclear task → brief → SPEC.md → fresh session; bug or clear task → straight to work" width="100%"></p>

| Part | What it does | Why this mechanism |
|---|---|---|
| **Session hook + start menu** (`hooks/session-start.sh`) | On every new or cleared session, adds a short note to the agent's context: a start menu (full for your first 5 sessions, then one line) listing only what's relevant (about-me while you have no profile, kickoff in a repo you haven't onboarded to), plus routing rules for the first reply. Quiet on resume and compaction. | A hook always runs; instructions in a memory file are only followed most of the time |
| **`intake` skill** | Check first → PROCEED / ASSUME / ASK (up to 4 questions per round, recommended option first) / CONFIRM (irreversible steps) → restate goal and out-of-scope for an explicit yes → playbook per task type → evidence and what's unverified | One procedure for every kind of task, with a sense of how much to ask |
| **`about-me` skill** | Reads your existing profile, asks only about gaps, saves ~25 lines to your global `CLAUDE.md` / `AGENTS.md` after your OK, and prints a version for the claude.ai app | Every session starts already knowing you |
| **`kickoff` skill** | Read-only repo scan → 2-3 short question rounds → workflow table with real commands → optional setup (memory file, secret-file rules, learning style) → marks the repo as onboarded | A procedure you start on purpose is more reliable than always-on prose |
| **`stack` skill** | `audit.sh` (read-only JSON: project signals, installed plugins and their always-on token cost) → one table: disable here / add / keep, with token effect and what each tool installs → one yes → `toggle.sh` switches plugins for this repo only (`--scope local`, kept out of git) → re-audit, undo any time | Every enabled plugin costs context in every session; most repos need only a few |
| **`brief` skill** | Interviews you until GOAL, SCOPE, CONSTRAINTS and DONE WHEN are clear → `SPEC.md` for features → hand-over to the right workflow | Building from a written spec in a fresh session beats building inside a long chat |
| **Deny rules** (optional, Claude Code) | `Read(**/.env)`, `Read(**/.env.*)`, `Bash(git push --force:*)`, `Bash(git push -f:*)` | Permission rules are enforced in every mode |
| **Task intake rules** (optional) | When to ask, when to stop asking, when not to interview, added to your global `CLAUDE.md` / `AGENTS.md` | Sets the threshold so small tasks don't get interviews |

The method comes from Anthropic's published Claude Code best practices (interview → spec → fresh session →
independent review; enforce hard rules in code, not prose). The full guide is in [`docs/guide`](docs/guide).

## Usage

You never *have* to type a command: the agent offers the right one. But you can.

| You want to… | Claude Code | Codex | What happens |
|---|---|---|---|
| Any task where a wrong result costs time (research, a decision, a document…) | `/intake` | `$intake` | Up to 4 questions per round, a restate for your OK, then the playbook for that task type |
| Let the agent get to know you (once) | `/about-me` | `$about-me` | Short interview → profile in your global memory file |
| Start on an unfamiliar codebase | `/kickoff` | `$kickoff` | Repo facts table, short interview, workflow table, optional setup |
| Build a feature or a larger refactor | `/brief add rate limiting` | `$brief add rate limiting` | Interview incl. anti-goals → `SPEC.md` → "implement @SPEC.md" in a fresh session |
| Check which plugins and tools fit this repo, save tokens | `/stack` | `$stack` | One table (disable here / add / keep) with token effect; applied after one yes; `toggle.sh undo` reverts |
| Fix a bug | paste the exact error | paste the exact error | Reproduce → failing test → root cause → fix → show the test output |
| Get a review | new session or `/code-review` | new session or `codex review` | Review against the spec, skip style, findings with file:line |
| Stop the kickoff offer in a repo | say "don't ask again" | same | The repo is marked onboarded (stored outside the repo) |

With the plugin install, Claude Code may show the skills with a prefix, e.g. `/agent-kickoff:kickoff` or
`/agent-kickoff:brief`. In Codex, type `$` to pick a skill or run `/skills`.

See [docs/workflows.md](docs/workflows.md) for every task type step by step, and [examples/](examples) for sample sessions.

### What the start menu looks like

```text
› hi
  Ready. Quick options:
    /about-me  - one-time profile so every answer fits you (not set up yet)
    /kickoff   - get onboarded to this repo (new for you)
    /intake    - any task: I ask the right questions first, then use best practices for it
    /brief     - coding task -> SPEC.md
    /stack     - check which plugins and tools fit this repo (add / switch off to save tokens)
  Or just tell me what you're working on.
```

Start with a real task instead and you get one or two lines of routing ("research/decision, want me to
ask a few questions first?") rather than the menu. After five sessions the menu shrinks to one line.

## Installation in detail

### Claude Code: plugin

```text
/plugin marketplace add rodtskjeg/agent-kickoff
/plugin install agent-kickoff@agent-kickoff
```

or from a shell: `claude plugin marketplace add rodtskjeg/agent-kickoff && claude plugin install agent-kickoff@agent-kickoff`.
Update with `/plugin update agent-kickoff`, remove with `/plugin uninstall agent-kickoff`.
The plugin contains the skills and the hook. For deny rules and the Task intake rules, also run
`./install.sh --claude --deny-rules --snippet`, or copy them from [`templates/`](templates).

### Codex and manual installs: `install.sh`

| Flag | Effect |
|---|---|
| `--claude` | Skills → `~/.claude/skills/`, hook → `~/.claude/settings.json` |
| `--codex` | Skills → `~/.agents/skills/`, hook → `$CODEX_HOME/hooks.json` (default `~/.codex`) |
| *(neither)* | Installs for every tool it finds |
| `--deny-rules` | Claude Code: adds the four deny rules above |
| `--snippet` | Appends the Task intake rules to `~/.claude/CLAUDE.md` / `~/.codex/AGENTS.md` |
| `--dry-run` | Shows the plan and changes nothing |
| `--yes` | No confirmation prompt |

The installer **merges** into your existing JSON with `jq` (it never overwrites it), makes a timestamped
backup of every file it changes, refuses to replace a skill folder it didn't install, and can be re-run
safely. Everything it adds is recorded, so `./uninstall.sh` removes exactly that and keeps your own settings.

**Requirements:** `bash`, `git`, `jq`. macOS and Linux are tested in CI; on Windows use Git Bash or WSL.
**Codex:** Codex asks you to trust new hooks once: run `/hooks` and approve `agent-kickoff`.

### claude.ai app

No hooks there, so: paste [`templates/claude-app-preferences.md`](templates/claude-app-preferences.md)
into Settings → Profile → personal preferences, and upload the skill zips from the
[latest release](https://github.com/rodtskjeg/agent-kickoff/releases/latest). Details:
[docs/claude-app.md](docs/claude-app.md).

### Check that it works

1. Open a **new** session in any git repo and type `hi`. You should get a short menu of task types and an
   offer to run `kickoff`.
2. Claude Code: `/hooks` lists the SessionStart hook. Codex: `/hooks` shows it as trusted.
3. Run the tests: `bash tests/test-session-start.sh && bash tests/test-install.sh`.

## Configuration

| Setting | Default | Purpose |
|---|---|---|
| `AGENT_KICKOFF_STATE_DIR` | `~/.local/state/agent-kickoff` | Where onboarded repos, the session counter and per-session locks are recorded |
| `AGENT_KICKOFF_FULL_MENU_SESSIONS` | `5` | How many sessions show the full start menu before it shrinks to one line |
| `skills/kickoff/scripts/mark-done.sh --undo` | | Offer kickoff again for the current repo |
| `./uninstall.sh --purge` | | Also forget which repos were onboarded |

To change what the agent is told at session start, edit the text in `hooks/session-start.sh`. To change the
interview, edit `skills/*/SKILL.md`. Both are plain text.

### What `/stack` shows

```text
Tools for to-do-app-flutter (225 files, Dart, Flutter). Always-on now: ~10,900 tokens per session.

| Change       | Tool                | Why                                  | Effect                     |
|--------------|---------------------|--------------------------------------|----------------------------|
| Disable here | vercel              | no Vercel or Next.js in this repo    | -5,652 tokens per session  |
| Add          | context7            | Flutter moves fast; current docs     | Node 22.13+, OAuth sign-in |
| Keep         | understand-anything | 225 files and you are new here       |                            |

Apply: disable vercel here, install context7?  [all (recommended) / only disables / let me pick / none]
```

The disable affects only this repo; your global setup and other repos stay as they are. The tool list
lives in [`skills/stack/catalog.json`](skills/stack/catalog.json): every entry has its install command from
the project's own README, its license, and what it adds (hooks, MCP server, network, background service).
A weekly workflow checks every listed repo and opens an issue if one is archived, unlicensed or inactive.

## Privacy and safety

- The hook reads only the JSON the tool passes to it and runs `git rev-parse` to find the repo root. It
  never writes into your project and makes no network calls.
- State is a list of repo paths in `~/.local/state/agent-kickoff`, plus per-session lock folders that are
  cleaned up after two days.
- The skills tell the agent to list secret files by name only and never open them.
- `stack` reads plugin data with `claude plugin list` / `details`; it changes plugins only after your
  yes, only for the current repo, and records every change so `toggle.sh undo` restores it.
- Known limits: `Bash(git push --force:*)` matches only that word order (`git push origin main --force` is
  not blocked), and the `.env.*` rule also blocks `.env.example`. Skills and the routing note are
  instructions: the agent follows them most of the time, not always. See [docs/faq.md](docs/faq.md).

## The guide

The practices behind this repo, with sources and an action checklist (English and Russian):
[`docs/guide/guide-en.pdf`](docs/guide/guide-en.pdf) · [`docs/guide/guide-ru.pdf`](docs/guide/guide-ru.pdf)
(Markdown versions alongside). It covers Claude Code vs the Claude app, context and CLAUDE.md, ask-first
workflows, model and effort choice, and what the Claude Certified Architect exam teaches a daily user.

## Repository layout

```text
.claude-plugin/     plugin.json, marketplace.json, icon.png (Claude Code; Codex reads the marketplace too)
skills/intake/      SKILL.md: general task intake + playbooks per task type
skills/about-me/    SKILL.md: one-time profile interview
skills/kickoff/     SKILL.md + scripts/mark-done.sh: repo onboarding
skills/brief/       SKILL.md: coding task -> SPEC.md
skills/stack/       SKILL.md + catalog.json + scripts/audit.sh, toggle.sh: tool advisor
hooks/              session-start.sh (shared by both tools) + hooks.json (plugin registration)
templates/          task-intake.md (memory-file rules), claude-app-preferences.md
scripts/            package-skills.sh (skill zips for the claude.ai app)
install.sh          manual install for Claude Code and Codex
uninstall.sh        removes exactly what install.sh added
tests/              hook, installer and stack tests, static validation (run in CI on macOS and Linux)
docs/               workflows, Codex notes, FAQ, the guide (EN/RU), image sources
examples/           sample kickoff and brief sessions
```

## Contributing

Issues and pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md). Good first contributions:
better interview questions for a specific stack, support for another agent that reads `SKILL.md`, or a
translation of the guide.

## License

[MIT](LICENSE). agent-kickoff is a community project and is not affiliated with or endorsed by Anthropic or
OpenAI. "Claude", "Claude Code", "Codex" and "OpenAI" are trademarks of their respective owners.
