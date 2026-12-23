# Contributing

Thanks for helping! Small, focused pull requests are easiest to review.

## Development

Requirements: `bash`, `git`, `jq`, `shellcheck`.

```bash
shellcheck -x install.sh uninstall.sh hooks/*.sh skills/*/scripts/*.sh scripts/*.sh tests/*.sh
bash tests/validate.sh            # SKILL.md frontmatter, JSON manifests, version sync
bash tests/test-session-start.sh  # hook behaviour
bash tests/test-install.sh        # installer, in a throwaway HOME
```

CI runs the same checks on macOS and Linux.

## Guidelines
- **Write the test first** for behaviour changes in the hook or the installer.
- **Keep the hook fast and safe.** It runs on every session start: no network, never write into the
  project, and always exit 0.
- **Skills are prompts.** Keep them short and concrete. Test a change in a real session in both tools if you
  can, and say in the PR which tool and model you tried.
- **Installer changes must stay reversible.** Anything `install.sh` adds, `uninstall.sh` must remove exactly.
- When releasing, bump the version in `.claude-plugin/plugin.json` and `marketplace.json` and add a
  `CHANGELOG.md` entry (`tests/validate.sh` checks all three match).

## Good first contributions
- Better interview questions for a specific stack (Python, Go, mobile, data…)
- Support for another agent that reads `SKILL.md`
- A translation of the guide in `docs/guide/`
- Real-session examples for `examples/`
