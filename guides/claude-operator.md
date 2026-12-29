# Operating Claude Code

Snapshot: 2026-12-28

For the person at the keyboard. An agent can't set these for itself, so they are kept out of the files agents load. The source is the maintainer's methodology page; where its parts disagree, the newer part wins.

## Everyday loop

| Step | What you do | Effort |
|---|---|---|
| Interview | Give a rough spec and ask Claude to question you on the gaps | any |
| Build | Let it implement | low or medium |
| Look | Check that it caught the point, and iterate | low |
| Verify | Ask it to verify and test | high |

Change the level with `/effort`, even mid-conversation. High effort finds edge cases; it doesn't rescue a wrong approach. Save the top level for hard work you hand over completely, or for hunting security problems.

## Permissions

Use auto mode instead of approving every command. If it blocks something it shouldn't, allow it through `/permissions`. Plan mode is optional now: use it when you want the written plan, not as a routine step.

## Asking

- Say what you want, not how to do it. Compare "audit each test, run it five times, save results to a file" with "fix the root cause of all our flaky tests, use the CI data, be thorough".
- Ask for the bigger version: not one bug fixed, but the queue watched and each bug fixed and verified.
- When it gets something wrong, ask what context it lacked, then put that context in the repository or connect the tool that has it.
- Use `/goal` when done can be measured. Give it a condition and a limit on attempts.

## Reviewing

Read the diff yourself when it touches critical code or has to be right. `/code-review` covers the rest; pick its effort level to match the risk.

## Running without you

- Projects suit large tasks with several strands. The cloud suits long, unattended work.
- Routines suit maintenance that is mechanical, checkable and never finished: dead code, flaky tests, stale docs, CI speed. Start with one.
- Require proof in the routine's prompt, such as a `verify` run and a reproduction on each PR.
- When a routine opens a bad PR, fix the routine rather than the PR. Judge it on a week, not its first day.

## Housekeeping

Run `/doctor` now and then to trim `CLAUDE.md` and skills that have grown too long.
