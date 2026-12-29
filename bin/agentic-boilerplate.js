#!/usr/bin/env node
// Runs install.sh, so npx and a git clone install the same way.
'use strict';

const { spawnSync } = require('child_process');
const path = require('path');

const usage = `agentic-boilerplate: shared instructions for every coding agent in a project

  npx @tansuasici/agentic-boilerplate@latest init [DIR] [--no-claude] [--dry-run]
  npx @tansuasici/agentic-boilerplate@latest update [DIR] [--with-claude] [--dry-run]
  npx @tansuasici/agentic-boilerplate@latest --version

  init          Add the files to DIR, or to the current folder. Never overwrites a file.
  update        Replace only the shared files that projects don't edit.
  --no-claude   Leave out the files only Claude Code reads.
  --with-claude Add the files that --no-claude left out.
  --dry-run     Say what would happen and change nothing.
`;

function install(args) {
  const script = path.join(__dirname, '..', 'install.sh');
  const result = spawnSync('bash', [script, ...args], { stdio: 'inherit' });
  if (result.error) {
    console.error(
      result.error.code === 'ENOENT'
        ? 'agentic-boilerplate: bash was not found. On Windows, run this in Git Bash or WSL.'
        : `agentic-boilerplate: ${result.error.message}`
    );
  }
  process.exitCode = result.status ?? 1;
}

const [command, ...rest] = process.argv.slice(2);
if (rest.includes('--help') || rest.includes('-h')) {
  process.stdout.write(usage);
} else if (command === 'init') {
  install(rest);
} else if (command === 'update') {
  install(['--update', ...rest]);
} else if (command === '--version' || command === '-v') {
  install(['--version']);
} else if (command === undefined || command === '--help' || command === '-h') {
  process.stdout.write(usage);
} else {
  console.error(`agentic-boilerplate: unknown command ${command}\n\n${usage}`);
  process.exitCode = 2;
}
