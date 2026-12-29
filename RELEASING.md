# Releasing

A release is a version bump, a `CHANGELOG.md` entry, a `vX.Y.Z` tag and a GitHub Release. It runs from your machine with the release-please command line, like the kits. Nothing here depends on GitHub Actions.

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
3. Merge the PR, then create the tag and the GitHub Release:

   ```bash
   npx --yes release-please@17.11.2 github-release --token "$(gh auth token)" --repo-url tansuasici/AgenticBoilerplate
   ```

The version is in `VERSION`, `.release-please-manifest.json` and the newest `CHANGELOG.md` heading. The tests fail if they differ. Keep the marker at the end of the line in `VERSION`.
