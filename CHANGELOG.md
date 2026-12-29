# Changelog

What changed in each version of AgenticBoilerplate. Versions follow [Semantic Versioning](https://semver.org/).

`install.sh --update` brings a project the new shared files, but never edits the files the project filled in. When a version needs a change there, its entry says so under **For your project**.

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
