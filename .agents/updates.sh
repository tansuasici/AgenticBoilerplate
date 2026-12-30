#!/usr/bin/env bash
#
# updates.sh: is there a newer version of AgenticBoilerplate or this project's kits?
#
#   bash .agents/updates.sh          Look at most once a day, and say only what's newer
#   bash .agents/updates.sh --now    Look now, and list what's up to date too
#
# It changes nothing in the project. It asks GitHub for each latest release and
# sends nothing about the project. To turn the daily check off for everyone, add
# an empty .agents/no-update-check.
#
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

now=no
[ "${1:-}" = --now ] && now=yes
today="$(date +%Y-%m-%d)"
# Outside the project, so that it never shows up in git.
stamp="${XDG_CACHE_HOME:-$HOME/.cache}/agentic-boilerplate/$(pwd -P | cksum | tr -d ' ')"
if [ "$now" = no ]; then
  [ ! -f .agents/no-update-check ] || exit 0
  [ "$(cat "$stamp" 2>/dev/null)" != "$today" ] || exit 0
fi

# The version of KIT that Claude Code has as a plugin, for this project or for all.
plugin_version() { # plugin_version KIT
  [ ! -f .agents/no-claude ] && command -v python3 >/dev/null 2>&1 || return 0
  python3 -I - "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plugins/installed_plugins.json" "$1@tansuasici" <<'PY' 2>/dev/null
import json, os, sys
here = os.path.realpath(".")
found = json.load(open(sys.argv[1]))["plugins"].get(sys.argv[2], [])
for own in (True, False):
    for i in found:
        path = i.get("projectPath")
        if (path and os.path.realpath(path) == here) if own else i.get("scope") == "user":
            print(i.get("version", ""))
            sys.exit()
PY
}

installed() { # one line for each: REPO VERSION NAME
  echo "AgenticBoilerplate $(head -n 1 .agents/boilerplate-version 2>/dev/null) AgenticBoilerplate"
  local kit
  for kit in code-kit design-kit playbook-kit; do
    grep -qE "^\|.*\`$kit\`[^|]*\|[[:space:]]*[Yy]es[[:space:]]*\|" AGENTS.md 2>/dev/null || continue
    echo "agentic-$kit $(head -n 1 ".agents/kits/$kit/VERSION" 2>/dev/null) $kit, in .agents/skills/"
    echo "agentic-$kit $(plugin_version "$kit") $kit, as a Claude Code plugin"
  done
}

latest() { # latest REPO: the address of the newest release ends in its version
  curl -fsSL --max-time 5 -o /dev/null -w '%{url_effective}' "https://github.com/tansuasici/$1/releases/latest" 2>/dev/null |
    sed -n 's#.*/tag/v\([0-9][0-9.]*\)$#\1#p'
}

newer() { # newer A B: is version A newer than B?
  awk -v a="$1" -v b="$2" 'BEGIN {
    split(a, x, "."); split(b, y, ".")
    for (i = 1; i <= 3; i++) if (x[i] + 0 != y[i] + 0) exit !(x[i] + 0 > y[i] + 0)
    exit 1
  }'
}

list="$(installed | grep -E '^[^ ]+ [0-9]+\.[0-9]+\.[0-9]+ ')"
if [ -z "$list" ]; then
  [ "$now" = no ] || echo "No installed version found, so there is nothing to compare."
  exit 0
fi
tmp="$(mktemp -d)" || exit 1
trap 'rm -rf "${tmp:?}"' EXIT
for repo in $(printf '%s\n' "$list" | cut -d' ' -f1 | sort -u); do
  latest "$repo" > "$tmp/$repo" &
done
wait

failed=no
found=no
while read -r repo version name; do
  new="$(cat "$tmp/$repo")"
  if [ -z "$new" ]; then
    failed=yes
    [ "$now" = no ] || echo "Couldn't look up $name"
  elif newer "$new" "$version"; then
    found=yes
    echo "$name: $new is out, this project has $version"
  elif [ "$now" = yes ]; then
    echo "$name: $version is the newest"
  fi
done <<< "$list"

if [ "$found" = yes ]; then
  echo "Do the user's task first. Then tell them, and update only if they say yes. Step 5 of .agents/skills/refresh-rules/SKILL.md says how."
fi
if [ "$failed" = yes ]; then
  echo "GitHub couldn't be reached for every version. The next session will try again."
elif mkdir -p "$(dirname "$stamp")" 2>/dev/null; then
  echo "$today" 2>/dev/null > "$stamp"
fi
exit 0
