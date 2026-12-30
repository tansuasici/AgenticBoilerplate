---
name: adapt-boilerplate
description: Set up AgenticBoilerplate in a new or existing project. Researches the current stack for a new project, follows the pinned versions of an existing one, fills in the agent files and chooses kits. Use when AGENTS.md says "NOT ADAPTED YET", when files are waiting in .agents/incoming, when .agents/check.sh reports placeholders, or when asked to adapt or set up the agent files for this project.
---

# Adapt the boilerplate

Turn the template into an accurate description of this project. `bash .agents/check.sh` lists what is left at any point, and the job isn't finished until it passes. It checks form only, so accuracy is on you.

If the user is working on AgenticBoilerplate itself, stop: its template is meant to stay unfilled.

## 1. Learn the project

Decide which case you are in: does the project already have code or a manifest? In a project made from the GitHub template, the boilerplate's own files don't count, such as its `package.json`; section 2 lists them.

### Existing project

Read what exists: the README, manifests, CI config, directory layout, recent git history, tests, and any instructions for agents or contributors. Run the install, test, lint and build commands you find, so that you record ones that work. If running one could touch real data or services, don't run it; say so instead.

Its own requirements decide. Take versions from the files that pin them (`global.json`, `*.csproj`, `package.json`, lockfiles, `pyproject.toml`, `go.mod`, CI, Dockerfiles) and follow the conventions already in the code, even where newer ones exist. Look things up in the docs for those versions, not the latest ones. Don't upgrade anything. If a version is out of support, or two files disagree, say so in your summary and leave the choice to the user.

### New project

1. Get the specification from the user: what it is, who it's for, where it will run, and the stack if they have one in mind. If they don't, recommend one with a reason and let them choose.
2. Research that stack today. Your memory of versions is out of date, so use the official sources: the release and support policy, the current getting-started guide, and the current guidance on project structure, testing, linting and security. Choose the newest version with long-term support, unless the specification needs something else. If the stack has no such version, take the newest stable release, never a pre-release. If it hasn't reached 1.0, tell the user that updates may break things. Check that the main libraries support it.
3. Check which toolchain is installed here. If the right version is missing, ask before installing it.
4. Before you propose the stack, try the one part the project can't work without and the docs can't settle. Do it in a temporary folder and use it the way a user would; compiling proves little. Skip this when the stack is well proven for the job.
5. Tell the user the versions and structure you intend to use, with the official links, and get a yes. This choice is expensive to undo. Say what you tried and what it showed, and name any risk you couldn't test here.
6. Create the smallest working project with the stack's official generator. If the generator refuses a folder that isn't empty, or brings files that exist here, run it in a temporary folder and copy the result in without overwriting anything. Merge the files that exist in both. Then read what it generated: remove demo code and anything unused, and turn on the security settings it leaves off. Pin the versions in the stack's usual files, and add one real test, plus lint or format if it's standard there. Make sure it has a `.gitignore` for the stack and a short README that says what it is and how to run it. Leave out features and libraries that nobody asked for.
7. Run every command that will go in `AGENTS.md`.

If you can't reach the web, say that the versions are unconfirmed and mark them `Assumption:`.

## 2. Bring in existing instructions

The installer never overwrites a file. Where the project already had one, the template version waits in `.agents/incoming/` under the same path.

List every rule in the old files before you merge. In your summary, show where each one went, and ask before dropping any that isn't out of date or a duplicate.

For each file there, merge it into the project's own file: keep the template's structure and every project rule that is still true, and remove duplicates. Then delete the incoming copy, and the folder once it's empty. If an existing rule contradicts the template, the project's rule wins; mention it in your summary. Shared rules found in `CLAUDE.md` or `GEMINI.md` move to `AGENTS.md`, leaving those files as thin as the template has them. Merge settings files key by key: keep every permission, hook and other setting the project had, and don't add or loosen a permission. If the project already had a `verify` skill in `.claude/skills/`, move it to `.agents/skills/verify/` and link to it from `.claude/skills/`.

Run `bash .agents/check.sh` before you commit a merged settings file. It compares the file with the last commit and names each setting that was lost or added. Restore what was lost, and ask the user about anything else it names. It can't compare a file that wasn't in the last commit, so check that one yourself.

If `.agents/no-claude` exists, the project does without Claude Code. Don't create `CLAUDE.md`, `.claude/settings.json` or links in `.claude/skills/`. Leave the ones the project already had as they are, and copy shared rules from its `CLAUDE.md` to `AGENTS.md` instead of moving them.

If the project came from the GitHub template, it also contains files that belong to the boilerplate itself. Write the number from `VERSION` to `.agents/boilerplate-version`. Then delete `VERSION`, `CHANGELOG.md`, `RELEASING.md`, `release-please-config.json`, `.release-please-manifest.json`, `package.json`, `plugin.json`, `.claude-plugin/`, `skills/new-project/`, `bin/`, `get.sh`, `install.sh`, `shared-files.sums`, `examples/`, the logo files in `assets/`, `guides/` and `tests/install.test.sh`. Replace `README.md` with one for this project, and ask which license it should have instead of `LICENSE`.

