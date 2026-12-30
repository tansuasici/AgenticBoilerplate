<p align="center">
  <img src="assets/logo.svg" alt="AgenticBoilerplate logo" width="140">
</p>

<h1 align="center">AgenticBoilerplate</h1>

<p align="center"><strong>One project. Any agent. The right tools for every task.</strong></p>

A starting point for projects built with AI coding agents. It gives every agent the same understanding of your project: what it is, how code is written there, what must not be done, and which tools to use for which work.

You install it once. The first agent you open studies your project and fills the files in, so the rules describe your codebase and not a generic one.

## Why use it

- **One set of rules for every agent.** Claude Code, Codex, Antigravity, Gemini CLI, OpenCode, Kimi CLI, Qwen Code and other tools that read `AGENTS.md` work from the same file.
- **It fits any stack.** It is text files and one small bash script. Your project gets no runtime, package or dependency from it.
- **It works for new and existing projects.** Your existing files are never overwritten.
- **It stays small.** Agents load a short main file and open the rest only when a task needs it.

## Quick start

**1. Install it into your project**

Go to your project's folder, or an empty one for a new project, and run one of these. They all install the same files.

With nothing but bash, curl and tar:

```bash
curl -fsSL https://raw.githubusercontent.com/tansuasici/AgenticBoilerplate/main/get.sh | bash
```

With Node.js 18 or later:

```bash
npx @tansuasici/agentic-boilerplate@latest init
```

With Bun:

```bash
bunx @tansuasici/agentic-boilerplate@latest init
```

With pnpm:

```bash
pnpm dlx @tansuasici/agentic-boilerplate@latest init
```

From a clone, if you want to read the code first:

```bash
git clone https://github.com/tansuasici/AgenticBoilerplate.git
bash AgenticBoilerplate/install.sh /path/to/your/project
```

To see what would happen without changing anything, add `--dry-run`; after `| bash`, write it as `-s -- --dry-run`. On Windows, use Git Bash or WSL.

If nobody on the project uses Claude Code, add `--no-claude` in the same way. It leaves out `CLAUDE.md`, `.claude/settings.json` and `.claude/skills/`, and updates leave them out too. To add them later, update with `--with-claude`.

**2. Let an agent set it up**

Open any coding agent in your project and say:

```text
Follow .agents/skills/adapt-boilerplate/SKILL.md to set up this project.
```

**3. Review the result**

Read `docs/DEVELOPMENT.md`, `docs/PRODUCT.md` and `docs/SECURITY.md`, and correct anything that's wrong. Then commit the files so your whole team, and every agent, uses them.

## Or install it as a plugin

With the plugin, your agent can set up any project from now on. You install it once per tool, not per project. Then open an empty folder, say what you want to build, and the agent does steps 1 and 2 above.

Claude Code:

```bash
claude plugin marketplace add tansuasici/agentic-plugins
claude plugin install agentic-boilerplate@tansuasici
```

Codex:

```bash
codex plugin marketplace add tansuasici/agentic-plugins
codex plugin add agentic-boilerplate@tansuasici
```

Codex protects the `.git` and `.agents` folders, so it needs your permission during setup. If it can't ask, it gives you the two commands to run yourself.

Antigravity:

```bash
agy plugin install https://github.com/tansuasici/AgenticBoilerplate
```

Start a new session afterwards. To be sure the agent uses it, say "set this project up with AgenticBoilerplate". Updating the plugin doesn't change projects that are already set up; see [Day to day](#day-to-day) for that.

## What the agent does during setup

| | New project | Existing project |
|---|---|---|
| **Stack** | Looks up the current supported versions in the official docs, tries out the riskiest part, and agrees the choice with you | Follows the versions your project pins, and upgrades nothing |
| **Code** | Creates a minimal working project with one test, a README and a `.gitignore`, and asks which license you want | Leaves your code as it is |
| **Coding rules** | Takes them from the agreed structure and current official guidance | Links to the docs you already have, and derives the rest from your code, with an example file for each |
| **Existing agent files** | None | Merges them and shows you where each rule went; your rules win |
| **Agent structure** | Recommends who does what: usually one main agent and your tool's built-in helpers | Reviews the agents you already have and recommends which to keep, merge, turn into skills or remove |

The agent is told to keep the permissions you already have. If a merge still drops a setting from Claude Code's, Gemini CLI's or Codex's project settings, or adds a permission, `.agents/check.sh` names it until you commit.

In both cases it asks about what it can't work out, marks its guesses as `Assumption:`, and helps you set up kits and MCP servers. To see whether anything is left to fill in, run:

```bash
bash .agents/check.sh
```

## Example

[`examples/task-api`](examples/task-api) is a small TypeScript API that an agent set up with this. Before, `docs/DEVELOPMENT.md` is an empty form:

```markdown
## Do

{{FILL: one rule per line with the reason and an example file, such as ...}}
```

After, it describes that codebase:

