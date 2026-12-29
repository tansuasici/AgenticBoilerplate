# AGENTS.md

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

A small HTTP JSON API for shared to-do lists: lists, tasks and reminders. Its only callers are the mobile app and the web client, which live elsewhere. It runs on one small server behind our own gateway, which signs users in.

`src/server.ts` starts the process and `src/app.ts` registers the routes. `src/lists/`, `src/tasks/` and `src/reminders/` each hold one feature: routes, use cases and repository. `src/db.ts` holds the SQLite schema, and `src/http.ts` and `src/result.ts` the shared request and error handling. `README.md` lists the endpoints.

## Stack

TypeScript, run directly by Node.js with no build step, using the built-in `node:http`, `node:sqlite` and `node:test`. There is no web framework and there are no runtime dependencies. Node 24 is set in `.nvmrc` and `package.json` (`engines`); TypeScript and the Node types are pinned in `package.json` and `package-lock.json`.

## Commands

| Task | Command |
|---|---|
| Install | `npm ci` |
| Run | `npm run dev` (restarts on change) or `npm start`; port 3000, data in `tasks.db`, overridden by `PORT` and `DATABASE_PATH` |
| Test | `npm test` |
| Lint and format | none |
| Typecheck or build | `npm run typecheck` (no build) |

## Gotchas

- The API checks no identity. Signing in happens at the gateway, but the server listens on all interfaces, so keeping the port unreachable by anyone else is up to the host.
- There are no migrations. `CREATE TABLE IF NOT EXISTS` in `src/db.ts` leaves an existing table as it is, so an edited definition works in tests and not on the server.
- `npm test` doesn't type check, and no test goes through HTTP. Run the typecheck too, and exercise route changes against a running server.

## Read when it matters

| Before you | Read |
|---|---|
| Write or review code | `docs/DEVELOPMENT.md` |
| Change what the product does or says | `docs/PRODUCT.md` |
| Touch auth, secrets, user data, input handling or permissions | `docs/SECURITY.md` |
| Start work that one of the kits below covers | `docs/agents/kits.md` |

## Kits

Kits hold the detailed practice for one kind of work. Use the ones marked `yes`. If one isn't available in your tool, `docs/agents/kits.md` says how to install it.

| Work | Kit | Used here |
|---|---|---|
| Writing, debugging, testing and reviewing code | `code-kit` | yes |
| Interfaces, visual direction, brand and motion | `design-kit` | no |
| Issues, branches, PRs, releases and team conventions | `playbook-kit` | no |

Where a kit disagrees with this file or `docs/`, this project's files win.

## MCP servers

None. Don't use MCP servers for this project.

Set up a server listed here in your own tool if it's missing. Ask before adding any other. `docs/agents/mcp.md` has the rules and each tool's file.

## How to work

- Work toward an outcome you can check. If the request doesn't say what done looks like, state it before you start.
- Find out what you can from the repository. Ask only about what it can't tell you, starting with the answer that would change the design most.
- Go ahead without waiting for plan approval. Stop and ask before anything destructive, hard to undo, visible outside this machine, or beyond the request. That includes new dependencies, schema migrations, auth changes, and publishing or deploying.
- If you have to depart from the agreed plan, take the conservative option and say so in your summary.
- One agent does the task and makes all the changes. Splitting a change between agents costs more and leads to choices that don't fit together. If your tool has subagents, use them only for self-contained work that returns a short answer: a broad search, long logs or test output, independent research questions, or a fresh review of a risky change. Tell each one its goal, its limits and what to report, and check the answer before you rely on it.
- Write for the versions under Stack. When you aren't sure how something works in that version, check its official docs rather than memory. Upgrading a version needs approval.
- Write code that reads like the code around it. Leave unrelated problems alone and mention them.
- Track work in GitHub Issues. Don't start a second task list, even if a kit suggests one.
- Branch from `main` and merge by pull request. Commit subjects follow the existing ones: `feat: set a reminder on a task`, `fix: answer 404 when the request path can't be parsed`.

## Done

Work is done when you have checked it with the `verify` skill (`.agents/skills/verify/SKILL.md`) and reported what you ran and what it showed. If a check failed or couldn't run, say that.

## Keep this current

When someone corrects you on something that will come up again, record it: a project fact here, a coding rule in `docs/DEVELOPMENT.md`, product, design or security decisions in their file in `docs/`, a repeatable procedure as a skill in `.agents/skills/`. Keep this file short, and move detail out rather than adding to it. Run `bash scripts/check.sh` after editing any of these files. If a rule here doesn't match the code, say so; the `refresh-rules` skill checks them all.
