---
name: kickoff
description: Onboard the user to a codebase they are new to. Inspect the repo read-only, interview them in a few short rounds, recommend a working workflow with this repo's real commands, and offer minimal setup (project memory file, secret-file rules, learning style). Use when the user runs kickoff, accepts the "new project" offer from the session hook, or says they are starting on or new to a codebase.
---

# Project kickoff

Goal: in about ten minutes the user knows how to work in this repo with a coding agent, and the
repo has the minimum setup that makes the agent effective. Explain each recommendation in one line
(what and why). Reply in the user's language. Lead with the answer; use tables for comparisons.

## 1. Look first (read-only, no questions yet)

Collect facts so you never ask what the repo already answers:
- `git fetch`, then branch, remote, ahead/behind. Tell the user if their branch is behind.
- Stack and package manager (package.json, pyproject.toml, go.mod, Cargo.toml, pubspec.yaml, pom.xml, ...).
- The exact commands for test, lint, typecheck, build and run. Note the ones that are missing.
- CI config, README, CONTRIBUTING, and any agent memory files (CLAUDE.md, AGENTS.md, .claude/, .agents/).
- Shape: top-level folders and main entry points.
- Secret files that exist (.env*, *.pem, credentials*): list names only, never open them.

Show a short table: fact | value | where you found it.

## 2. Interview (2-3 rounds, at most 4 questions per round)

Use the structured question tool if you have one (AskUserQuestion in Claude Code); otherwise ask
numbered multiple-choice questions in plain text. Put the recommended option first. Ask only what
step 1 could not answer, and stop as soon as you can write step 3.
- Round 1, the user: their role here (features, bug fixing, review, maintenance, learning), how well
  they know this codebase and stack, and whether they want to learn or mostly get things done.
- Round 2, the project: risky or don't-touch areas, how "done" is checked (tests, manual QA, review),
  branch and PR conventions, anything the docs get wrong.
- Round 3, only if useful: the first concrete task they plan to do.

## 3. Recommend the workflow for this repo

Fill this table with the repo's real commands and paths:

| Task | How to start | Workflow | Done when | Model / effort |
|---|---|---|---|---|
| Bug | paste the exact error and repro steps | reproduce, failing test, root cause, fix | `<test cmd>` green, repro clean | strongest model, high effort if the code is unfamiliar |
| Feature | the brief skill | interview, SPEC.md, fresh session, plan, test-first, review in another session | SPEC checklist met, `<test/lint/typecheck>` pass | mid model if well specified, strongest if ambiguous |
| Refactor | the brief skill, "behaviour stays the same" | characterization tests first, small steps | same tests green before and after | strongest model, high effort |
| Review | a fresh session | review against the ticket or spec, skip style | findings with file:line | strongest model |
| Learn the codebase | read-only / plan mode | trace one real request end to end, cite file:line, user spot-checks 2-3 | the user can explain the flow | mid model |
| Trivial | just ask | do it and state assumptions | `<lint cmd>` | smallest model, low effort |

If the superpowers skills are installed, name them in the Workflow column (systematic-debugging,
brainstorming, writing-plans, test-driven-development). Then add 3-5 tips specific to this repo
(for example "tests need Docker running" or "src/gen is generated, never edit it"). Remind the user:
one task per session, clear the context between tasks, work on a branch, read the diff before committing.

## 4. Offer setup (each item needs the user's OK; apply only what they accept)

1. **Project memory file.** Claude Code reads `CLAUDE.md`, Codex reads `AGENTS.md`. If the team uses
   both tools, write `AGENTS.md` and a one-line `CLAUDE.md` containing `@AGENTS.md`, so there is one
   source of truth. Keep it under about 200 lines and include only what the agent cannot learn from the
   code: exact commands, gotchas, decisions, don't-touch areas, conventions. If a file exists, propose
   changes as a diff. Ask whether to commit it (shared with the team) or keep it personal
   (`CLAUDE.local.md`, or gitignored).
2. **Secret files.** Claude Code: add deny rules for this repo's secret files to
   `.claude/settings.local.json`, for example `"Read(./config/secrets.yml)"`. Codex: add a "never read
   these files" line to AGENTS.md and keep the sandbox on.
3. **Learning style.** If the user wants to learn, suggest the explanatory output style
   (Claude Code: `/output-style explanatory`, or `learning`).
4. **Missing checks.** If there is no test or lint command, say so and agree how "done" will be verified.
5. **Tools for this repo.** Offer the `stack` skill: it checks which installed plugins fit this repo,
   suggests at most 3 vetted tools, and can switch off unneeded plugins for this repo only to save
   tokens. Don't install or toggle anything from kickoff itself.

## 5. Finish

- Mark the repo as onboarded so the hook stops offering kickoff: run `scripts/mark-done.sh` from this
  skill's folder, inside the repo. Do this when kickoff is finished, or when the user says "don't ask again
  for this repo". If they only say "not now", do not mark it. (`scripts/mark-done.sh --undo` re-enables it.)
- End with what was set up, what was skipped, and the first step to take next, usually: clear the
  context, then start the first task with the brief skill or the bug recipe.
