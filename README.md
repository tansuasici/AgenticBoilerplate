# AgenticBoilerplate

A small set of files that gives any coding agent the same understanding of a project, and tells it which kit to use for which work. Install it, and the first agent you open fills it in from your project.

It works with any tool that reads `AGENTS.md`, and it holds extra notes for Claude, Codex, Gemini and, in one shared file, every other model (GLM, Kimi, DeepSeek, Qwen and so on).

## Install

In a new or existing project:

```bash
git clone https://github.com/tansuasici/AgenticBoilerplate.git
bash AgenticBoilerplate/install.sh /path/to/your/project
```

Nothing is overwritten. Where your project already has a file, the template waits in `.agents/incoming/` for the agent to merge. Add `--dry-run` to see what would happen.

Then open any agent in the project and say:

```text
Follow .agents/skills/adapt-boilerplate/SKILL.md to set up this project.
```

- **Existing project:** the agent follows the versions and conventions the project already pins, and doesn't upgrade anything.
- **New project:** describe what you want to build. The agent looks up the current supported versions and guidance in the official docs, agrees the stack with you, and creates a minimal working project.

Either way it asks what it can't work out, fills in the files and helps you install the kits. `bash scripts/check.sh` passes when nothing is left to fill in. It checks form, so read `docs/DEVELOPMENT.md`, `docs/PRODUCT.md` and `docs/SECURITY.md` yourself.

## What you get

| File | Purpose |
|---|---|
| `AGENTS.md` | Shared instructions, and the only place rules are written |
| `CLAUDE.md`, `GEMINI.md`, `.gemini/settings.json` | Lead each tool to `AGENTS.md` |
| `.claude/settings.json` | Points Claude Code at the kit marketplace |
| `docs/DEVELOPMENT.md` | This project's own coding rules: what to do, what not to do, and why |
| `docs/PRODUCT.md`, `docs/DESIGN.md`, `docs/SECURITY.md` | Decisions and the reasons behind them |
| `docs/agents/kits.md` | Which kit covers which work, and how to install it |
| `docs/agents/mcp.md` | Which MCP servers agents may set up themselves, and when to ask |
| `docs/agents/claude.md`, `codex.md`, `gemini.md`, `other-models.md` | How each model works best |
| `.agents/skills/` | `adapt-boilerplate` and `verify`, linked into `.claude/skills/` |
| `scripts/check.sh` | Checks that the setup is complete and consistent |

## Kits

| Work | Kit |
|---|---|
| Code | [Claude Code Kit](https://claudecodekit.tansuasici.com) |
| Design | [Claude Design Kit](https://claudedesignkit.tansuasici.com) |
| Process and conventions | [Claude Playbook Kit](https://claudeplaybookkit.tansuasici.com) |

Claude Code installs them as plugins. Every other tool gets them as skills in `.agents/skills/`.

## Update a project

```bash
bash AgenticBoilerplate/install.sh /path/to/your/project --update
```

This replaces `docs/agents/`, the `adapt-boilerplate` skill and `scripts/check.sh`. It never touches the files your project filled in.

## Working on the boilerplate

The template at the root is meant to stay unfilled, so `scripts/check.sh` fails here. Run the tests instead:

```bash
bash tests/install.test.sh
```

### Refresh the model notes

`docs/agents/claude.md` and `guides/claude-operator.md` are dated snapshots of the maintainer's Claude Code methodology page in Notion. The other notes come from the vendors' docs linked in each file. `check.sh` warns once a snapshot is 90 days old. To refresh, give an agent the source and ask:

```text
Compare this source with the snapshot. Change only what the source now contradicts or adds, prefer its newest parts, keep the file about the same length, and update the Snapshot date.
```

Keep model names and effort defaults out of the notes. They change too often.

### Support another model

Any model works through `AGENTS.md` and `docs/agents/other-models.md`. Give one its own file only when its vendor's guidance, or your experience, really differs. Then add it to the table in `AGENTS.md`, to `MANAGED` in `install.sh` and to the file list in `scripts/check.sh`.
