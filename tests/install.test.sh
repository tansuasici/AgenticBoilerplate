#!/usr/bin/env bash
# Tests for install.sh and scripts/check.sh. Run: bash tests/install.test.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
N=0
BAD=0
t() { # t DESCRIPTION COMMAND...
  local what="$1"
  shift
  N=$((N + 1))
  if "$@" >/dev/null 2>&1; then echo "ok    $what"; else echo "FAIL  $what"; BAD=$((BAD + 1)); fi
}
not() { ! "$@"; }
project() { mkdir -p "$TMP/$1" && git -C "$TMP/$1" init -q && printf '%s' "$TMP/$1"; }
save() { git -C "$1" add -A && git -C "$1" -c user.name=t -c user.email=t@example.com commit -qm x; }
says() { printf '%s' "$1" | grep -qF "$2"; }
adapt() { # fill the template the way an agent would, with placeholder answers
  local d="$1"
  find "$d/AGENTS.md" "$d/docs" "$d/.agents/skills/verify" -name '*.md' -type f | while read -r f; do
    sed -e '/NOT ADAPTED YET/d' -e 's/{{FILL: yes or no}}/no/' -e 's/{{FILL:[^}]*}}/filled/g' "$f" > "$f.new" && mv "$f.new" "$f"
  done
}

# Empty project
p="$(project "empty one")"
out="$(cd "$p" && bash "$ROOT/install.sh" --dry-run)"
t "dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
bash "$ROOT/install.sh" "$p" >/dev/null
t "adds AGENTS.md" cmp "$ROOT/AGENTS.md" "$p/AGENTS.md"
t "Claude skill link resolves" test -f "$p/.claude/skills/verify/SKILL.md"
t "no incoming folder when nothing clashed" not test -e "$p/.agents/incoming"
t "boilerplate-only files stay out" not test -e "$p/guides"
t "check fails before adaptation" not bash "$p/scripts/check.sh"
t "second install is refused" not bash "$ROOT/install.sh" "$p"
adapt "$p"
t "check passes after adaptation" bash "$p/scripts/check.sh"
save "$p"

# check.sh catches drift
sed 's/`code-kit` | no/`code-kit` | yes/' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
t "check catches a kit that isn't enabled" not bash "$p/scripts/check.sh"
printf '{"enabledPlugins": {"code-kit@tansuasici": true}}\n' > "$p/.claude/settings.json"
t "check accepts it once enabled" bash "$p/scripts/check.sh"
echo '{"mcpServers": {"tracker": {"url": "https://example.com/mcp"}}}' > "$p/.mcp.json"
t "check catches an undocumented MCP server" not bash "$p/scripts/check.sh"
echo '`tracker`: issues' >> "$p/AGENTS.md"
t "check accepts it once documented" bash "$p/scripts/check.sh"
rm "$p/docs/DESIGN.md"
t "check catches a dangling reference" not bash "$p/scripts/check.sh"
grep -v 'docs/DESIGN.md' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
t "a project without an interface can drop DESIGN.md" bash "$p/scripts/check.sh"
rm "$p/.claude/skills/verify"
t "check catches a missing Claude skill link" not bash "$p/scripts/check.sh"
git -C "$p" checkout -q -- . 2>/dev/null

# Update
echo "project text" >> "$p/AGENTS.md"
echo "old" > "$p/docs/agents/codex.md"
t "update refuses uncommitted changes" not bash "$ROOT/install.sh" "$p" --update
save "$p"
bash "$ROOT/install.sh" "$p" --update >/dev/null
t "update refreshes managed files" cmp "$ROOT/docs/agents/codex.md" "$p/docs/agents/codex.md"
t "update leaves AGENTS.md alone" grep -q "project text" "$p/AGENTS.md"

# Existing project with its own files
p="$(project existing)"
mkdir -p "$p/.claude"
echo "my agents rules" > "$p/AGENTS.md"
ln -s AGENTS.md "$p/CLAUDE.md"
echo '{"permissions": {}}' > "$p/.claude/settings.json"
save "$p"
out="$(bash "$ROOT/install.sh" "$p")"
t "existing files are untouched" test -z "$(git -C "$p" status --porcelain --untracked-files=no)"
t "templates wait in incoming" test -f "$p/.agents/incoming/AGENTS.md"
t "a symlinked CLAUDE.md counts as existing" test -f "$p/.agents/incoming/CLAUDE.md"
t "says what it kept" says "$out" "kept     AGENTS.md"
t "check reports incoming files" says "$(bash "$p/scripts/check.sh")" "incoming"

t "missing target is an error" not bash "$ROOT/install.sh" "$TMP/nope"
t "refuses to install into itself" not bash "$ROOT/install.sh" "$ROOT"

echo
echo "$((N - BAD)) of $N passed"
[ "$BAD" = 0 ]
