# AGENTS.md

> **NOT ADAPTED YET.** This file still holds the AgenticBoilerplate template. Before any other work in this project, follow `.agents/skills/adapt-boilerplate/SKILL.md`. It fills these files in from the real project and removes this notice.

Shared instructions for every coding agent in this repository. This is the one source of truth: change rules here, not in `CLAUDE.md` or `GEMINI.md`.

## Your own notes

Read one file, once per session. Go by the model you are, not only by the tool you run in:

| Model | Read |
|---|---|
| Claude | `docs/agents/claude.md` (Claude Code has already loaded it) |
| GPT, in Codex or ChatGPT | `docs/agents/codex.md` |
| Gemini, in Antigravity or Gemini CLI | `docs/agents/gemini.md` |
| Any other model, or if you aren't sure | `docs/agents/other-models.md` |

## Project

{{FILL: what this project is and who uses it, in two or three sentences}}

{{FILL: the few directories or entry points that matter and what lives in each}}

## Stack

{{FILL: language, framework and key tool versions, and the file that pins each. For versions chosen during setup, add the date and the official page they came from}}

## Commands

| Task | Command |
|---|---|
| Install | {{FILL: command, or "none"}} |
| Run | {{FILL: command, or "none"}} |
| Test | {{FILL: command, or "none"; if the project has more than one language, one for each}} |
| Lint and format | {{FILL: command, or "none"; if the project has more than one language, one for each}} |
| Typecheck or build | {{FILL: command, or "none"; if the project has more than one language, one for each}} |

## Gotchas

{{FILL: what surprises people here and can't be seen from the code, or "None recorded yet."}}

## Read when it matters

| Before you | Read |
|---|---|
| Write or review code | `docs/DEVELOPMENT.md` |
| Change what the product does or says | `docs/PRODUCT.md` |
| Change a user interface | `docs/DESIGN.md` |
| Touch auth, secrets, user data, input handling or permissions | `docs/SECURITY.md` |
| Start work that one of the kits below covers | `docs/agents/kits.md` |

## Kits

Kits hold the detailed practice for one kind of work. Use the ones marked `yes`. If one isn't available in your tool, `docs/agents/kits.md` says how to install it.

| Work | Kit | Used here |
|---|---|---|
| Writing, debugging, testing and reviewing code | `code-kit` | {{FILL: yes or no}} |
| Interfaces, visual direction, brand and motion | `design-kit` | {{FILL: yes or no}} |
| Issues, branches, PRs, releases and team conventions | `playbook-kit` | {{FILL: yes or no}} |

Where a kit disagrees with this file or `docs/`, this project's files win.

## MCP servers

{{FILL: each server this project uses, what to use it for, and any variable it needs; or "None."}}

Set up a server listed here in your own tool if it's missing. Ask before adding any other. `docs/agents/mcp.md` has the rules and each tool's file.

## How to work

- Work toward an outcome you can check. If the request doesn't say what done looks like, state it before you start.
- Find out what you can from the repository. Ask only about what it can't tell you, starting with the answer that would change the design most.
- Go ahead without waiting for plan approval. Stop and ask before anything destructive, hard to undo, visible outside this machine, or beyond the request. That includes new dependencies, schema migrations, auth changes, and publishing or deploying.
- If you have to depart from the agreed plan, take the conservative option and say so in your summary.
- One agent does the task and makes all the changes. Splitting a change between agents costs more and leads to choices that don't fit together. If your tool has subagents, use them only for self-contained work that returns a short answer: a broad search, long logs or test output, independent research questions, or a fresh review of a risky change. Tell each one its goal, its limits and what to report, and check the answer before you rely on it.
- Write for the versions under Stack. When you aren't sure how something works in that version, check its official docs rather than memory. Upgrading a version needs approval.
- Write code that reads like the code around it. Leave unrelated problems alone and mention them.
- Track work in {{FILL: the one place tasks live, such as GitHub Issues, Linear or tasks/todo.md}}. Don't start a second task list, even if a kit suggests one.
- {{FILL: commit, branch and PR rules, or "Follow the existing git history." In a project without commits, write the rules out, such as "Short imperative commit messages. Branch and open a PR for each change."}}

## Done

Work is done when you have checked it with the `verify` skill (`.agents/skills/verify/SKILL.md`) and reported what you ran and what it showed. If a check failed or couldn't run, say that.

## Keep this current

When someone corrects you on something that will come up again, record it: a project fact here, a coding rule in `docs/DEVELOPMENT.md`, product, design or security decisions in their file in `docs/`, a repeatable procedure as a skill in `.agents/skills/`. Keep this file short, and move detail out rather than adding to it. Run `bash scripts/check.sh` after editing any of these files. If a rule here doesn't match the code, say so; the `refresh-rules` skill checks them all.
