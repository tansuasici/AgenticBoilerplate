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
t "the example stays out of projects" not test -e "$p/examples"
V="$(cut -d' ' -f1 "$ROOT/VERSION")"
t "records the version" test "$(cat "$p/.agents/boilerplate-version")" = "$V"
t "check fails before adaptation" not bash "$p/scripts/check.sh"
t "second install is refused" not bash "$ROOT/install.sh" "$p"
adapt "$p"
t "check passes after adaptation" bash "$p/scripts/check.sh"
t "check says the rules were never compared" says "$(bash "$p/scripts/check.sh")" "refresh-rules"
date +%Y-%m-%d > "$p/.agents/rules-checked"
t "check is quiet after a recent comparison" not says "$(bash "$p/scripts/check.sh")" "refresh-rules"
echo 2020-01-01 > "$p/.agents/rules-checked"
t "check warns about an old comparison" says "$(bash "$p/scripts/check.sh")" "days ago"
t "an old comparison doesn't fail the check" bash "$p/scripts/check.sh"
echo soon > "$p/.agents/rules-checked"
t "check catches a bad date" not bash "$p/scripts/check.sh"
date +%Y-%m-%d > "$p/.agents/rules-checked"
save "$p"

# check.sh catches drift
sed 's/`code-kit` | no/`code-kit` | yes/' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
t "check catches a kit that isn't enabled" not bash "$p/scripts/check.sh"
printf '{"enabledPlugins": {"code-kit@tansuasici": true}}\n' > "$p/.claude/settings.json"
t "check accepts it once enabled" bash "$p/scripts/check.sh"
export CLAUDE_CONFIG_DIR="$TMP/claude"
mkdir -p "$CLAUDE_CONFIG_DIR/plugins"
record() { printf '{"version": 2, "plugins": {"code-kit@tansuasici": [%s]}}\n' "$1" > "$CLAUDE_CONFIG_DIR/plugins/installed_plugins.json"; }
warns() { says "$(bash "$p/scripts/check.sh")" "isn't installed here"; }
t "check warns when an enabled kit isn't installed" warns
record '{"scope": "project", "projectPath": "/somewhere/else"}'
t "check warns when it's installed for another project" warns
t "a missing kit doesn't fail the check" bash "$p/scripts/check.sh"
record "{\"scope\": \"project\", \"projectPath\": \"$p\"}"
t "check is quiet when it's installed for this project" not warns
record '{"scope": "user"}'
t "check is quiet when it's installed for every project" not warns
record ''
mkdir "$p/.agents/skills/feature-cycle" && touch "$p/.agents/skills/feature-cycle/SKILL.md"
t "check is quiet when another tool has its skills" not warns
mkdir -p "$p/.agents/kits/code-kit"
printf '%s\t%s\n' a .agents/skills/feature-cycle/SKILL.md > "$p/.agents/kits/code-kit/manifest"
t "check is quiet when every skill in the kit's record is there" not says "$(bash "$p/scripts/check.sh")" "missing skills"
printf '%s\t%s\n' b .agents/skills/debug/SKILL.md c .agents/skills/pulse/SKILL.md d .agents/skills/pulse/notes.md >> "$p/.agents/kits/code-kit/manifest"
t "check names the skills that are gone" says "$(bash "$p/scripts/check.sh")" "missing skills: debug, pulse;"
t "a missing skill doesn't fail the check" bash "$p/scripts/check.sh"
rm "$p/.agents/skills/feature-cycle/SKILL.md"
: > "$p/.agents/kits/code-kit/manifest"
t "an empty record doesn't hide a kit that isn't installed" says "$(bash "$p/scripts/check.sh")" "isn't installed here"
rm -r "${p:?}/.agents/kits"
rm -r "${p:?}/.agents/skills/feature-cycle"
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
echo "0.0.1" > "$p/.agents/boilerplate-version"
t "update refuses uncommitted changes" not bash "$ROOT/install.sh" "$p" --update
save "$p"
bash "$ROOT/install.sh" "$p" --update --dry-run >/dev/null
t "update dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
out="$(bash "$ROOT/install.sh" "$p" --update)"
t "update says which versions" says "$out" "0.0.1 -> $V"
t "update records the new version" test "$(cat "$p/.agents/boilerplate-version")" = "$V"
save "$p"
t "a second update has nothing to do" says "$(bash "$ROOT/install.sh" "$p" --update)" "Already up to date"
git -C "$p" rm -q .agents/boilerplate-version .agents/skills/refresh-rules/SKILL.md .claude/skills/refresh-rules
save "$p"
t "update works without a recorded version" says "$(bash "$ROOT/install.sh" "$p" --update)" "unknown -> $V"
t "update adds and links a skill the project lacks" test -f "$p/.claude/skills/refresh-rules/SKILL.md"
t "update refreshes managed files" cmp "$ROOT/docs/agents/codex.md" "$p/docs/agents/codex.md"
t "update leaves AGENTS.md alone" grep -q "project text" "$p/AGENTS.md"

# Where symlinks don't work, the Claude skills are copies
p="$(project copies)"
bash "$ROOT/install.sh" "$p" >/dev/null
for s in adapt-boilerplate refresh-rules verify; do
  rm "$p/.claude/skills/$s" && cp -R "$p/.agents/skills/$s" "$p/.claude/skills/$s"
  echo "old" >> "$p/.agents/skills/$s/SKILL.md"
  echo "old" >> "$p/.claude/skills/$s/SKILL.md"
