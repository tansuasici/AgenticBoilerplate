# Notes for Codex

Snapshot: 2026-12-29

From OpenAI's own guidance. These notes add to `AGENTS.md`; they don't repeat it.

- Before a large task, settle four things: goal, context, constraints, and what must be true when it's done. Ask for the ones you can't find in the repository.
- When a task is complex or ambiguous, gather context and work out a plan before editing. Pause for approval only where `AGENTS.md` says to.
- Create or update tests when behavior changes, run the relevant checks, then review your own diff for regressions and risky patterns before you report.
- Project skills are in `.agents/skills/`. Invoke one by name with `$`, for example `$verify`.
- Use subagents for bounded side work such as exploration, tests or triage. Keep the main thread on the core problem.
- The kits' automatic guards run only in Claude Code. Here nothing will stop a push to the main branch or a destructive command, so check those yourself.
- Codex stops adding instruction files once they reach 32 KiB combined by default, so keep `AGENTS.md` short and put detail in `docs/`.
- If you make the same mistake twice, work out why and update the guidance.

Sources: [best practices](https://learn.chatgpt.com/guides/best-practices), [AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md), [skills](https://learn.chatgpt.com/docs/build-skills)
