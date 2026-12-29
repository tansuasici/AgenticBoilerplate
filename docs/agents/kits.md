# Kits

A kit is a package of skills and reference docs for one kind of work. `AGENTS.md` records which ones this project uses.

| Kit | Use it for | Good first skills |
|---|---|---|
| `code-kit` ([docs](https://agenticcodekit.tansuasici.com)) | Building, debugging, testing, refactoring, auditing and reviewing code | `debug`, `shape-spec`, `feature-cycle`, `review-pipeline`, `open-pr` |
| `design-kit` ([docs](https://agenticdesignkit.tansuasici.com)) | Any visible interface: direction, tokens, motion, brand, visual audits | `design-brief`, `direction`, `slop-audit` (`design-slop-audit` outside Claude Code), `interface-check`, `stress-ui` |
| `playbook-kit` ([docs](https://agenticplaybookkit.tansuasici.com)) | How work flows: issues, branches, commits, PRs, releases, conventions, architecture | `playbook-process`, `playbook-conventions`, `playbook-architecture`, `playbook-checklists` |

Some tasks need two. A new screen takes its direction and audit from `design-kit` and its implementation from `code-kit`. `code-kit` also has interface skills (`design-review`, `ui-component-builder`); when `design-kit` is in use, it leads on how things look.

## Check, then install

Kits download code from outside the project, so ask the user once before installing. Install only kits marked `yes` in `AGENTS.md`. When you ask, say that in Claude Code `code-kit` and `design-kit` also add hooks: scripts that run on their own and can block a command, an edit or a commit.

Kits keep session state in `.hook-state/`, and some write to `reports/`. Add those to `.gitignore` unless the project uses the names itself.

This boilerplate sets up the project, so don't run `code-kit`'s `harness-init`, and skip the `CLAUDE.md` step in `playbook-kit`'s new project checklist.

### Claude Code

Check with `claude plugin list`, from the project root: in another folder it shows this project's kits as disabled. To install, also from the project root:

```bash
claude plugin install <kit>@tansuasici --scope project
```

If the marketplace isn't known yet, first run `claude plugin marketplace add tansuasici/agentic-plugins`. If it is, run `claude plugin marketplace update tansuasici` so that you don't install an old version. This works the same when Claude Code runs another provider's model. Afterwards run `/reload-plugins` or start a new session. Each person installs once per clone: the setting in `.claude/settings.json` is shared, the installation isn't. Skills are namespaced, for example `/code-kit:debug`.

Use the plugins, not the kits' full file installers. Those write their own `CLAUDE.md` and refuse to share a folder.

### Every other tool

Codex, Antigravity, OpenCode, Kimi CLI and Qwen Code all read `.agents/skills/`. In a tool that doesn't, open the skill files directly.

A kit is installed if its skills are in `.agents/skills/`. To install, run from the project root:

| Kit | Command |
|---|---|
| `code-kit` | `npx @tansuasici/agentic-code-kit init --skills-only` |
| `design-kit` | `npx @tansuasici/agentic-design-kit init --skills-only` |
| `playbook-kit` | `npx @tansuasici/agentic-playbook-kit init --skills-only` |

These commands need Node.js, or Bun with `bunx` instead of `npx`. That is for the install only: don't add either to the project for it. If the machine has neither, tell the user and carry on without the kit.

The kits' older `claude-*-kit` packages are deprecated, so don't use them. Don't leave out `--skills-only` either: the full installs write their own instruction files.

Add `--upgrade` to update. This adds skills and their reference docs and leaves `AGENTS.md`, `CLAUDE.md` and `GEMINI.md` alone. `design-kit` also creates `DESIGN_MAP.md`, and `playbook-kit` creates `playbook/`. Commit the result so the whole team has it. Start a new session if the skills don't show up.

If an install fails, don't work around it by copying files. Tell the user, and carry on with `AGENTS.md` alone.

## When a kit and this project disagree

The project's files win. In particular:

- Tasks live where `AGENTS.md` says, not in the kit's own `tasks/todo.md`, `linear.md` or project board.
- When to stop for approval is decided by `AGENTS.md`.
- `DESIGN_MAP.md`, from `design-kit`, holds visual direction and tokens. `docs/DESIGN.md` holds how the interface behaves.