done
save "$p"
echo "mine" >> "$p/.claude/skills/refresh-rules/SKILL.md"
t "update refuses an uncommitted change in a copied skill" not bash "$ROOT/install.sh" "$p" --update
git -C "$p" checkout -q -- .
bash "$ROOT/install.sh" "$p" --update --dry-run >/dev/null
t "update dry run leaves copied skills alone" test -z "$(git -C "$p" status --porcelain)"
bash "$ROOT/install.sh" "$p" --update >/dev/null
t "update refreshes copied skills" cmp "$ROOT/.agents/skills/refresh-rules/SKILL.md" "$p/.claude/skills/refresh-rules/SKILL.md"
t "update leaves the project's verify skill alone" grep -q old "$p/.claude/skills/verify/SKILL.md"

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

# The example
t "the example's setup is complete" bash "$ROOT/examples/task-api/scripts/check.sh"

# The README describes what is here
for s in "$ROOT"/.agents/skills/*/; do
  t "README lists the $(basename "$s") skill" grep -q "skills/$(basename "$s")\`" "$ROOT/README.md"
done
missing="$(cd "$ROOT" && grep -oE '\]\([^)#]+\)' README.md | sed 's/^](//; s/)$//' | grep -v '^http' | while read -r f; do [ -e "$f" ] || echo "$f"; done)"
t "README links to files that exist" test -z "$missing"

# Release files agree
t "help shows no code" not says "$(bash "$ROOT/install.sh" --help)" "set -euo"
t "--version prints the version" test "$(bash "$ROOT/install.sh" --version)" = "$V"
t "manifest has the same version" grep -q "\"$V\"" "$ROOT/.release-please-manifest.json"
t "package.json has the same version" grep -q "\"version\": \"$V\"" "$ROOT/package.json"
t "changelog starts with this version" test "$(sed -n 's/^## \[\([0-9.]*\)\].*/\1/p' "$ROOT/CHANGELOG.md" | head -n 1)" = "$V"

t "missing target is an error" not bash "$ROOT/install.sh" "$TMP/nope"
t "refuses to install into itself" not bash "$ROOT/install.sh" "$ROOT"

# get.sh, with a curl that serves this copy instead of GitHub
mkdir "$TMP/fake" "$TMP/dl"
cp -R "$ROOT" "$TMP/dl/AgenticBoilerplate-$V"
tar -czf "$TMP/release.tar.gz" -C "$TMP/dl" "AgenticBoilerplate-$V"
cat > "$TMP/fake/curl" <<EOF
#!/usr/bin/env bash
case "\$*" in
  *releases/latest) printf '%s' "\${LATEST-https://example.com/releases/tag/v$V}" ;;
  *tags/v$V.tar.gz) cat "$TMP/release.tar.gz" ;;
  *) exit 22 ;;
esac
EOF
chmod +x "$TMP/fake/curl"
get() { (cd "$1" && shift && PATH="$TMP/fake:$PATH" bash -s -- "$@" < "$ROOT/get.sh"); }
clone="$(project "clone install")"
p="$(project "get install")"
bash "$ROOT/install.sh" "$clone" >/dev/null
get "$p" --dry-run >/dev/null
t "get: dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
get "$p" >/dev/null
t "get: installs the same files as a clone" diff -r --exclude=.git "$clone" "$p"
t "get: a second install is refused" not get "$p"
save "$p"
t "get: update works" says "$(get "$p" --update)" "Already up to date"
p="$(project "get failure")"
t "get: no release is an error" not env LATEST=https://example.com/releases bash -c "cd '$p' && PATH='$TMP/fake':\$PATH bash '$ROOT/get.sh'"
t "get: a failed download is an error" not env LATEST=https://example.com/v0.0.0 bash -c "cd '$p' && PATH='$TMP/fake':\$PATH bash '$ROOT/get.sh'"
size="$(wc -c < "$ROOT/get.sh")"
for cut in 4 6 10 14 60 400; do # bytes missing at the end
  (cd "$p" && head -c $((size - cut)) "$ROOT/get.sh" | PATH="$TMP/fake:$PATH" bash >/dev/null 2>&1)
done
t "get: failures and half downloads leave the project alone" test -z "$(git -C "$p" status --porcelain)"

# The npm package, as npx would run it
if command -v npm >/dev/null 2>&1; then
  mkdir "$TMP/pack"
  (cd "$ROOT" && npm pack --silent --pack-destination "$TMP/pack" >/dev/null 2>&1)
  tar -xzf "$TMP/pack/"*.tgz -C "$TMP/pack"
  t "npm: the example stays out of the package" not test -e "$TMP/pack/package/examples"
  cli="$TMP/pack/package/bin/agentic-boilerplate.js"
  clone="$(project "from clone")"
  p="$(project "from npm")"
  bash "$ROOT/install.sh" "$clone" >/dev/null
  (cd "$p" && node "$cli" init --dry-run >/dev/null)
  t "npm: dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
  (cd "$p" && node "$cli" init >/dev/null)
  t "npm: installs the same files as a clone" diff -r --exclude=.git "$clone" "$p"
  t "npm: a second init is refused" not node "$cli" init "$p"
  save "$p"
  t "npm: update runs on another folder" says "$(node "$cli" update "$p")" "Already up to date"
  t "npm: prints the version" test "$(node "$cli" --version)" = "$V"
  t "npm: an unknown command is an error" not node "$cli" instal
  t "npm: init --help installs nothing" says "$(node "$cli" init --help)" "npx @tansuasici"
  t "npm: says so when bash is missing" says "$(PATH=/nonexistent "$(command -v node)" "$cli" init 2>&1)" "bash was not found"
else
  echo "skip  npm package (npm isn't installed)"
fi

echo
echo "$((N - BAD)) of $N passed"
[ "$BAD" = 0 ]
