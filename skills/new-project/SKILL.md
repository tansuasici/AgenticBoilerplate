---
name: new-project
description: Set up a project with AgenticBoilerplate, so that every coding agent works from the same rules. Use when the user starts or scaffolds a new project, or asks to add AgenticBoilerplate, AGENTS.md or shared agent instructions to an existing one. Not for work inside a project that already has it.
---

# New project

This plugin carries AgenticBoilerplate. You install its files into the project, then follow the setup skill that comes with them.

1. **Find the project folder.** Use the folder the user named, or the current one if it is empty or already the project. If it holds several projects or is the user's home folder, ask where the project should go.
2. **Check that it isn't set up yet.** If `.agents/boilerplate-version` exists there, don't install again. Go on with step 5 if `AGENTS.md` still says "NOT ADAPTED YET"; otherwise carry on with what the user asked, following the project's `AGENTS.md`.
3. **Make it a git repository** with `git init` if it isn't part of one.
4. **Install.** `install.sh` is in the plugin's root folder, two folders above the one that holds this file:

   ```bash
   bash "<folder of this file>/../../install.sh" "<project folder>"
   ```

   It needs no network connection and doesn't overwrite existing files. Add `--no-claude` only if the user says that nobody on the project uses Claude Code.

   Some tools don't let commands write to `.git` or `.agents`; Codex is one. If this step or `git init` ends with "Operation not permitted" or a similar error, ask the user to let you run both commands outside the sandbox, then run them again. The installer adds what is missing. If you can't get permission, give the user both commands with the full paths filled in, and stop. Don't go on with a partial setup, and don't copy files by hand.
5. **Set the project up.** Read `.agents/skills/adapt-boilerplate/SKILL.md` in the project folder and follow it, starting from what the user already told you about the project.
