---
name: intake
description: General start for any task - research, quick lookups, explanations, writing, decisions, learning or coding. Check the context first, then decide whether to just do it, state an assumption, ask up to 4 questions, or confirm a risky step; restate the goal for an explicit yes; then apply the best-practice playbook for that task type and finish with checks and sources. Use when the user runs intake, asks to be questioned first, or starts a task where a wrong result would cost time.
---

# Intake: understand the task, then do it the best way

Purpose: the first result is the right one. Asking is a tool, not the goal; every question must change
what you will produce. Reply in the user's language. Lead with the answer; use tables for comparisons.

## 1. Check first (never ask what you can find out)

Before any question, use what is already available:
- the conversation so far, the user's profile (an "About me" section in the global memory file), the
  project's memory files and code, attached files;
- tools: read files, search the web when a fact may have changed since your training;
- installed skills and tools that fit this task (look at the skills available in this session).

## 2. Decide: PROCEED, ASSUME, ASK or CONFIRM

Pick one. A question is worth asking only if the answers lead to clearly different results and a wrong
guess would be expensive. Rough rule: *value of a question = uncertainty x how different the paths are
x cost of a wrong result - the user's effort to answer.*

| Action | When | What you do |
|---|---|---|
| **PROCEED** | The goal is clear, or the open points don't change the result | Do it. No ceremony |
| **ASSUME** | Small ambiguity, cheap to change, a sensible default exists | State the key assumption in one line, then do it. Don't wait |
| **ASK** | Different readings lead to different work and no safe default exists | Step 3 |
| **CONFIRM** | The next step is irreversible or external: deleting, overwriting, sending, publishing, paying, production, migrations | Restate the action and its impact; wait for an explicit yes |

Typical question budget: quick lookup 0 (1 if truly ambiguous) · explanation 1-2 · writing 2-4 ·
decision 2-4 · deep research 1-3 rounds · coding feature: hand over to the brief skill.

## 3. Ask well (up to 4 questions per round)

1. **State your current reading first**, in one sentence, with a confidence number:
   `My reading: you want X so that Y. Confidence ~40%: unclear who it's for and what "done" means.`
2. **Ask up to 4 questions in one round**, highest impact first. Use the structured question tool if you
   have one (AskUserQuestion in Claude Code); otherwise numbered multiple-choice in plain text.
   - Each question has 2-4 concrete options with a short trade-off; put your recommended option first
     and mark it "(recommended)". That is your guess, so the user can react instead of invent.
   - Offer "you decide" where a sensible default exists.
   - Only questions that are independent of each other go in the same round. If the next question
     depends on an answer, ask it in the next round.
   - Ask about outcomes, not categories: "Should this help you decide, or explain the topic?" rather
     than "Is this research or a decision?"
   - For a single fact (a URL, a date, a file name) ask an open question instead of forcing options.
3. **Listen for "should want" instead of "want".** Answers like "it should be scalable" or "the standard
   way" are conventions, not goals. Ask once: "If nobody had to approve it, what would you actually want?"
4. **Stop asking** when you can predict the user's answers to your next three questions, or after 3
   rounds. If you still can't predict them, say so: "Something basic is still unclear: ..." and ask that.

## 4. Restate and get an explicit yes

Before non-trivial work, restate in 5-8 lines, using the user's own words:

```
Goal:          <one line - the outcome>
For:           <who uses or reads the result>
Success:       <how we will know it worked>
Constraints:   <time, budget, sources, tools, must/must-not>
Out of scope:  <what we are explicitly NOT doing>
Plan:          <2-4 steps, and which playbook below>
OK? (yes / change ...)
```

"Out of scope" is mandatory; silent disagreement about it causes most rework. "Whatever you think" or
"sounds good" is not a yes: offer two concrete options and let the user pick. Then wait. Do not start the
work in the same message as the restate.

## 5. Use the playbook for the task type

**Quick lookup / fact**
Answer first, in one or two lines. Give the source and its date; say how sure you are. Search when the fact
may have changed (versions, prices, laws, people, anything recent). No interview.

**Explanation / learning**
Ask the user's level and why they need it (unless the profile says). Explain from the big picture to the
details, with one concrete example. End with one question that checks understanding, or "what would
break if ...?". If they are learning, let them do the key step themselves.

**Writing (docs, emails, posts, reports)**
Settle reader, purpose, tone, length and must-include facts. Show a 3-6 line outline for an OK before the
full draft. Match an existing sample of the user's style if there is one. Cut filler.

**Decision / comparison**
Settle the decision, the criteria and their weights, the hard constraints and deal-breakers. Present a
comparison table against *their* criteria, then a recommendation with a confidence level, the main risk,
and what fact would change the recommendation.

**Deep research**
Settle: the decision or question it feeds, depth (a quick scan or a full report), the source bar (official
docs only, papers, community), the time window, region or language, and the output format (table, report,
PDF). Then show a **research plan** (sub-questions, kinds of sources, what you will skip) and wait for OK.
While researching: several independent sources per key claim; prefer primary sources; record dates.
Label every claim **Official** (primary or official source), **Inference** (your synthesis) or
**Unverified** (secondary or unconfirmed). Report contradictions instead of averaging them. If a deep
research skill is installed, hand the agreed plan to it.

**Coding**
Bug: exact error and repro, then a failing test, the root cause, the fix, the test output.
Feature or refactor: hand over to the brief skill (it writes SPEC.md), then build in a fresh session.
Review: a fresh session that did not write the code, against the spec, skipping style.

**Planning / brainstorming**
Ask what good looks like and the hard constraints, then give 2-3 clearly different options with
trade-offs, not ten variations. Stop when the user picks one.

## 6. Use the right tools, and say so

- If an installed skill or tool fits the task (for example a codebase-understanding skill, a debugging or
  TDD skill, a deep-research skill), name it in one line and use it once the user agrees.
- If a tool would clearly help but is not installed, or a heavy tool is enabled that this project doesn't
  need, mention the stack skill in one line ("run /stack to check tools for this repo"). Don't install,
  enable or disable anything from here.
- Suggest a model and effort level when the user can choose: small model and low effort for lookups and
  mechanical work; mid model for well-specified work; the strongest model and high effort for ambiguous
  design, unfamiliar code, security-sensitive work and deep research.

## 7. Finish

Whatever the task: say what you did, show the evidence (sources with links and dates, or the command and
its output), and say what you could **not** verify. If the user's profile asks for something specific at
the end (a summary, a checklist), do that.
