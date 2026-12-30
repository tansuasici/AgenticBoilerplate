---
name: agent-structure
description: Recommend how coding agents should be organized in this project - which custom agents to keep, merge, turn into skills or remove, or that none are needed. Works in every tool. Use during setup, and when asked how many agents this project needs, whether it has too many, or whether to add one.
---

# Agent structure

Recommend one structure for this project, with reasons. Every project gets a recommendation, including one that has no agents yet. Change nothing until the user says yes.

"Agent" here means a helper that works on this project. If the product itself contains agents, those are its code: leave them out. If you can't tell which kind something is, ask.

## 1. Find what there is

Read each definition in full, not only its name:

| Tool | In the project | Personal, for every project |
|---|---|---|
| Claude Code | `.claude/agents/` | `~/.claude/agents/` |
| Codex | `.codex/agents/*.toml` | `~/.codex/agents/` |
| Antigravity | `.agents/agents/` | `~/.gemini/config/agents/` |
| Gemini CLI | `.gemini/agents/` | `~/.gemini/agents/` |

For another tool, look in its official docs. Then look for:

- **Roles described in text**, such as "the planner hands over to the coder" in `AGENTS.md`, `CLAUDE.md` or `docs/`.
- **What is there already.** Each tool above has built-in helpers for searching the code. In Claude Code, `code-kit` and `design-kit` bring reviewers of their own. Count them only if the kit is installed here, not just marked `yes`.
- **Separate sessions.** Some people keep one session or window open per role. Files don't show that, so ask an existing project's user whether they do, and what each one is for. If nobody can answer now, say that your recommendation doesn't cover them.

## 2. Decide

Start from one main agent that does the work, plus the tool's built-in helpers. Each further agent costs tokens and loses detail when it hands over, so it needs a reason of its own.

| What it is | Recommend |
|---|---|
| Self-contained work that comes back often, returns a short answer, and gains from a context of its own, limited tools or a view that isn't anchored on the author's: research, long logs, an independent review | Keep it as an agent |
| Steps to follow, such as a release or a cleanup | A skill in `.agents/skills/`, which every tool can use |
| Knowledge or a persona, such as "you are a senior backend developer" with a list of conventions | Compare each rule in it with the code, `AGENTS.md` and `docs/`. Move the ones that are true and missing there, then remove it |
| One stage or layer of a change, such as planner, coder and tester, or frontend and backend | Give it back to the main agent. The stages share context, and splitting them leads to choices that don't fit together |
| The same as a built-in helper, a kit's agent or another definition | Remove it, or merge what it adds into the one that stays |
| For another project, or naming things that don't exist here | If it's in the project, correct or remove it. If it's personal, suggest moving it to the project it belongs to |
| Separate sessions | Good for tasks that don't depend on each other, each with its own branch or worktree. Name them after the task, not a role |

Judge by what a definition says and does, not by its name, and don't aim for a number. Ten agents that each earn their place are fine.

Recommend a new agent only for work that already comes back in this project. A new project rarely has any; say what would make one worth adding later.

## 3. Show it

Give the user, in their language:

1. The recommended structure in a sentence or two.
2. **Who does what:** a short table with the main agent, the built-in helpers and kit agents worth using here, and any custom agent, each with its job.
3. **What would change:** each existing agent or session, your recommendation and the reason, taken from its text. Before you recommend removing one, name every rule in it that is written nowhere else, and say where it would go. Leave this part out if there are no agents.
4. What you couldn't see.

Then ask whether to apply it. They may accept only parts, or keep what they have.

## 4. Apply what they agreed to

- Work from a clean git state. If a definition isn't in git, say that removing it can't be undone, and ask again.
- Move the content first, then remove the definition and everything that refers to it.
- Write a definition only for the tools this project uses. Their formats differ, so check the tool's current official docs first. If `.agents/no-claude` exists, add nothing to `.claude/`.
- Give an agent only the tools it needs. Its description says when to use it, in a sentence or two, because every session loads it.
- Leave personal folders and sessions to the user, unless they ask you to change them.
- If the result differs from the "One agent does the task" rule in `AGENTS.md`, or adds a custom agent, say so there in one line. Otherwise add nothing.
- Run `bash .agents/check.sh`.
