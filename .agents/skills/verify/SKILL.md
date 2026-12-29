---
name: verify
description: Check a change in this project by running it for real and trying to break it. Use before calling any change to behavior done, before opening a PR, and when asked whether something works. Not needed for docs-only changes.
---

# Verify

Commands are in the table in `AGENTS.md`.

1. Run the typecheck or build, lint and tests that cover the change. Fix what fails, then run them again from the start.
2. Exercise the change the way a user would: {{FILL: how to start the app, service or library here and drive a real flow, including any test data or login needed}}
3. Try to break it. Use empty, huge and malformed input, do the same thing twice, and interrupt it halfway. Also cover {{FILL: the failure cases that matter most in this project}}
4. If the interface changed, look at it at phone and desktop widths, use it with the keyboard only, and check the console for new errors.
5. Read the diff once as a reviewer. Look for leftovers, unrelated edits and weakened tests.

Report what you ran and what it showed. If a step failed or couldn't run, say which and why. Don't call the work done on the strength of the steps you skipped.
