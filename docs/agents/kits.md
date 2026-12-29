# Kits

A kit is a package of skills and reference docs for one kind of work. `AGENTS.md` records which ones this project uses.

| Kit | Use it for | Good first skills |
|---|---|---|
| `code-kit` ([docs](https://claudecodekit.tansuasici.com)) | Building, debugging, testing, refactoring, auditing and reviewing code | `debug`, `shape-spec`, `feature-cycle`, `review-pipeline`, `open-pr` |
| `design-kit` ([docs](https://claudedesignkit.tansuasici.com)) | Any visible interface: direction, tokens, motion, brand, visual audits | `design-brief`, `direction`, `slop-audit`, `interface-check`, `stress-ui` |
| `playbook-kit` ([docs](https://claudeplaybookkit.tansuasici.com)) | How work flows: issues, branches, commits, PRs, releases, conventions, architecture | `playbook-process`, `playbook-conventions`, `playbook-architecture`, `playbook-checklists` |

Some tasks need two. A new screen takes its direction and audit from `design-kit` and its implementation from `code-kit`. `code-kit` also has interface skills (`design-review`, `ui-component-builder`); when `design-kit` is in use, it leads on how things look.

## Check, then install

Kits download code from outside the project, so ask the user once before installing. Install only kits marked `yes` in `AGENTS.md`.

### Claude Code

Check with `claude plugin list`. To install, run from the project root:

```bash
claude plugin install <kit>@tansuasici --scope project
```

If the marketplace isn't known yet, first run `claude plugin marketplace add tansuasici/claude-plugins`. This works the same when Claude Code runs another provider's model. Afterwards run `/reload-plugins` or start a new session. Each person installs once per clone: the setting in `.claude/settings.json` is shared, the installation isn't. Skills are namespaced, for example `/code-kit:debug`.

Use the plugins, not the kits' full file installers. Those write their own `CLAUDE.md` and refuse to share a folder.

### Every other tool

Codex, Antigravity, OpenCode, Kimi CLI and Qwen Code all read `.agents/skills/`. In a tool that doesn't, open the skill files directly.

A kit is installed if its skills are in `.agents/skills/`. To install, run from the project root:

| Kit | Command |
|---|---|
| `code-kit` | `npx @tansuasici/claude-code-kit init --skills-only` |
| `design-kit` | `npx @tansuasici/claude-design-kit init --skills-only` |
| `playbook-kit` | `npx @tansuasici/claude-playbook-kit init --skills-only` |

Add `--upgrade` to update. This adds skills and their reference docs and leaves `AGENTS.md`, `CLAUDE.md` and `GEMINI.md` alone. Commit the result so the whole team has it. Start a new session if the skills don't show up.

Kits keep session state in `.hook-state/`, and some write to `reports/`. Add those to `.gitignore` unless the project uses the names itself.

If an install fails, don't work around it by copying files. Tell the user, and carry on with `AGENTS.md` alone.

## When a kit and this project disagree

The project's files win. In particular:

- Tasks live where `AGENTS.md` says, not in the kit's own `tasks/todo.md`, `linear.md` or project board.
- When to stop for approval is decided by `AGENTS.md`.
- `DESIGN_MAP.md`, from `design-kit`, holds visual direction and tokens. `docs/DESIGN.md` holds how the interface behaves.
