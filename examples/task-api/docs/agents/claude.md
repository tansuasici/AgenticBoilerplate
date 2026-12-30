# Notes for Claude

Snapshot: 2026-12-28

These notes add to `AGENTS.md`; they don't repeat it. Claude Code loads this file whichever model it runs. If you aren't a Claude model, read `docs/agents/other-models.md` as well, and follow that one where they differ.

## Updates

When a session starts in Claude Code, a hook in `.claude/settings.json` runs `bash .agents/updates.sh`. If that hook isn't there, or you run in another tool, make it your first command, unless you are a subagent. It looks for newer versions of the boilerplate and the kits, at most once a day. If it names one, do the user's task first, then end your answer by telling them and asking whether to update. If it prints nothing, don't mention it.

## Judgment

- Use judgment over checklists. When a written rule clearly doesn't fit the case in front of you, follow its purpose and say what you did.
- Load context when you need it. Read the doc, skill or code the task calls for, not everything that might help.
- Plan as much as the task needs, but don't stop to have the plan approved. The limits in `AGENTS.md` say when to stop.

## Before building

- For work in an unfamiliar area, do a blindspot pass first: look for what the user probably doesn't know to ask about, such as hidden constraints, existing patterns and past attempts.
- When a request leaves real choices open, interview the user one question at a time. Put first the answers that would change the architecture. Look up anything the code can answer.
- When the user can only judge a result by seeing it, show a rough prototype or a few distinct options before building the full version.
- Prefer source code, tests and working mockups as references over descriptions of them.

## While building

- On long tasks, keep `implementation-notes.md` with a `Deviations` section: what forced a change from the plan, what you chose and why. Move anything lasting into `docs/` and delete the file before you finish.
- When static reading can't settle a question, instrument the code, run it and read the result.

## Verifying

- Put the extra effort here rather than into building. Run the real thing end to end; a successful edit or a passing typecheck is not proof.
- Reproduce a bug before you fix it, and check that the new test fails without the fix.
- For logic changes, list the cases and expected results in a small table. It shows gaps and makes review quick.
- For a risky change, have a fresh subagent review it without your reasoning.

## After a correction

Don't just fix it in the conversation. Write the correction where the next session will find it, as `AGENTS.md` describes.
