---
name: verify
description: Check a change in this project by running it for real and trying to break it. Use before calling any change to behavior done, before opening a PR, and when asked whether something works. Not needed for docs-only changes.
---

# Verify

Commands are in the table in `AGENTS.md`.

Match the effort to the change. For a small, contained change, run the tests that cover it, use it once as a user would, try the one or two inputs most likely to break it, and read the diff. Do every step in full when the change is large, hard to undo, or touches stored data, auth or an interface that others rely on.

1. Run the typecheck or build, lint and tests that cover the change. Fix what fails, then run them again from the start.
2. Exercise the change the way a user would: {{FILL: how to start the app, service or library here and drive a real flow, including any test data or login needed}}
3. Try to break it. Use empty, huge and malformed input, do the same thing twice, and interrupt it halfway. Also cover {{FILL: the failure cases that matter most in this project}}
4. If the interface changed, look at it at {{FILL: the sizes that matter here, such as phone and desktop widths, or the smallest and default window; or delete this step if there is no interface}}, use it with the keyboard only, and check the console for new errors.
5. Read the diff once as a reviewer, including new files that git doesn't track yet. Look for leftovers, unrelated edits and weakened tests.

Report what you ran and what it showed. If a step failed or couldn't run, say which and why. Don't call the work done on the strength of the steps you skipped.