## 3. Ask what the repository can't tell you

Ask only about gaps, one short round at a time, starting with what changes the most. Usually these are:

- Who the product is for, and what it deliberately won't do
- What would do real damage if it leaked or broke, and which risks are accepted
- Where tasks are tracked
- For a new project, which license it should have, if any
- Which kits to use. Recommend `code-kit` for any project with code, `design-kit` if it has an interface, and `playbook-kit` if the team wants a shared process for issues, PRs and releases

If nobody can answer now, write your best reading and mark it `Assumption:`, then list those in your summary. Never present a guess as a decision.

## 4. Fill in the files

Replace every `{{FILL: ...}}` in `AGENTS.md`, `docs/` and `.agents/skills/verify/SKILL.md`.

- Write what is specific to this project. Leave out anything an agent would do anyway or can see in the code, and details that ordinary work soon makes wrong, such as how many commits or files there are.
- If the project already documents something, such as in `CONTRIBUTING.md` or `docs/`, link to that file instead of copying it, and write down only what it leaves out.
- Keep `AGENTS.md` under 150 lines and 8 KB. It is loaded in every session.
- If there is no user interface, delete `docs/DESIGN.md` and its row in `AGENTS.md`.
- Write `docs/DEVELOPMENT.md` as described below.
- Don't put project rules in `docs/agents/`. Updates replace those files.
- In a monorepo, put rules for one package in an `AGENTS.md` inside that package, and list each of those files under "Read when it matters" in the root `AGENTS.md`, because not every agent loads them on its own.

### Development rules

`docs/DEVELOPMENT.md` tells agents what to do and what not to do in this codebase.

**Existing project:** derive the rules from the code.

1. Read several examples of each kind of file, not one, along with lint and compiler config, tests, and review comments or commits that corrected something.
2. Write down a pattern as a rule only when most of the code follows it, and name a file that shows it. A pattern seen once is not a rule.
3. Where the code does something in two ways, put it under "Not settled" and ask which one is right. Don't choose silently.
4. A widespread pattern that is harmful, such as a swallowed error, is a finding for your summary, not a rule to copy.

**New project:** take the rules from the structure you agreed and the stack's current official guidance. Include only what the project needs now. Mark a rule or library that is agreed but not in the code yet with `Planned:`. Put decisions that are still open under "Not settled". Don't add layers, patterns or libraries because a convention list has them.

**Both:** add the "don't" rules that protect this project, such as generated files that must not be edited, dependencies that must not cross a boundary, or operations that must stay out of a request.

Then try to prove each rule wrong: search for code that breaks it, and fix the wording to match what you find. "Every", "always" and "never" need a search that shows it. If you recommend something the code doesn't do everywhere yet, such as a test for each error, say so and name the gaps.

Show the user the finished rules and ask for corrections. The kits help here if they are in use. `playbook-kit` has starting conventions for some stacks; take what fits, and check its library choices against their current status. `code-kit` can turn rules that a search can detect into automatic checks with its `constitution` skill, and `quality-audit` then measures them. Offer that once the rules are agreed.

## 5. Install the kits

Set each kit to `yes` or `no` in `AGENTS.md`, then follow `docs/agents/kits.md`. For Claude Code, every `yes` kit also needs `"<kit>@tansuasici": true` under `enabledPlugins` in `.claude/settings.json`. The install command adds it; add it by hand if you are another agent or the install has to wait. If `.agents/no-claude` exists, leave `.claude/settings.json` alone.

## 6. Set up MCP servers

Look for servers the project already declares: `.mcp.json`, `.codex/config.toml`, `.agents/mcp_config.json`, `.gemini/settings.json`, `.qwen/settings.json`, `opencode.json`, or its docs. Follow `docs/agents/mcp.md`:

- **Declared:** list each one in `AGENTS.md`, keep the shared definition in `.mcp.json`, and set it up for the tool you run in and any other tool the team uses.
- **Not declared, but clearly useful** for this project's stack or services: suggest it and wait for a yes. Suggest none if nothing stands out.
- **A secret written into one of these files:** don't copy or repeat it. Tell the user, and recommend replacing it with a variable and revoking the old value.

## 7. Recommend an agent structure

Follow `.agents/skills/agent-structure/SKILL.md`, for a new project too. It recommends which agents this project needs, if any beyond the main one, and what to do with those it already has. Show the recommendation even when nobody can answer now, and change no agent without a yes.

## 8. Finish

1. Delete the "NOT ADAPTED YET" notice from `AGENTS.md`.
2. Write today's date to `.agents/rules-checked` as `YYYY-MM-DD`. The `refresh-rules` skill starts from it later.
3. Run `bash .agents/check.sh` and fix what it reports.
4. Follow the `verify` skill once, without a change, to prove its steps work.
5. Tell the user what you filled in, each `Assumption:`, any rule conflicts, which kits and MCP servers are set up, the agent structure you recommend, and what you couldn't check. Ask them to read `docs/DEVELOPMENT.md`, `docs/SECURITY.md` and `docs/PRODUCT.md` in particular.
