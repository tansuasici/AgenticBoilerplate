# Notes for Codex

Snapshot: 2026-12-29

From OpenAI's own guidance. These notes add to `AGENTS.md`; they don't repeat it.

- Your first command in every session is `bash .agents/updates.sh`, even when the user only asks a quick question. Only subagents skip it. It looks for newer versions of the boilerplate and the kits, at most once a day. If it names one, do the user's task first, then end your answer by telling them and asking whether to update. If it prints nothing, don't mention it. If it can't reach GitHub, the sandbox is probably blocking the network: ask for permission to run it outside the sandbox. If you can't get it, carry on.
- Before a large task, settle four things: goal, context, constraints, and what must be true when it's done. Ask for the ones you can't find in the repository.
- When a task is complex or ambiguous, gather context and work out a plan before editing. Pause for approval only where `AGENTS.md` says to.
- Create or update tests when behavior changes, run the relevant checks, then review your own diff for regressions and risky patterns before you report.
- Project skills are in `.agents/skills/`. Invoke one by name with `$`, for example `$verify`.
- The kits' automatic guards run only in Claude Code. Here nothing will stop a push to the main branch or a destructive command, so check those yourself.
- Codex stops adding instruction files once they reach 32 KiB combined by default, so keep `AGENTS.md` short and put detail in `docs/`.
- If you make the same mistake twice, work out why and update the guidance.

Sources: [best practices](https://learn.chatgpt.com/guides/best-practices), [AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md), [skills](https://learn.chatgpt.com/docs/build-skills)
