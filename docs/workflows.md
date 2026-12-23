# Workflows by task type

The `intake` skill applies these playbooks for you; this page is the reference.

The session hook names one of these at the start of every session. Each one ends the same way: **run the
checks, show the command and its output, and say what could not be verified.**

## Bug
1. Paste the **exact** error text and how to reproduce it. Exact wording is evidence; don't paraphrase.
2. The agent reproduces it and writes a **failing test** that captures it.
3. It finds the **root cause** before changing anything. (superpowers: `systematic-debugging`)
4. Fix, then show the test passing and the original repro clean.
5. Raise the effort level for code you didn't write, flaky tests and schema changes.

## Feature
1. Run `brief`. It interviews you about goal, scope, constraints, anti-goals and a runnable DONE WHEN.
2. It writes `SPEC.md`.
3. **Clear the context** (`/clear`) or start a new session: "implement @SPEC.md".
4. Plan → tests first → build in small steps. (superpowers: `writing-plans`, `test-driven-development`)
5. Review in a **different** session (or `/code-review`) against `SPEC.md`: "report correctness gaps, skip style".

## Refactor
1. `brief` with the pain point, the target structure and "behaviour must not change".
2. Characterization tests first, so the current behaviour is pinned down.
3. Small steps; the same tests stay green before and after; small diffs.

## Review
1. Use a session that did **not** write the code. The writer rarely questions its own reasoning.
2. Give it the spec or ticket and the diff. Ask for correctness gaps with file:line, and to skip style.
3. For multi-file changes: one pass per file plus one cross-file pass.

## Learning a codebase
1. Read-only, plan mode, explanatory output style (`/output-style explanatory`).
2. Go broad to narrow: trace **one real request** end to end, with file:line citations.
3. Spot-check 2-3 citations yourself. Ask conceptual questions before asking for code.
4. Finish each change with "explain this diff as if I must defend it in review; what could break?"

## Research
State the decision it feeds, how deep to go and which sources count. Claims must link to sources you can
open; conflicting sources are reported, not averaged.

## Docs
Audience, purpose and a style sample. The agent reads the actual code; a human checks the result against it.

## Trivial
Typo, rename, a one-line fix with a clear symptom: no interview. The agent states its assumptions in one
line and does it.

## Model and effort

| Situation | Model tier | Effort |
|---|---|---|
| Rename, formatting, boilerplate | smallest (Claude Haiku) | low |
| Planned feature, tests, UI change, clear small bug | mid (Claude Sonnet) | medium |
| Unfamiliar-code bug, flaky test, schema change | strongest (Claude Opus) | high / xhigh |
| Ambiguous design, large refactor, security-sensitive code | strongest | high |
| Hard, long, unattended work | the most capable available | max |

Raising effort is usually cheaper than switching to a bigger model for a single tricky step. In Codex, use
the equivalent model tiers and reasoning-effort setting.
