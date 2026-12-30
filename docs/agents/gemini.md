# Notes for Antigravity and Gemini CLI

Snapshot: 2026-12-29

From Google's own guidance. These notes add to `AGENTS.md`; they don't repeat it.

- Your first command in every session is `bash .agents/updates.sh`, even when the user only asks a quick question. Only subagents skip it. It looks for newer versions of the boilerplate and the kits, at most once a day. If it names one, do the user's task first, then end your answer by telling them and asking whether to update. If it prints nothing, don't mention it.
- Before you edit, be clear about four things: goal, scope and files, constraints, and how the result will be verified. Ask for what you can't find in the repository.
- For a complex change, explore first, then plan, then edit. Pause for approval only where `AGENTS.md` says to.
- Ground library calls and flags in the project's manifests or the official docs. Don't guess an API.
- After editing, run typechecks and linters, then tests. For interface work, also check the page in a browser: blank screens, missing assets and layout breaks don't show up in unit tests.
- Never weaken or delete an assertion to make a suite pass. If a test is wrong, say so and explain the change.
- Project skills are in `.agents/skills/`. Invoke one with `/`, for example `/verify`.
- The kits' automatic guards run only in Claude Code. Here nothing will stop a push to the main branch or a destructive command, so check those yourself.
- Antigravity doesn't load rules from folders below the workspace folder. If you work in a subfolder that has its own `AGENTS.md`, read it yourself.

Sources: [prompting](https://antigravity.google/docs/learn/prompting), [verification](https://antigravity.google/docs/learn/verification-and-guardrails), [rules](https://antigravity.google/docs/rules), [skills](https://antigravity.google/docs/skills)
