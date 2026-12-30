---
name: refresh-rules
description: Compare this project's agent instructions (AGENTS.md, docs/ and the verify skill) with the code as it is now, and fix what has gone out of date. Also looks for newer versions of the boilerplate and the kits. Use when asked whether the rules are still right or whether there are updates, when .agents/check.sh says they haven't been checked for a while, or after a large refactor, a framework upgrade or a change of tooling.
---

# Refresh the rules

A wrong rule is worse than a missing one, because agents follow it. This checks that what the files say is still true. It changes instructions only, never code.

If `AGENTS.md` says "NOT ADAPTED YET", stop and follow `adapt-boilerplate` instead.

If the user only asks what is out of date, report it and change nothing. If they name one area, check only that, and in both cases leave the date in `.agents/rules-checked` as it is.

## 1. See what changed

`.agents/rules-checked` holds the date of the last check. Look at the history since then (`git log --since=<date> --stat`): new or moved folders, dependency and tooling changes, and commits that corrected or reverted something. Without a date, treat everything as unchecked.

## 2. Check every claim

Go through `AGENTS.md`, `docs/DEVELOPMENT.md`, `docs/PRODUCT.md`, `docs/DESIGN.md`, `docs/SECURITY.md` and the `verify` skill, including the claims that nothing recent seems to touch.

| Claim | How to check it |
|---|---|
| A command | Run it, unless it could touch real data or services |
| A version | Read the file that pins it |
| A path or example file | Open it, and confirm it still shows what the rule says |
| "Do" and "Don't" rules, structure | Search for code that follows the rule and for code that breaks it, and count both |
| `Planned:` rules and libraries | See whether the code has them now. Missing code is expected here |
| Gotchas and "Not settled" | See whether the problem, disagreement or open decision still exists |
| Custom agent definitions | Check the paths, commands and rules they name. If two overlap or one is no longer used, suggest the `agent-structure` skill |
| Product and security statements | Look for features, inputs, stored data or integrations that they don't mention |

Then look for what is missing: a pattern that most of the newer code follows and no rule describes, or a new part of the project that Structure doesn't list.

## 3. Decide what each difference means

- **Out of date:** a fact changed, such as a path, command or version. Correct it. When something marked `Planned:` is in the code, remove the mark and name an example file. When a "Not settled" disagreement is gone from the code, remove the entry and anything that refers to it.
- **Broken in the code:** the rule still makes sense and some code ignores it. Keep the rule and report the code. Code that breaks a rule is not evidence that the rule is wrong.
- **Replaced:** most of the code, and the newer code in particular, now does something else. Propose the new rule.
- **Missing:** propose a rule, with an example file.
- **No longer needed:** a linter now enforces it, or it describes something that is gone. Propose removing it.

If you can't tell "broken" from "replaced", say so and give the counts. That decision belongs to the user.

## 4. Apply

Correct plain facts yourself. For anything that changes what agents are allowed or told to do, and for any product or security statement, show the user the current text, the evidence and the proposed text, and wait for a yes. If nobody can answer now, leave those as they are and list them.

Write nothing that ordinary work makes wrong again, such as how many commits or files there are. If you find such a detail, remove it instead of updating it.

Don't add rules to seem thorough. "Everything is still right" is a good result.

## 5. Look for newer versions

If the user only asked about updates, do just this step.

Run `bash .agents/updates.sh --now`. It compares the boilerplate and each kit marked `yes` with their latest releases, and changes nothing. If a kit you expect isn't in its answer, no version of it was found here; say so.

Tell the user what is newer and ask before updating anything. Once they say yes, start from a clean git state and update only what they agreed to:

| What | How |
|---|---|
| AgenticBoilerplate | `curl -fsSL https://raw.githubusercontent.com/tansuasici/AgenticBoilerplate/main/get.sh \| bash -s -- --update`, or `npx @tansuasici/agentic-boilerplate@latest update`. Then read the new entries in the [changelog](https://github.com/tansuasici/AgenticBoilerplate/blob/main/CHANGELOG.md), follow what they say under "For your project", and merge anything waiting in `.agents/incoming/` |
| A kit in `.agents/skills/` | Its install command in `docs/agents/kits.md`, with `--upgrade` |
| A kit as a Claude Code plugin | `claude plugin marketplace update tansuasici`, then `claude plugin update <kit>@tansuasici --scope project` from the project root; use `--scope user` if it was installed for every project |

Then run `bash .agents/check.sh`, and tell the user what changed. Leave the commit to them unless they asked for it.

## 6. Finish

1. Write today's date to `.agents/rules-checked` as `YYYY-MM-DD`.
2. Run `bash .agents/check.sh`.
3. Report what you corrected, what needs a decision, which code breaks a rule and where, and what you couldn't check.
