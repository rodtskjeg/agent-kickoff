# Using agent-kickoff in the claude.ai app

The claude.ai app (web, desktop, mobile) has no hooks, so there is no automatic start menu. Two things
give you most of the behaviour there:

## 1. Personal preferences (the always-on part)
Settings → Profile → personal preferences. Paste the text from
[`templates/claude-app-preferences.md`](../templates/claude-app-preferences.md). It tells Claude when to
ask (up to 4 multiple-choice questions, only when the answer changes the result), how to handle lookups,
research, writing and decisions, and to offer intake or about-me when you open a chat with a greeting.

If you ran `about-me` in Claude Code or Codex, it also prints a short profile for this field.

## 2. Skills (the full procedures)
Download `intake.zip`, `about-me.zip`, `brief.zip` and `kickoff.zip` from the
[latest release](https://github.com/rodtskjeg/agent-kickoff/releases/latest), or build them with
`bash scripts/package-skills.sh`. Upload them under Settings → Capabilities → Skills.
Then say "use intake" (or just describe a task) in any chat.

The menu wording and settings paths in the app can change; if a path above has moved, search the app's
settings for "preferences" and "skills".
