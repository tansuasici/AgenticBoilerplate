---
name: verify
description: Check a change in this project by running it for real and trying to break it. Use before calling any change to behavior done, before opening a PR, and when asked whether something works. Not needed for docs-only changes.
---

# Verify

Commands are in the table in `AGENTS.md`.

Match the effort to the change. For a small, contained change, run the tests that cover it, use it once as a user would, try the one or two inputs most likely to break it, and read the diff. Do every step in full when the change is large, hard to undo, or touches stored data, auth or an interface that others rely on.

1. Run the typecheck or build, lint and tests that cover the change. Fix what fails, then run them again from the start.
2. Exercise the change the way a user would: start the server on a spare port with a throwaway database, never the real `tasks.db`: `DATABASE_PATH="$(mktemp -d)/verify.db" PORT=4317 npm start`. Then drive the flow with `curl`, with no login, for example `curl -i -d '{"name":"Groceries"}' localhost:4317/lists`, using the returned `id` in `/lists/:id/tasks`, `/tasks/:id/complete` and `/tasks/:id/reminders` (endpoints are in `README.md`). Stop the server afterwards
3. Try to break it. Use empty, huge and malformed input, do the same thing twice, and interrupt it halfway. Also cover unknown ids, a past or absurd `remindAt`, a body over 10,000 bytes, a request the client abandons (the server must stay up), and data still there after a restart. If the schema changed, start the new code on a database created by `main`
4. Read the diff once as a reviewer. Look for leftovers, unrelated edits and weakened tests.

Report what you ran and what it showed. If a step failed or couldn't run, say which and why. Don't call the work done on the strength of the steps you skipped.
