# Changelog

What changed in each version of AgenticBoilerplate. Versions follow [Semantic Versioning](https://semver.org/).

`install.sh --update` brings a project the new shared files, but never edits the files the project filled in. When a version needs a change there, its entry says so under **For your project**.

## [0.1.10](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.9...v0.1.10) (2026-12-30)


### Features

* recommend an agent structure for every project ([#31](https://github.com/tansuasici/AgenticBoilerplate/issues/31)) ([e6902d5](https://github.com/tansuasici/AgenticBoilerplate/commit/e6902d59df0afe1136d66ca8a178a9491eca7202))

### For your project

Nothing in your own files has to change. To have the agents you already use reviewed, ask your agent to follow `.agents/skills/agent-structure/SKILL.md`. It changes nothing without your yes.

## [0.1.9](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.8...v0.1.9) (2026-12-30)


### Features

* look for newer versions once a day ([#29](https://github.com/tansuasici/AgenticBoilerplate/issues/29)) ([36f9c15](https://github.com/tansuasici/AgenticBoilerplate/commit/36f9c15cae97c67420bc726cae41930c3b78db66))

### For your project

If you use Claude Code, add this hook to `.claude/settings.json`, so that it looks for newer versions when a session starts. If the file already has `hooks` or `SessionStart`, add to them instead of replacing them. Without the hook, Claude Code may skip the check for quick questions. Other agents need nothing.

```json
"hooks": {
  "SessionStart": [
    {
      "matcher": "startup",
      "hooks": [
        {
          "type": "command",
          "command": "bash \"$CLAUDE_PROJECT_DIR/.agents/updates.sh\"",
          "timeout": 15
        }
      ]
    }
  ]
}
```

## [0.1.8](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.7...v0.1.8) (2026-12-29)


### Features

* support projects without Claude Code and check merged permissions ([#27](https://github.com/tansuasici/AgenticBoilerplate/issues/27)) ([342b3ce](https://github.com/tansuasici/AgenticBoilerplate/commit/342b3ceb71c117a0e052461adc6f4bf0dd902302))

### For your project

Nothing here is required. To leave Claude Code out of a project that is already set up, create an empty `.agents/no-claude` and delete `CLAUDE.md`, `.claude/settings.json` and the links in `.claude/skills/`, unless you still need something in them.

## [0.1.7](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.6...v0.1.7) (2026-12-29)


### Features

* set up projects from a plugin ([#25](https://github.com/tansuasici/AgenticBoilerplate/issues/25)) ([83c010b](https://github.com/tansuasici/AgenticBoilerplate/commit/83c010ba83318b538798b595008daa37b6ed581f))


### Bug Fixes

* say when an update replaces a committed merge ([#24](https://github.com/tansuasici/AgenticBoilerplate/issues/24)) ([3c12db3](https://github.com/tansuasici/AgenticBoilerplate/commit/3c12db319a43e4cf71c3028c3bfb96960963d1ee))

### For your project

Nothing here is required. The plugin is another way to install and doesn't change projects that are already set up.

## [0.1.6](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.5...v0.1.6) (2026-12-29)


### Features

* let refresh-rules report without changing anything ([#21](https://github.com/tansuasici/AgenticBoilerplate/issues/21)) ([bc1c987](https://github.com/tansuasici/AgenticBoilerplate/commit/bc1c9874a4fb9e4896462feb4e7cd15180c75d71))
* match the verify skill's effort to the change ([#22](https://github.com/tansuasici/AgenticBoilerplate/issues/22)) ([3354bfa](https://github.com/tansuasici/AgenticBoilerplate/commit/3354bfa756061f737c583ad6c46ab955dca097c0))


### Bug Fixes

* keep an unfinished merge when updating ([#20](https://github.com/tansuasici/AgenticBoilerplate/issues/20)) ([a6e1075](https://github.com/tansuasici/AgenticBoilerplate/commit/a6e1075d743e26127ed8aa3c5d3051e6e8f3c01f))

### For your project

`verify` now matches the effort to the change. The skill became your project's own file at setup, so an update doesn't change it. To get this, add the paragraph below to `.agents/skills/verify/SKILL.md`, above step 1. Nothing else is required.

> Match the effort to the change. For a small, contained change, run the tests that cover it, use it once as a user would, try the one or two inputs most likely to break it, and read the diff. Do every step in full when the change is large, hard to undo, or touches stored data, auth or an interface that others rely on.

## [0.1.5](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.4...v0.1.5) (2026-12-29)


### Bug Fixes

* keep a project's own files when updating ([#18](https://github.com/tansuasici/AgenticBoilerplate/issues/18)) ([c0bcdd6](https://github.com/tansuasici/AgenticBoilerplate/commit/c0bcdd6022523c8f932490533fc40c7f8aeedb1c))

### For your project

An update no longer replaces a shared file that you changed or wrote yourself. It stays, and the new version waits in `.agents/incoming/`. If an earlier update replaced a file of yours, it is still in your git history.

`check.sh` is now at `.agents/check.sh`. After updating:

* In the last section of `AGENTS.md`, change `scripts/check.sh` to `.agents/check.sh`. Then you can delete the short `scripts/check.sh` that the update leaves so that the old command keeps working.
* If `scripts/check.sh` is your own script, keep it, but do change `AGENTS.md`: the old command runs your script, not the check.

## [0.1.4](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.3...v0.1.4) (2026-12-29)


### Features

* look for newer versions of the boilerplate and the kits ([#16](https://github.com/tansuasici/AgenticBoilerplate/issues/16)) ([e96d0ce](https://github.com/tansuasici/AgenticBoilerplate/commit/e96d0ce9ec9c026cdfa940778d4bb95340c91f87))


### Bug Fixes

* keep a project's existing rules and docs, and catch missing kit skills ([#15](https://github.com/tansuasici/AgenticBoilerplate/issues/15)) ([efaabc0](https://github.com/tansuasici/AgenticBoilerplate/commit/efaabc00f7ac3711d30d17d2cd3936f8c70f0949))

### For your project

Nothing here is required. After updating:

* `scripts/check.sh` may now name kit skills that are missing from `.agents/skills/`. If you removed them on purpose, ignore the warning.
* In a monorepo, check that the root `AGENTS.md` lists each package's own `AGENTS.md` under "Read when it matters".

## [0.1.3](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.2...v0.1.3) (2026-12-29)


### Features

* install without Node.js, and refresh copied skills on update ([#12](https://github.com/tansuasici/AgenticBoilerplate/issues/12)) ([a7f3816](https://github.com/tansuasici/AgenticBoilerplate/commit/a7f3816b6961dd2993734d4315f664da0952dbd9))


### Bug Fixes

* close the setup gaps found in the first real project ([#13](https://github.com/tansuasici/AgenticBoilerplate/issues/13)) ([e1c4fdd](https://github.com/tansuasici/AgenticBoilerplate/commit/e1c4fddd3fe62ef10b39591ae747c3780ec61fea))

### For your project

Nothing here is required. After updating:

* `scripts/check.sh` may now say that a kit isn't installed. Kits are installed on each machine, and `docs/agents/kits.md` has the command.
* If the project has more than one language, check that the command table in `AGENTS.md` lists the test, lint and build commands for each.
* If the project has an interface, check that step 4 of `.agents/skills/verify/SKILL.md` names the sizes that matter to it. Earlier versions always said phone and desktop.

## [0.1.2](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.1...v0.1.2) (2026-12-29)


### Bug Fixes

* install all three kits from npm, and keep the README current ([#10](https://github.com/tansuasici/AgenticBoilerplate/issues/10)) ([ba403d0](https://github.com/tansuasici/AgenticBoilerplate/commit/ba403d0aa6dda75ae579faaa128d1f94dddfa722))
* make setup check each rule against the code, and add an example ([#9](https://github.com/tansuasici/AgenticBoilerplate/issues/9)) ([819d929](https://github.com/tansuasici/AgenticBoilerplate/commit/819d9292d6446840f2389b5566a49ca3d79daa7a))

### For your project

Nothing here is required. After updating:

* If the project uses the code kit with an agent other than Claude Code, it can be installed now. `docs/agents/kits.md` has the command.
* If `.claude/settings.json` mentions `tansuasici/claude-plugins`, change it to `tansuasici/agentic-plugins`. The old name still works through a redirect.
* Setup in earlier versions could write a rule that the code doesn't fully follow. Ask your agent to follow `.agents/skills/refresh-rules/SKILL.md` once to find any.

## [0.1.1](https://github.com/tansuasici/AgenticBoilerplate/compare/v0.1.0...v0.1.1) (2026-12-29)


### Features

* add a skill that checks the rules against the code ([#5](https://github.com/tansuasici/AgenticBoilerplate/issues/5)) ([b627322](https://github.com/tansuasici/AgenticBoilerplate/commit/b62732205184aadcb62a8164f049eb77a6630de6))
* install with one npx command ([#6](https://github.com/tansuasici/AgenticBoilerplate/issues/6)) ([bd654a3](https://github.com/tansuasici/AgenticBoilerplate/commit/bd654a33a75c7512f91cedb0a0d787619b22878a))
* say when to use subagents ([#7](https://github.com/tansuasici/AgenticBoilerplate/issues/7)) ([c38e9f3](https://github.com/tansuasici/AgenticBoilerplate/commit/c38e9f31f0a028b8acfebc7882fee69624c05218))

### For your project

After updating a project that you set up with 0.1.0:

* Add this rule to `AGENTS.md`, under "How to work":

  ```markdown
  - One agent does the task and makes all the changes. Splitting a change between agents costs more and leads to choices that don't fit together. If your tool has subagents, use them only for self-contained work that returns a short answer: a broad search, long logs or test output, independent research questions, or a fresh review of a risky change. Tell each one its goal, its limits and what to report, and check the answer before you rely on it.
  ```

* Add this sentence to the end of `AGENTS.md`: "If a rule here doesn't match the code, say so; the `refresh-rules` skill checks them all."
* Ask your agent to follow `.agents/skills/refresh-rules/SKILL.md` once. Until then, `scripts/check.sh` warns that the rules were never compared with the code.

## [0.1.0](https://github.com/tansuasici/AgenticBoilerplate/releases/tag/v0.1.0) (2026-12-29)

The first version.

### Features

* `AGENTS.md` as the single source of rules, with `CLAUDE.md`, `GEMINI.md` and tool settings that lead to it
* `adapt-boilerplate` skill: researches the current stack for a new project, and follows the pinned versions and conventions of an existing one
* `verify` skill: how to check a change before calling it done
* `docs/` templates for product, development rules, design and security
* Working notes for Claude, Codex and Gemini, and one shared file for every other model
* Rules for installing the Agentic Code, Design and Playbook Kits
* Rules for which MCP servers agents may set up themselves, and when to ask
* `install.sh`, which never overwrites a project's files, and `--update`, which refreshes only the shared ones
* `scripts/check.sh`, which reports unfinished or inconsistent setup
* Each project records the version it uses in `.agents/boilerplate-version`

### Known limits

* The Agentic Code Kit can't be installed outside Claude Code yet