```markdown
## Do

- Check the input before looking anything up, so bad input answers 400 whether or not the record exists (`src/tasks/create-task.ts`).

## Not settled

- **Current time.** `createList`, `createTask` and `completeTask` take `now: Date`; `createReminder` calls `Date.now()`. Use the parameter in new code.
```

[More about the example](examples/README.md)

## What's inside

| File | Purpose |
|---|---|
| `AGENTS.md` | The main instructions: project, stack, commands and working rules |
| `docs/DEVELOPMENT.md` | How code is written here: what to do, what not to do, and why |
| `docs/PRODUCT.md` | What the product is for, and what it deliberately doesn't do |
| `docs/DESIGN.md` | Interface decisions; removed if the project has no interface |
| `docs/SECURITY.md` | What needs protecting, and from whom |
| `docs/agents/` | Working notes per model, plus the rules for kits and MCP servers |
| `.agents/skills/adapt-boilerplate` | The setup procedure |
| `.agents/skills/verify` | How to check a change before calling it done |
| `.agents/skills/refresh-rules` | Compares the rules with the code later on, and fixes what is out of date |
| `.agents/skills/agent-structure` | Recommends which agents the project needs, and changes them only if you agree |
| `.agents/check.sh` | Reports anything unfinished or inconsistent |
| `.agents/updates.sh` | Looks for newer versions of the boilerplate and your kits |

`CLAUDE.md`, `GEMINI.md`, `.claude/` and `.gemini/` lead those tools to the same instructions. Write your rules in `AGENTS.md` and `docs/`, not there.

## Kits

Kits add detailed skills for one kind of work. During setup you choose which ones the project uses.

| Work | Kit |
|---|---|
| Writing, debugging, testing and reviewing code | [Agentic Code Kit](https://agenticcodekit.tansuasici.com) |
| Interfaces, visual direction and brand | [Agentic Design Kit](https://agenticdesignkit.tansuasici.com) |
| Issues, branches, PRs, releases and conventions | [Agentic Playbook Kit](https://agenticplaybookkit.tansuasici.com) |

Claude Code installs them as plugins. Other tools install them as skills. The agent does this during setup, after asking you.

## Models

Claude, GPT and Gemini each have their own notes. Every other model, such as GLM, Kimi, DeepSeek or Qwen, uses `docs/agents/other-models.md`. An agent picks its file by the model it is, so this also works when a different model runs inside Claude Code.

## Day to day

Work with your agent as usual. When you correct it on something that will come up again, it records the correction in the right file, so the next session and the next agent know it too.

Rules go out of date as the code changes. `.agents/check.sh` reminds you after 90 days, or you can ask at any time, for example after a large refactor:

```text
Follow .agents/skills/refresh-rules/SKILL.md and tell me which rules are out of date.
```

That only reports. Ask it to refresh the rules to have them fixed too, or name one part of the project to check just that.

If you're not sure whether the project has too many agents, or needs another, ask:

```text
Follow .agents/skills/agent-structure/SKILL.md and recommend an agent structure.
```

Your agent also looks for newer versions of the boilerplate and your kits. When a session starts, `.agents/updates.sh` asks GitHub for the latest releases, at most once a day. It sends nothing about your project. If something is newer, the agent tells you and asks before updating. Claude Code runs it through a hook. Other agents run it because their notes say so, and may skip it for a quick question. Codex needs your permission for it, because it blocks network access by default. To turn the daily check off, add an empty `.agents/no-update-check`.

You can also ask at any time:

```text
Are there updates for the boilerplate or the kits?
```

To get newer versions of the shared files yourself, run one of these in your project. It doesn't matter how you installed it.

```bash
curl -fsSL https://raw.githubusercontent.com/tansuasici/AgenticBoilerplate/main/get.sh | bash -s -- --update
```

```bash
npx @tansuasici/agentic-boilerplate@latest update
```

`bunx` and `pnpm dlx` work the same way as `npx`. From a clone, pull it and add `--update` to the `install.sh` command.

This replaces `docs/agents/`, the `adapt-boilerplate`, `refresh-rules` and `agent-structure` skills, `.agents/check.sh` and `.agents/updates.sh`. It doesn't touch the files filled in for your project. If you changed one of the shared files, or already had your own file with that name, yours stays and the new version waits in `.agents/incoming/`.

Your project's version is in `.agents/boilerplate-version`. [CHANGELOG.md](CHANGELOG.md) lists what each version changed, and says so when you need to edit one of your own files.

## Contributing

The template in this repository stays unfilled, so `.agents/check.sh` fails here by design. Run the tests instead:

```bash
bash tests/install.test.sh
```

After changing a file that updates replace, run `bash tests/install.test.sh --sums`. It adds the file's checksum to `shared-files.sums`, which is how an update knows that a project hasn't changed it.

A change that makes this README wrong or incomplete updates it in the same PR.

PR titles follow [Conventional Commits](https://www.conventionalcommits.org), because the changelog is built from them. [RELEASING.md](RELEASING.md) explains how a version is released.

## License

[MIT](LICENSE)
