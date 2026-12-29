# Example

[`task-api`](task-api) is a small to-do list API written for this example, after AgenticBoilerplate was installed and an agent set it up. The agent was Claude Code with Claude Sonnet. Its files are here as it wrote them, except for the plugin marketplace's name, which changed later.

The agent got the usual setup request, plus the facts it couldn't find in the code: where the API runs, who calls it, where tasks are tracked, how changes are merged, and which kits to use.

## What to look at

| File | What it shows |
|---|---|
| [`AGENTS.md`](task-api/AGENTS.md) | The project, its commands, and what surprises people there |
| [`docs/DEVELOPMENT.md`](task-api/docs/DEVELOPMENT.md) | Coding rules taken from the code, each with its reason, and the places where the code disagrees with itself |
| [`docs/PRODUCT.md`](task-api/docs/PRODUCT.md) and [`docs/SECURITY.md`](task-api/docs/SECURITY.md) | What the agent was told, what it worked out, and what it marked as `Assumption:` for a person to confirm |
| [`verify`](task-api/.agents/skills/verify/SKILL.md) | How to run this API for real and try to break it |

The code has gaps on purpose or by accident, such as reminders without tests. They stay, because the files describe them.
