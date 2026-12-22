# Example: kickoff in a new repo

*Illustrative transcript, shortened. Wording varies between models and runs.*

```text
› hi

● New repo: you haven't been onboarded to payments-service yet. Want me to run kickoff?
  (repo scan, 2-3 short question rounds, a workflow table with this repo's commands)
  Or tell me the task: bug · feature · refactor · review · learn · research · docs

› yes

  Repo facts
  | Fact            | Value                                  | Source              |
  |-----------------|----------------------------------------|---------------------|
  | Stack           | TypeScript, Node 22, pnpm              | package.json        |
  | Tests           | pnpm test (vitest)                     | package.json        |
  | Lint / types    | pnpm lint, pnpm typecheck              | package.json        |
  | CI              | GitHub Actions: lint, test, build      | .github/workflows   |
  | Branch          | main, up to date with origin           | git                 |
  | Memory files    | none                                   |                     |
  | Secret files    | .env.local (not opened)                |                     |

? What will you mostly do here?
  1. Feature work (recommended)   2. Bug fixing   3. Reviews   4. Learning the code
? How well do you know this codebase?
  1. New to it   2. Somewhat   3. Well
? Any areas that must not be touched?
  1. src/legacy/billing (generated)   2. None   3. Other…

  Workflow for payments-service
  | Task    | Start with           | Done when                                   |
  |---------|----------------------|---------------------------------------------|
  | Bug     | exact error + repro  | failing test → fix → pnpm test green         |
  | Feature | /brief               | SPEC checklist + pnpm lint typecheck test    |
  | Review  | fresh session        | findings with file:line, style skipped       |
  Tips: tests need `docker compose up db`; never edit src/legacy/billing.

  Setup (each needs your OK):
  1. Create AGENTS.md + a CLAUDE.md that imports it (under 200 lines)
  2. Deny reading .env.local
  3. Explanatory output style while you learn the repo

✓ Kickoff done; repo marked as onboarded. Next: /clear, then start your first task with /brief.
```
