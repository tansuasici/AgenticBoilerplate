# Releasing

A release is a version bump, a `CHANGELOG.md` entry, a `vX.Y.Z` tag, a GitHub Release and an npm publish. It runs from your machine with the release-please command line, like the kits. Nothing here depends on GitHub Actions.

## Choosing the version

release-please reads the PR titles merged since the last tag, so they must be Conventional Commits. While the version starts with `0`:

| Title | Example | Bump |
|---|---|---|
| `fix:` or `feat:` | A wrong command, a new skill | Patch, `0.1.0` to `0.1.1` |
| `feat!:`, or a `BREAKING CHANGE:` footer | A project must change its own files to keep working | Minor, `0.1.0` to `0.2.0` |
| `docs:`, `chore:`, `test:` | README wording | None |

Text that agents read, such as `docs/agents/` or a skill, is the product. Changing it is a `fix:` or a `feat:`, not `docs:`.

## Steps

1. From an up-to-date `main`, open the release PR:

   ```bash
   npx --yes release-please@17.11.2 release-pr --token "$(gh auth token)" --repo-url tansuasici/AgenticBoilerplate
   ```

2. Check out its branch and run `bash tests/install.test.sh`. Read the changelog entry as a user would. If projects have to change a file they filled in, add **For your project** with the steps.

   Read `README.md` against what this version does: commands, files, skills, and the kits' current packages and limits. The README on `main` is what people see, so if it shows a command that isn't on npm yet, publish the same day.

   Then bring the example up to date with `bash install.sh examples/task-api --update` and commit it. If the templates or the `adapt-boilerplate` skill changed enough to give a different result, set the example up again from its code instead, and check each rule the agent writes against that code.

3. Merge the PR, then create the tag and the GitHub Release:

   ```bash
   npx --yes release-please@17.11.2 github-release --token "$(gh auth token)" --repo-url tansuasici/AgenticBoilerplate
   ```

   `get.sh` installs from this release as soon as it exists.

4. Pull `main`, check that it is at the release commit and clean, then publish. npm asks for approval in the browser:

   ```bash
   npm publish
   ```

5. Check both installs in an empty folder: the `curl` command from the README, and `npx @tansuasici/agentic-boilerplate@latest init --dry-run`

The version is in `VERSION`, `package.json`, `plugin.json`, `.claude-plugin/plugin.json`, `.release-please-manifest.json` and the newest `CHANGELOG.md` heading. The tests fail if they differ. When a project needs a new file from here, `files` in `package.json` must cover it; the tests compare an install from the package with one from the clone. Keep the marker at the end of the line in `VERSION`.
