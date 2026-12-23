---
name: about-me
description: One-time profile interview so every future session fits the user - role, expertise, language, how they like answers, working rules and things never to do. Reads any existing profile first and only fills the gaps, then saves a short profile to the global memory file after the user's OK. Use when the user runs about-me, accepts the start-menu offer, or says the assistant should know them better.
---

# About me: a short profile that every session reads

Goal: in about three minutes, a profile of at most ~25 lines that makes every later answer fit the user.
Reply in the user's language.

## 1. Read what already exists
- Claude Code: `~/.claude/CLAUDE.md`. Codex: `~/.codex/AGENTS.md` (or `$CODEX_HOME/AGENTS.md`).
- Look for an "About me" section or a block between `<!-- agent-kickoff:about-me:begin -->` and
  `<!-- agent-kickoff:about-me:end -->`, and for working rules elsewhere in the file.
- Summarise what you already know in 3-5 lines. Only ask about the gaps. If nothing is missing, say so
  and offer to review or update instead of re-interviewing.

## 2. Interview (at most 3 rounds, up to 4 questions each)
Use the structured question tool if available (AskUserQuestion in Claude Code), otherwise numbered
multiple-choice. Recommended or most common option first; always allow a free answer.
- **Round 1, who you are:** role and field; experience level overall and in their main stack or domain;
  what they mostly use the assistant for (coding, research, writing, learning, decisions); the
  languages they write in.
- **Round 2, how you like answers:** length (short / balanced / thorough); format (tables, bullet points,
  prose); explanations (just the result / brief why / teach me); how sure the assistant should be before
  acting alone (ask first / ask only when unclear / act and report).
- **Round 3, rules (only if not already in the file):** things to always do (e.g. tests first, sources
  for claims), things never to do (e.g. commit without asking, use a certain library), tools and
  environment (OS, editor, main tools).

Never ask for or store secrets, passwords, tokens, or other people's personal data. Keep employer or
client names only if the user wants them stored.

## 3. Write it, show it, save it after OK
Draft the profile (at most ~25 lines, concrete, no filler) in this shape:

```markdown
<!-- agent-kickoff:about-me:begin -->
## About me
- Role: ...
- Experience: ...
- I use the assistant mostly for: ...
- Languages: reply in the language I write in (...)
## How I like answers
- ...
## Rules
- Always: ...
- Never: ...
<!-- agent-kickoff:about-me:end -->
```

- If the file already has an "About me" section, propose the change as a diff to that section instead of
  adding a second one.
- Show the draft and wait for an explicit OK. Then write it to the memory file of the tool you are running
  in (append the block, or edit the existing section). Offer to write the same block to the other tool's
  file if the user uses both Claude Code and Codex.
- Also offer a short version for the claude.ai app (Settings → Profile → personal preferences) and print
  it ready to paste; you cannot change that setting yourself.

## 4. Finish
Say where the profile was saved, that it applies from the next session on, and that running about-me
again updates it. The start menu stops offering about-me once a profile exists.
