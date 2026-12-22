# FAQ

**The agent didn't greet me with the task menu.**
Hooks and skills load when a session starts: open a *new* session after installing. Check that the hook is
registered (`/hooks` in either tool). In Codex, make sure you trusted it. Run
`echo '{"source":"startup","cwd":"'"$PWD"'"}' | bash hooks/session-start.sh` to see the exact note.

**Why can't the agent just greet me first?**
Neither tool lets the model speak before your first message. The note sits in its context, so the
onboarding appears in its first reply, even if you only type "hi".

**It keeps offering kickoff in the same repo.**
Kickoff is marked done when it finishes or when you say "don't ask again". "Not now" deliberately doesn't
mark it. To mark it by hand, run `skills/kickoff/scripts/mark-done.sh` inside the repo.

**I installed both the plugin and `install.sh`. Do I get the note twice?**
No. The hook takes a per-session lock and prints only once. You will see the skills twice, though
(`kickoff` and `agent-kickoff:kickoff`), so pick one install method.

**Does it slow down session start?**
The hook runs `jq` and `git rev-parse` once: typically a few milliseconds.

**Is `git push --force` fully blocked?**
No. Claude Code's `Bash(git push --force:*)` rule matches commands that start that way;
`git push origin main --force` doesn't match. Keep a written rule too. Deny rules are a safety net, not a
sandbox.

**Why is `.env.example` blocked?**
`Read(**/.env.*)` matches it. Remove that rule, or add an allow rule for the file, if you need it.

**A watermark or provenance-cleaning tool wants to delete the skill's `description` line.**
Don't let it: the agent uses that line to decide when a skill applies. It's a false positive on plain text.

**Does it work with other agents?**
Any agent that reads `SKILL.md` skills can use the two skills. The hook needs a `SessionStart`-style event
that passes JSON on stdin and adds stdout to the context. PRs for other tools are welcome.

**Is this an official Anthropic or OpenAI project?**
No. It's a community project, based on public documentation.
