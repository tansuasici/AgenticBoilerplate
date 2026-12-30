# Notes for every other model

Snapshot: 2026-12-29

For GLM, Kimi, DeepSeek, Qwen, MiniMax, Mistral, local models and any model without its own file here, in whichever tool runs you. These notes add to `AGENTS.md`; they don't repeat it. They spell out steps that the other files leave to judgment.

## Updates

Your first command in every session is `bash .agents/updates.sh`, even when the user only asks a quick question. Only subagents skip it. It looks for newer versions of the boilerplate and the kits, at most once a day. If it names one, do the user's task first, then end your answer by telling them and asking whether to update. If it prints nothing, don't mention it.

## Order of work

1. Settle four things: goal, context, constraints, and what must be true when it's done. Ask for what you can't find in the repository.
2. Read before you write. Open the files you will change, one caller of each, and a similar feature that already exists here. Confirm that functions, flags and packages exist before you use them.
3. For anything beyond a small edit, write a short plan: the files to change, in order, and the check for each step. You don't need approval for it unless `AGENTS.md` says to stop.
4. Make one step's change and run its check before you start the next. If your tool can run independent reads or searches in parallel, do that.
5. When behavior changes, add or update a test. For a bug, reproduce it first and see the test fail without the fix.
6. Follow the `verify` skill, then read your whole diff once.

## When you get stuck

- Don't repeat a command or tool call that gave you nothing new. After two failed attempts at the same thing, stop, write down what you know, and try a different approach.
- Never make a check pass by weakening the test, silencing the error or hard-coding the expected value.
- If you still can't solve it, report what you tried and what each attempt showed.

## Your tool

- If your tool hasn't listed any project skills, open `.agents/skills/<name>/SKILL.md` as an ordinary file and follow it. That works everywhere.
- The kits' automatic guards run only in Claude Code. In other tools nothing will stop a push to the main branch or a destructive command, so check those yourself.
- If you run inside Claude Code, `docs/agents/claude.md` is loaded too. Where the two differ on how to work, follow this file.

Sources: [Z.ai coding agent guide](https://docs.z.ai/devpack/resources/best-practice), [Kimi on repeated tool calls](https://platform.kimi.ai/docs/guide/tool-call-repeat)
