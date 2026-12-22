---
name: brief
description: Turn a task into a clear brief before any code is written. Interview the user until goal, scope, constraints and a runnable "done" check are clear, write the brief (SPEC.md for features), then hand over to the right workflow. Use when the user runs brief, says "interview me", or starts a non-trivial task whose goal, scope or done check is unclear.
---

# Task brief

Goal: no implementation starts until you could write the acceptance criteria.
Reply in the user's language.

## 1. Read before asking
Read the files, ticket text or errors the user gave you, and the relevant code. Never ask what the
code, docs or memory files already answer.

## 2. Classify the task (one line)
bug | feature | refactor | review | research | docs | learning | trivial
- **Trivial** (typo, rename, one-line fix with a clear symptom): don't interview. State your
  assumptions in one line and just do the task.
- **Bug with an exact error and a repro:** skip to step 4.

## 3. Interview
Use the structured question tool if you have one (AskUserQuestion in Claude Code); otherwise ask
numbered multiple-choice questions in plain text. At most 4 questions per round, highest impact first,
recommended option first. Fill only the gaps in this template:

```
GOAL:        one sentence, the outcome (not the method)
WHY:         who uses it, what triggered it, ticket, decisions already made
WHERE:       files/dirs to start from, patterns to follow
CONSTRAINTS: allowed/forbidden libraries, compatibility, don't-touch areas, ANTI-GOALS
SCOPE:       minimal OR ambitious (and what that means here)
DONE WHEN:   a runnable check (command) + behaviours to observe
EXAMPLES:    input -> expected output, or a similar existing implementation
```

Also ask, depending on the task:
- Bug: exact error text, repro command, expected vs actual, always or intermittent, what was tried.
- Feature: a similar feature to copy, API/UI contract, edge cases, an explicit out-of-scope list.
- Refactor: the pain point and the target structure; confirm "behaviour must not change".
- Review: the spec or ticket to review against, and what to focus on.
- Research: the decision it feeds, how deep to go, which sources count.

Stop as soon as you could write the acceptance criteria. Always ask about anti-goals, or the scope drifts.

## 4. Write it down and confirm
- Show the filled brief (10-20 lines) and one line on which model and effort fit the task.
- For a feature or a larger refactor, offer to save it as `SPEC.md` (or under `docs/specs/` if the repo
  has one) and recommend implementing in a fresh session: clear the context, then "implement @SPEC.md".
- Wait for the user's OK.

## 5. Hand over

| Task | Next step |
|---|---|
| Bug | failing test first, root cause before any change (superpowers:systematic-debugging if installed) |
| Feature / refactor | plan from the brief, then test-first (superpowers:writing-plans and test-driven-development if installed); review in a fresh session |
| Review | a fresh session given the brief and the diff, "report correctness gaps, skip style" |
| Research / docs | do it, cite sources or file paths, say what could not be verified |

Before reporting done, whatever the task: run the DONE WHEN checks, show the command and its output,
and say what could not be verified.
