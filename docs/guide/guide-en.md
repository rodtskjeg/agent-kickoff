# Brief Claude better, verify harder, learn faster

**Use Claude Code for anything that touches a repo, and use the Claude app for conversation, research and thinking that needs no repo access. The gain comes from four habits, not from clever prompts: give Claude what it cannot see, give it a pass/fail check, enforce hard rules with hooks or deny rules instead of prose, and reset context between tasks.** Anthropic's current guidance is lighter than the 2025 version because defaults improved. Phrases like "think hard" and ALL-CAPS emphasis are now explicitly listed as things to stop doing ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)). For the common wish "ask me questions before you build", Anthropic documents an interview pattern ("interview me until you could write the spec, then write it to SPEC.md"). A global CLAUDE.md line can trigger it, but it needs a threshold, because newer models already over-ask at low effort ([Sonnet 5.5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5)). If you are still learning a codebase, the main risk is not speed. Anthropic's own randomized trial found that engineers who delegated everything to AI scored about 50% on a comprehension quiz versus about 67% for the control group ([Anthropic research](https://www.anthropic.com/research/AI-assistance-coding-skills)). The Claude Certified Architect – Foundations exam is mostly about building agents with the API and Agent SDK. Its Domain 3 (Claude Code configuration, 20%) and its recurring principles (code over prompts for rules, independent reviewers, explicit context passing) apply directly to your daily work. At the time of writing, registration appears to be limited to partner organisations, so most readers can study its public guide but not sit the exam (see the exam section). Evidence labels used below: **[Official]** is Anthropic documentation, **[Inference]** is my synthesis from official material, and **[Unverified]** is a claim from secondary sources or one I could not confirm. This report reflects docs read in Dec 2026, and Claude Code changes fast.

## Claude Code owns the repo and the app owns the conversation

Claude Code is "an agentic coding tool that reads your codebase, edits files, runs commands, and integrates with your development tools," and it runs in the terminal, IDEs, the desktop app and the browser ([overview](https://code.claude.com/docs/en/overview)). All local surfaces use the same engine and share settings, `CLAUDE.md` and `.mcp.json` ([platforms](https://code.claude.com/docs/en/platforms)). So the real choice inside Claude Code is ergonomics: the CLI has the full feature set, the Desktop app adds a visual diff viewer and parallel sessions, IDE extensions give inline diffs, and cloud sessions keep running after you close the laptop ([platforms](https://code.claude.com/docs/en/platforms); [cloud](https://code.claude.com/docs/en/claude-code-on-the-web)). The Claude app (claude.ai, desktop, mobile) offers chat, Projects (workspaces with files and custom instructions) and memory ([Anthropic Academy](https://academy.claude.com/tutorials/navigating-the-claude-desktop-app); [Projects](https://support.claude.com/en/articles/9517075-about-projects)). Anthropic publishes no "app for X, Code for Y" table for developers, so the mapping below is my inference from feature docs.

| Task | Best surface | Label | Why |
|---|---|---|---|
| Learn a new codebase | Claude Code (read-only, Plan mode) | Inference | It reads the real repo and can cite file paths |
| Bug with trace or failing test | Claude Code | Inference | Reproduces, runs tests, iterates |
| Feature, refactor | Claude Code (IDE or Desktop for diff review) | Inference | Edits, tests, commits; worktrees for parallel work |
| Code review | Claude Code `/code-review` or a second session | Official | A fresh reviewer that has not seen the code written does better ([best practices](https://code.claude.com/docs/en/best-practices)) |
| Long unattended task | Cloud sessions, scheduled tasks | Official | Keep running offline; need GitHub access |
| "Which approach?" with no repo dependence | App chat or a Project | Inference | Lower overhead; no repo needed |
| Concept explained, quick Q&A | App chat | Inference | Cheap and fast |
| Web research on libraries or vendors | App chat with web search or Research | Unverified | I did not read a primary page on the Research feature |
| Docs for code | Claude Code | Inference | Docs should match the actual code |

The two surfaces do not share context automatically, and the app cannot touch your repo, so switching surfaces loses the chat. The practical bridge is a file: brainstorm in the app, distil the result into `SPEC.md` in the repo, then start a fresh Claude Code session from it. This handoff is my synthesis, but it matches Anthropic's documented "interview, write SPEC.md, fresh session to build, separate reviewer" flow ([best practices](https://code.claude.com/docs/en/best-practices)). Keep stable repo facts in the repo's `CLAUDE.md`, personal working preferences in `~/.claude/CLAUDE.md`, and background reading in an app Project. Do not confuse classic Projects with the newer beta "projects" that coordinate parallel cloud threads ([Projects](https://support.claude.com/en/articles/9517075-about-projects)). One naming trap: Cowork is a separate desktop mode aimed at non-developer file and document work, so it is not your main tool. A blog claim that Cowork was folded into the main product in Sept 2026 is **[Unverified]**.

## Context is a brief per task plus a short CLAUDE.md

Anthropic defines context engineering as curating the smallest set of high-signal tokens the model sees, because recall degrades gradually as the window fills ("context rot") ([Anthropic engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)). Windows are now 1M tokens with auto-compaction, so running out is rare, but unrelated history still costs money and dilutes focus, and `/clear` between unrelated tasks remains the advice ([best practices](https://code.claude.com/docs/en/best-practices)). Two layers matter. `CLAUDE.md` is loaded every session, so every line costs attention on every task; keep each file **under about 200 lines**, concrete and verifiable, and limited to what Claude cannot learn from the repo: exact test, typecheck and lint commands, misleading code areas, decisions not in the repo, and anything you corrected twice ([memory docs](https://code.claude.com/docs/en/memory)). Anthropic's test for each line is "Could it find this by reading the code? Would it actually go and look?" If both are yes, delete it. Files stack (managed policy, then `~/.claude/CLAUDE.md`, then project `CLAUDE.md`, then gitignored `CLAUDE.local.md`) rather than override each other. Path-scoped `.claude/rules/*.md` files with a `paths:` glob load only when matching files are touched, and skills hold multi-step procedures that load on demand ([memory docs](https://code.claude.com/docs/en/memory)). The second layer is the task brief, which is a per-session message. Anthropic's examples contrast "fix the login bug" with "users report login fails after the session times out; look at token refresh in `src/auth/`, write a failing test that reproduces it, then fix it" ([best practices](https://code.claude.com/docs/en/best-practices)). Hand over material with `@path`, screenshots and piped output instead of describing it.

The skeleton below is **[Inference]**. It is my synthesis of Anthropic's principles (files, symptom, what "done" looks like, scope, preferences), not an Anthropic template. Drop the sections that do not apply.

```
GOAL: one sentence, the outcome (not the method)
WHY: who uses it, what triggered it, ticket links, decisions already made
WHERE: @files/dirs to start from, patterns to follow
CONSTRAINTS: allowed/forbidden libs, compatibility, don't-touch areas, anti-goals
SCOPE: minimal OR "be ambitious" (+ what you expect)
DONE WHEN: a runnable check (command) + behaviours to observe
EXAMPLES: input -> expected output, or a similar existing implementation
PROCESS: plan first and wait for my OK? interview me first?
REPORT: changes, commands run with output, what was NOT verified
```

| Task | What to add to the skeleton | Done when | Source status |
|---|---|---|---|
| Bug | Exact error text, repro command, expected vs actual, intermittent or consistent, what you tried; "write a failing test, find the root cause first" | Failing test passes and the original repro is clean | Official recipe ([common workflows](https://code.claude.com/docs/en/common-workflows)); template is inference |
| Feature | User goal, a similar feature to mirror, API/UI contract, edge cases, out-of-scope list; interview, then SPEC.md, then a fresh session | SPEC.md checklist met, tests, typecheck and lint pass | Interview is official; rest inference |
| Refactor | Pain point, target structure, "same behavior", characterization tests first, small increments | Same tests green before and after, small diff | Official sequence ([common workflows](https://code.claude.com/docs/en/common-workflows)) |
| Review | The spec or ticket, focus areas, "report gaps that affect correctness and skip style", fresh session | Findings tied to the spec with code references | Official; "skip style" stops a reviewer inventing issues ([best practices](https://code.claude.com/docs/en/best-practices)) |
| Learn a codebase | Your level, "broad to narrow" questions, trace one real request end to end, cite file:line, read-only; a subagent for heavy exploration | You spot-check 2–3 cited paths yourself | Official recipe ([common workflows](https://code.claude.com/docs/en/common-workflows)); spot-check is inference |
| Research | The decision it feeds, depth budget, source bar, citations, what to do on conflicting sources | Claims linked to sources you can open | Inference |
| Docs | Audience, purpose, style sample, required facts; have Claude read the code | A human checks against the real code | Official recipe, inference on checks |

For a learner, the most important addition is a comprehension habit. Anthropic's trial (52 mostly junior engineers learning a new library) found the largest quiz gap on debugging, no statistically significant speed gain, and better retention for people who asked conceptual questions or requested explanations after generation. The authors state they cannot claim causation for the interaction patterns ([Anthropic research](https://www.anthropic.com/research/AI-assistance-coding-skills)). The built-in **Explanatory** output style adds insight blocks explaining choices, and **Learning** also leaves small `TODO(human)` pieces for you to write; switch with `/output-style` ([output styles](https://code.claude.com/docs/en/output-styles)). My suggested routine **[Inference]** is to use Explanatory while onboarding to a repo, ask conceptual questions before asking for code, and finish each change with "explain this diff as if I must defend it in review; what could break?"

## Ask-first behavior: interview, plan mode, and a threshold

There are three mechanisms, and they differ in reliability. First, an explicit interview prompt is **official**: "I want to add rate limiting to the public API but haven't thought it through yet. Interview me until you could write the spec, then write it to SPEC.md." Claude returns multiple-choice questions, and you then build in a fresh session so the work starts with a clean context and a written definition of done ([best practices](https://code.claude.com/docs/en/best-practices)). The exam guide lists the same interview pattern as a technique for surfacing unconsidered issues before implementing ([exam guide, task 3.5](https://cc.sj-cdn.net/instructor/6nizmqk8tpzpfjvt6qmmav7rh/public/1794946250/Claude_Certified_Architect_-_Foundations_Exam_Guide.pdf)). Second, Plan mode (`Shift+Tab`, `/plan`, or `--permission-mode plan`) makes Claude explore and propose before editing, and the exam guide recommends it for multi-file, architectural or multiple-valid-approach work and direct execution for clear single-file fixes ([permission modes](https://code.claude.com/docs/en/permission-modes); exam guide, task 3.4). This matters more now because new terminal and VS Code sessions start in **auto mode**, which approves routine actions via a classifier ([best practices](https://code.claude.com/docs/en/best-practices)), so "wait for my OK" instructions are your safety net. Third, a standing line in `~/.claude/CLAUDE.md` is the weakest form, since Anthropic classifies CLAUDE.md as advisory (the model decides) rather than enforced. Expect it to be followed almost always, not always.

The threshold matters because Sonnet 5.5 at low or medium effort already tends to pause for questions it could answer itself, and Anthropic's sample fix is "only stop to ask when you can't go on without the user or before a risky step" ([Sonnet 5.5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5)). A global "always ask" rule would therefore produce noise on small tasks. My suggested trigger **[Inference]** is to interview when you cannot yet state the acceptance criteria in two sentences. Community evidence for interviews is anecdotal: one practitioner reports 20–30 questions on average and 40–60 for complex features, and warns that anti-goals are needed or the interview wanders ([VelvetShark](https://velvetshark.com/stop-prompting-claude-code-let-it-interview-you)). I found no controlled study of interview versus no-interview outcomes, and claims of 50–80% rework reduction are **[Unverified]**. The "ask until you are 95% confident" wording is only a stopping condition you write, with no evidence of special effect. Avoid the built-in **Proactive** output style if you want questions, because it assumes instead of asking ([output styles](https://code.claude.com/docs/en/output-styles)). Also note that, per community write-ups, AskUserQuestion takes 1–4 questions per round and does not work inside subagents; I could not retrieve its official documentation, so treat that as **[Unverified]**.

### Ready-to-paste CLAUDE.md snippet

This is **[Inference]**: my wording, built from the official interview pattern and the Sonnet 5.5 guidance. It is untested, so tune it after a week. Put it in your global `~/.claude/CLAUDE.md` (Codex: `~/.codex/AGENTS.md`), or let `./install.sh --snippet` from agent-kickoff add it.

```markdown
## Task intake (ask before you build)
- Non-trivial task (feature, refactor, unclear bug, research, anything touching
  several files) AND any of goal, scope, constraints, or "done" check is unclear:
  ask before working. Use AskUserQuestion with multiple-choice questions, at most
  4 per round, highest-impact first. Cover: goal, in/out of scope, existing
  patterns to follow, how we verify "done", risks.
- Never ask what the code or docs already answer; read them first.
- Stop asking once you could write the acceptance criteria. Then restate the plan
  in about 5 lines (files to touch, how it will be verified) and wait for my OK.
- Trivial or fully specified task (typo, rename, one-line fix with a clear
  symptom): don't interview. State your assumptions in one line and proceed.
- If I say "interview me": run the full spec interview, ask about anti-goals,
  and write the result to SPEC.md. Do not implement in the same session.
- When open-ended ("ideas", "options", "a plan"): give that and stop.
- Before reporting done: show the command you ran and its output, and say what
  you could not verify.
```

For a stronger trigger, save the interview as a reusable skill or slash command (for example `/interview`). Always-on prose is the least reliable form, and a deliberate invocation is more dependable ([best practices](https://code.claude.com/docs/en/best-practices)). A line such as "never print or commit secrets" in CLAUDE.md is also prompt-level only; move it into `permissions.deny` (for example `Read(./.env)`) or a hook, since deny rules hold in every permission mode ([best practices](https://code.claude.com/docs/en/best-practices)).

## Match model and effort to how ambiguous the task is

As of Dec 2026, the Claude Code docs list Opus 5.5, Sonnet 5.5 and Haiku 5.5, plus Fable 5.2 as the most capable model for the hardest, longest autonomous work, and say Opus 5.5 at **medium effort** is the default on most plans ([model config](https://code.claude.com/docs/en/model-config)). Effort has five levels (`low`, `medium`, `high`, `xhigh`, `max`) set with `/effort`, and thinking cannot be turned off on these models, so lower the effort instead ([model config](https://code.claude.com/docs/en/model-config)). Anthropic's guidance is to raise effort to `high` or `xhigh` for bugs in code you did not write, flaky tests and schema changes; use `low` for quick back-and-forth, brainstorming and renames; and reserve `max` for hard unattended problems, since it tends to overthink ordinary tasks ([best practices](https://code.claude.com/docs/en/best-practices)). Docs treat Opus as the default and Sonnet as the cost saver ([costs](https://code.claude.com/docs/en/costs)).

| Situation | Model | Effort | Label |
|---|---|---|---|
| Rename, formatting, boilerplate, simple subagent job | Haiku | low | Official for Haiku as subagent model; rest inference |
| Planned feature, tests, UI change, small bug with clear repro | Sonnet | medium | Official (lighter, well-scoped tasks) |
| Unfamiliar-code bug, flaky test, schema change | Opus | high or xhigh | Official effort guidance |
| Ambiguous design, large refactor, security-sensitive code | Opus (or `opusplan`: Opus plans, Sonnet executes) | high | Inference built on official aliases |
| Security hunting, hard unattended run | Opus or Fable | max | Official (max for unattended) |

If you keep a model table in your global CLAUDE.md, add the effort dial and Fable, plus a line such as "raising effort is cheaper than switching model for one tricky step", which matches the docs. Cost is mostly driven by context size, because every request resends the conversation. The reducers are `/clear` between tasks, `/compact <focus>`, Plan mode before building, specific prompts, and `/usage` to see spend by skill, subagent and MCP server ([costs](https://code.claude.com/docs/en/costs)). Agent teams use about 7x the tokens and are experimental. I did not verify plan prices or limits, so check [claude.com/pricing](https://claude.com/pricing), and I did not verify the claude.ai app's default model or its thinking toggles.

## What the Claude Certified Architect exam teaches a daily user

The exam is **Claude Certified Architect – Foundations** (code CCAR-F, often written CCA-F). The facts below come from Exam Guide v1.1 (effective Nov 2026), which I read from a Skilljar-hosted PDF copy because the Partner Academy page returned 403, so it is an official document via a third-party-hosted copy ([guide PDF](https://cc.sj-cdn.net/instructor/6nizmqk8tpzpfjvt6qmmav7rh/public/1794946250/Claude_Certified_Architect_-_Foundations_Exam_Guide.pdf)). It is proctored via Pearson VUE with 60 items in 120 minutes, a pass mark of 720 on a 100–1000 scale, a $125 fee and 12-month validity. Scenarios are drawn 4 of 6 from a bank, and the guide lists 30 task statements. **Eligibility is the main unverified point:** a third-party source says only employees of Claude Partner Network organizations can currently register ([Educative](https://www.educative.io/blog/claude-certified-architect-certification-guide)), and I could not read the official FAQ to confirm it. Launch coverage quoted $99 per attempt, which conflicts with the guide's $125; I treat $125 as current **[Inference]** ([Analytics India Mag](https://analyticsindiamag.com/ai-news/anthropic-launches-claude-architect-certification-for-99-per-attempt)). Verify eligibility with certifications-support@anthropic.com before spending study time aimed at sitting the exam. Mentions of a "Professional" exam are **[Unverified]**.

| Domain | Weight | Relevance to your daily Claude Code use |
|---|---|---|
| D1 Agentic architecture and orchestration | 27% | Medium: subagents, hooks over prompts, session resume/fork, per-file plus cross-file review |
| D2 Tool design and MCP integration | 18% | Medium: `.mcp.json` vs user config, tool descriptions, built-in tool selection |
| D3 Claude Code configuration and workflows | 20% | **High:** CLAUDE.md hierarchy, rules, skills, plan mode, interview pattern, CI |
| D4 Prompt engineering and structured output | 20% | Medium: explicit criteria, few-shot, independent multi-pass review |
| D5 Context management and reliability | 15% | **High:** large-codebase exploration, scratchpads, provenance, escalation |

The guide's recurring principles are the most reusable material. For must-always-hold rules, use programmatic enforcement (hooks, prerequisite gates), because prompts have a non-zero failure rate; the sample question about an agent skipping a customer lookup in 12% of cases has "programmatic prerequisite gate" as the answer, not a stronger prompt. For a mis-chosen tool, the cheapest first fix is a better description. Subagents do not inherit history, so pass findings explicitly in their prompt. An independent reviewer instance beats self-review, since the generating instance rarely questions its own reasoning. In a multi-file review, use per-file passes plus a cross-file integration pass, because a bigger context window does not fix attention dilution. Schema-valid output does not mean correct output. The Message Batches API (50% cheaper, up to 24 hours) is for overnight work, never for blocking pre-merge checks. A team slash command belongs in `.claude/commands/` in the repo, convention rules that span many directories belong in `.claude/rules/` with glob `paths`, and unattended CI runs use `-p` ([exam guide, section 9 and domain 3](https://cc.sj-cdn.net/instructor/6nizmqk8tpzpfjvt6qmmav7rh/public/1794946250/Claude_Certified_Architect_-_Foundations_Exam_Guide.pdf)). The guide's distilled traps **[Inference]**: prefer deterministic code over prompts for hard rules; pick the smallest fix at the root cause; never trust model self-confidence or sentiment as a routing signal; do not blame downstream agents when the coordinator decomposed too narrowly. The actual questions are under NDA, so only the 12 published samples can be checked.

The free route is Anthropic Academy (academy.claude.com). For a developer who uses Claude Code daily, I suggest this order **[Inference]**: [Claude Code 101](https://academy.claude.com/courses/claude-code-101) (about 1.5 h), [Claude Code in action](https://academy.claude.com/courses/claude-code-in-action) (about 1 h), [Introduction to agent skills](https://academy.claude.com/courses/introduction-to-agent-skills) (about 1 h), [Introduction to subagents](https://academy.claude.com/courses/introduction-to-subagents) (about 45 min) and [Introduction to MCP](https://academy.claude.com/courses/introduction-to-model-context-protocol) (about 1 h) ([course catalog](https://academy.claude.com/courses)). Later, take [Building with the Claude API](https://academy.claude.com/courses/building-with-the-claude-api) (about 9 h) and [Tool use](https://academy.claude.com/courses/tool-use-with-the-messages-api), then read the guide's Domains 3 and 1. The exam says it is out of scope for fine-tuning, pricing and hosting MCP servers. Third-party study kits and mock exams exist, but I could not verify their quality or accuracy.

## An action checklist for the next two weeks

The checklist keeps what is cheap, high-leverage and verifiable, and every item is **[Inference]** unless it cites an official page.

| # | Action | Label |
|---|---|---|
| 1 | Paste the Task intake snippet into `~/.claude/CLAUDE.md`; review after a week and adjust the threshold | Inference |
| 2 | In each repo, run `/init`, then prune to commands, gotchas and decisions under 200 lines; run `/doctor` ([memory docs](https://code.claude.com/docs/en/memory)) | Official |
| 3 | Put hard "never" rules (reading `.env`, force-push, production commands) into `permissions.deny` or hooks instead of prose ([best practices](https://code.claude.com/docs/en/best-practices)) | Official |
| 4 | Start every non-trivial task with the brief skeleton, including a DONE WHEN command | Inference |
| 5 | For features: interview, write SPEC.md, `/clear` or a new session, build, then review against SPEC.md with "skip style" | Official |
| 6 | For bugs: failing test first, root cause before changes; raise effort for code you did not write | Official |
| 7 | One task per session; `/clear` between tasks; after two failed corrections, reset and rewrite the prompt | Official |
| 8 | Use Explanatory style while learning a repo and ask for file paths you can spot-check; end each change with "what could break?" | Inference, style is official |
| 9 | Use a second session or `/code-review` as the reviewer, not the same session that wrote the code | Official |
| 10 | Move repeated prompts into skills and repeated mistakes into CLAUDE.md, per Anthropic's trigger table ([extend Claude Code](https://code.claude.com/docs/en/features-overview)) | Official |
| 11 | Work on a feature branch, or use `claude -w` for parallel tasks, and review diffs before any commit | Official for `-w`, rest inference |
| 12 | Ask the certifications team about eligibility, then take the free Academy path | Official contact, rest inference |

## Automating the practices with agent-kickoff

The practices above only help if you apply them every time. [agent-kickoff](https://github.com/rodtskjeg/agent-kickoff), the repository this guide ships with, builds them into Claude Code and OpenAI Codex. It uses the most reliable mechanism for each job: a hook for what must always happen, skills for procedures you start on purpose, and permission rules for hard limits ([hooks](https://code.claude.com/docs/en/hooks); [skills](https://code.claude.com/docs/en/skills); [settings](https://code.claude.com/docs/en/settings)).

| Part | What it does | How reliable |
|---|---|---|
| Session-start hook | On every new or cleared session, adds a short note with a start menu (full for your first 5 sessions, then one line) and routing rules: name the task type, offer intake when the goal is unclear, name a fitting tool, recommend a model and effort. In a git repo you have not onboarded to, it also asks the agent to offer the kickoff skill | Always runs; the tool runs it, not the model |
| `kickoff` skill | Looks at the repo (read-only), asks 2–3 short rounds of questions, shows a workflow table with the repo's real commands, offers a memory file and secret-file rules, then marks the repo as onboarded | Runs when you start it |
| `brief` skill | Interviews you until goal, scope and a runnable "done" check are clear, writes SPEC.md for features, then hands over to the right workflow | Runs when you start it, or when the agent matches the description |
| `intake` skill | For any task, not only code. Checks what it already knows, then goes ahead, states an assumption, asks up to 4 multiple-choice questions per round, or confirms a risky step. Restates the goal and waits for your yes, then follows a playbook (lookup, research, writing, decision, learning, coding, planning) | Runs when you start it, or when the agent matches the description |
| `about-me` skill | A one-time profile interview. Saves about 25 lines to your global CLAUDE.md or AGENTS.md after your OK | Runs when you start it |
| `stack` skill | Shows what each plugin costs in tokens per session and proposes what to disable, add or keep. After your yes it switches plugins for this repo only; you can undo it | Runs when you start it |
| Deny rules (optional) | Claude Code: blocks reading `.env` files and `git push --force` | Enforced in every permission mode |
| Task intake rules (optional) | Adds the "when to ask, when to stop asking" rules to your global CLAUDE.md or AGENTS.md | Followed most of the time |

**How a session goes.** The agent cannot write first, so the onboarding appears in its first reply. If you only say "hi", you get the start menu, which lists only what is relevant: about-me while you have no profile, kickoff in a repo that is new to you, stack inside a git repo. For a real task, the agent starts with one or two lines of routing and offers intake when the goal, scope or "done" check is unclear. Quick questions are just answered.

**Saving tokens.** Every enabled plugin adds text to every session, whether you use it or not. The stack skill measures that cost and disables what a repo does not need through Claude Code's `local` scope, so your global setup stays as it is. Its catalog of 10 suggested tools states what each one installs, and a weekly check flags tools that are archived, unlicensed or inactive. Changes apply from the next session or after `/reload-plugins`.

**Install.** Claude Code: `/plugin marketplace add rodtskjeg/agent-kickoff`, then `/plugin install agent-kickoff@agent-kickoff`. Codex or a manual install: clone the repo and run `./install.sh` (`--dry-run` shows the changes first). In Codex, run `/hooks` once and trust the hook. See the README for details.

**Known limits.** A `Bash(git push --force:*)` rule matches only that word order, so `git push origin main --force` is not blocked; keep a written rule as a second line of defence. The `.env.*` rule also blocks `.env.example`. Skills and the routing note are instructions, so the agent follows them most of the time, not always **[Inference]**.

## Conclusion

Taken together, the sources point to a single operating principle: make the correct behavior structural rather than rhetorical. Interviews, SPEC.md files, fresh sessions, independent reviewers, deny rules and hooks all move correctness out of the model's good intentions and into artifacts you can inspect. That is true of Anthropic's daily-use docs, and it is also the exam guide's most repeated lesson, which suggests the certification's architecture content is practical reading for a non-partner developer even if the exam itself is closed.

Two gaps limit how far I can push these recommendations. First, nearly all of the evidence is first-party Anthropic documentation; I found no reliable independent community consensus (the searches returned mostly SEO blogs, which I did not use), and no controlled evidence that interviews or "ask first" CLAUDE.md lines improve outcomes. Treat the snippet as a hypothesis to test on your own tasks. Second, the learning risk is the one finding with experimental evidence, and it cuts against maximum delegation: your best long-term result likely comes from using Claude as an explainer and reviewer while you still write and defend the core logic yourself.
