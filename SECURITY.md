# Security

agent-kickoff runs a shell script on every session start and edits agent config files when you run
`install.sh`. Please report anything that could make it read secrets, write outside its own state folder,
weaken a user's permission settings, or run unexpected commands.

**Report privately** with GitHub's "Report a vulnerability" button (Security tab → Advisories); please
don't open a public issue. You can expect a first reply within a week.

What the code does, for review:
- `hooks/session-start.sh`: reads the hook JSON from stdin, runs `git rev-parse`, prints text, and creates a
  lock folder under `~/.local/state/agent-kickoff/sessions`. No network access.
- `install.sh` / `uninstall.sh`: copy files into the agent's skills folders and merge JSON with `jq`,
  backing up every file they change.
