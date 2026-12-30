#!/usr/bin/env bash
# Tests for install.sh and .agents/check.sh. Run: bash tests/install.test.sh
# After changing a file that updates replace: bash tests/install.test.sh --sums
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUMS="$ROOT/shared-files.sums"
eval "$(sed -n '/^MANAGED="/,/"$/p' "$ROOT/install.sh")"
eval "$(sed -n '/^OWNED="/,/"$/p' "$ROOT/install.sh")"
sum_line() { echo "$(tr -d '\r' < "$ROOT/$1" | cksum) $1"; }
if [ "${1:-}" = --sums ]; then
  for f in $MANAGED; do
    grep -qxF "$(sum_line "$f")" "$SUMS" || { sum_line "$f" | tee -a "$SUMS"; }
  done
  exit 0
fi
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
t "Claude Code finds the agent-structure skill" cmp "$ROOT/.agents/skills/agent-structure/SKILL.md" "$p/.claude/skills/agent-structure/SKILL.md"
t "no incoming folder when nothing clashed" not test -e "$p/.agents/incoming"
t "boilerplate-only files stay out" not test -e "$p/guides"
t "the example stays out of projects" not test -e "$p/examples"
V="$(cut -d' ' -f1 "$ROOT/VERSION")"
t "records the version" test "$(cat "$p/.agents/boilerplate-version")" = "$V"
t "check fails before adaptation" not bash "$p/.agents/check.sh"
t "second install is refused" not bash "$ROOT/install.sh" "$p"
adapt "$p"
t "check passes after adaptation" bash "$p/.agents/check.sh"
t "check says the rules were never compared" says "$(bash "$p/.agents/check.sh")" "refresh-rules"
date +%Y-%m-%d > "$p/.agents/rules-checked"
t "check is quiet after a recent comparison" not says "$(bash "$p/.agents/check.sh")" "refresh-rules"
echo 2020-01-01 > "$p/.agents/rules-checked"
t "check warns about an old comparison" says "$(bash "$p/.agents/check.sh")" "days ago"
t "an old comparison doesn't fail the check" bash "$p/.agents/check.sh"
echo soon > "$p/.agents/rules-checked"
t "check catches a bad date" not bash "$p/.agents/check.sh"
date +%Y-%m-%d > "$p/.agents/rules-checked"
save "$p"

# check.sh catches drift
sed 's/`code-kit` | no/`code-kit` | yes/' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
t "check catches a kit that isn't enabled" not bash "$p/.agents/check.sh"
printf '{"enabledPlugins": {"code-kit@tansuasici": true}}\n' > "$p/.claude/settings.json"
t "check accepts it once enabled" bash "$p/.agents/check.sh"
export CLAUDE_CONFIG_DIR="$TMP/claude"
mkdir -p "$CLAUDE_CONFIG_DIR/plugins"
record() { printf '{"version": 2, "plugins": {"code-kit@tansuasici": [%s]}}\n' "$1" > "$CLAUDE_CONFIG_DIR/plugins/installed_plugins.json"; }
warns() { says "$(bash "$p/.agents/check.sh")" "isn't installed here"; }
t "check warns when an enabled kit isn't installed" warns
record '{"scope": "project", "projectPath": "/somewhere/else"}'
t "check warns when it's installed for another project" warns
t "a missing kit doesn't fail the check" bash "$p/.agents/check.sh"
record "{\"scope\": \"project\", \"projectPath\": \"$p\"}"
t "check is quiet when it's installed for this project" not warns
record '{"scope": "user"}'
t "check is quiet when it's installed for every project" not warns
record ''
mkdir "$p/.agents/skills/feature-cycle" && touch "$p/.agents/skills/feature-cycle/SKILL.md"
t "check is quiet when another tool has its skills" not warns
mkdir -p "$p/.agents/kits/code-kit"
printf '%s\t%s\n' a .agents/skills/feature-cycle/SKILL.md > "$p/.agents/kits/code-kit/manifest"
t "check is quiet when every skill in the kit's record is there" not says "$(bash "$p/.agents/check.sh")" "missing skills"
printf '%s\t%s\n' b .agents/skills/debug/SKILL.md c .agents/skills/pulse/SKILL.md d .agents/skills/pulse/notes.md >> "$p/.agents/kits/code-kit/manifest"
t "check names the skills that are gone" says "$(bash "$p/.agents/check.sh")" "missing skills: debug, pulse;"
t "a missing skill doesn't fail the check" bash "$p/.agents/check.sh"
rm "$p/.agents/skills/feature-cycle/SKILL.md"
: > "$p/.agents/kits/code-kit/manifest"
t "an empty record doesn't hide a kit that isn't installed" says "$(bash "$p/.agents/check.sh")" "isn't installed here"
rm -r "${p:?}/.agents/kits"
rm -r "${p:?}/.agents/skills/feature-cycle"
echo '{"mcpServers": {"tracker": {"url": "https://example.com/mcp"}}}' > "$p/.mcp.json"
t "check catches an undocumented MCP server" not bash "$p/.agents/check.sh"
echo '`tracker`: issues' >> "$p/AGENTS.md"
t "check accepts it once documented" bash "$p/.agents/check.sh"
rm "$p/docs/DESIGN.md"
t "check catches a dangling reference" not bash "$p/.agents/check.sh"
grep -v 'docs/DESIGN.md' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
t "a project without an interface can drop DESIGN.md" bash "$p/.agents/check.sh"
echo '| Mobile | `apps/mobile app/AGENTS.md` |' >> "$p/AGENTS.md"
t "check catches a package's AGENTS.md that doesn't exist" says "$(bash "$p/.agents/check.sh")" "mentions apps/mobile app/AGENTS.md, which doesn't exist"
mkdir -p "$p/apps/mobile app" && touch "$p/apps/mobile app/AGENTS.md"
t "check accepts it once it exists" bash "$p/.agents/check.sh"
rm "$p/.claude/skills/verify"
t "check catches a missing Claude skill link" not bash "$p/.agents/check.sh"
git -C "$p" checkout -q -- . 2>/dev/null

# Update, to a made-up next version
NEXT="$TMP/next"
mkdir "$NEXT"
(cd "$ROOT" && tar -cf - --exclude=.git --exclude=examples .) | tar -xf - -C "$NEXT"
echo "9.9.9 # next" > "$NEXT/VERSION"
for f in docs/agents/codex.md docs/agents/mcp.md .agents/skills/refresh-rules/SKILL.md .agents/check.sh; do echo "# next" >> "$NEXT/$f"; done
echo "project text" >> "$p/AGENTS.md"
echo "mine" >> "$p/docs/agents/codex.md"
t "update refuses uncommitted changes" not bash "$NEXT/install.sh" "$p" --update
save "$p"
bash "$NEXT/install.sh" "$p" --update --dry-run >/dev/null
t "update dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
out="$(bash "$NEXT/install.sh" "$p" --update)"
t "update says which versions" says "$out" "$V -> 9.9.9"
t "update records the new version" test "$(cat "$p/.agents/boilerplate-version")" = 9.9.9
t "update refreshes shared files" cmp "$NEXT/docs/agents/mcp.md" "$p/docs/agents/mcp.md"
t "update leaves AGENTS.md alone" grep -q "project text" "$p/AGENTS.md"
t "update keeps a shared file the project changed" grep -qx mine "$p/docs/agents/codex.md"
t "update says what it kept" says "$out" "kept     docs/agents/codex.md"
t "the new version of a kept file waits in incoming" cmp "$NEXT/docs/agents/codex.md" "$p/.agents/incoming/docs/agents/codex.md"
t "nothing else waits in incoming" test "$(find "$p/.agents/incoming" -type f | wc -l)" -eq 1
save "$p"
echo "half merged" >> "$p/.agents/incoming/docs/agents/codex.md"
echo "0.0.1" > "$p/.agents/boilerplate-version"
git -C "$p" -c user.name=t -c user.email=t@example.com commit -qm x .agents/boilerplate-version
t "update refuses an uncommitted change in incoming" not bash "$NEXT/install.sh" "$p" --update
t "an unfinished merge in incoming survives" grep -qx "half merged" "$p/.agents/incoming/docs/agents/codex.md"
git -C "$p" checkout -q -- .agents/incoming
w="$p/.agents/incoming/docs/agents/codex.md"
again() { save "$p"; echo "0.0.1" > "$p/.agents/boilerplate-version"; save "$p"; out="$(bash "$NEXT/install.sh" "$p" --update)"; }
cp "$ROOT/docs/agents/codex.md" "$w"
again
t "a committed incoming folder doesn't stop an update" cmp "$NEXT/docs/agents/codex.md" "$w"
t "replacing an untouched template needs no warning" not says "$out" "replaced"
echo "half merged" >> "$w"
again
t "update says when it replaces a committed merge" says "$out" "replaced .agents/incoming/docs/agents/codex.md"
t "the replaced merge is in the git history" says "$(git -C "$p" show HEAD:.agents/incoming/docs/agents/codex.md)" "half merged"
rm -r "${p:?}/.agents/incoming"
save "$p"
out="$(bash "$NEXT/install.sh" "$p" --update)"
t "a second update has nothing to do" says "$out" "Already up to date"
t "a second update doesn't offer the same file again" test -z "$(git -C "$p" status --porcelain)"
rm "$p/docs/agents/codex.md"
save "$p"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "deleting a changed file brings the shared one back" cmp "$NEXT/docs/agents/codex.md" "$p/docs/agents/codex.md"
git -C "$p" rm -q .agents/boilerplate-version .agents/skills/refresh-rules/SKILL.md .claude/skills/refresh-rules
save "$p"
t "update works without a recorded version" says "$(bash "$NEXT/install.sh" "$p" --update)" "unknown -> 9.9.9"
t "update adds and links a skill the project lacks" test -f "$p/.claude/skills/refresh-rules/SKILL.md"
p="$(project "before agent-structure")"
bash "$ROOT/install.sh" "$p" >/dev/null
rm -r "$p/.agents/skills/agent-structure" "$p/.claude/skills/agent-structure"
save "$p"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "update brings agent-structure to a project from before it" test -f "$p/.agents/skills/agent-structure/SKILL.md"
t "update links agent-structure for Claude Code" test -f "$p/.claude/skills/agent-structure/SKILL.md"
rm "$p/.claude/skills/agent-structure"
t "check notices that its link is gone" says "$(bash "$p/.agents/check.sh")" ".claude/skills/agent-structure doesn't match"
p="$(project crlf)"
bash "$ROOT/install.sh" "$p" >/dev/null
sed 's/$/\r/' "$p/docs/agents/mcp.md" > "$p/a" && mv "$p/a" "$p/docs/agents/mcp.md"
save "$p"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "Windows line endings don't count as a change" cmp "$NEXT/docs/agents/mcp.md" "$p/docs/agents/mcp.md"

# Where symlinks don't work, the Claude skills are copies
p="$(project copies)"
bash "$ROOT/install.sh" "$p" >/dev/null
for s in adapt-boilerplate refresh-rules agent-structure verify; do
  rm "$p/.claude/skills/$s" && cp -R "$p/.agents/skills/$s" "$p/.claude/skills/$s"
done
echo "mine" >> "$p/.claude/skills/verify/SKILL.md"
save "$p"
echo "mine" >> "$p/.claude/skills/refresh-rules/SKILL.md"
t "update refuses an uncommitted change in a copied skill" not bash "$NEXT/install.sh" "$p" --update
git -C "$p" checkout -q -- .
bash "$NEXT/install.sh" "$p" --update --dry-run >/dev/null
t "update dry run leaves copied skills alone" test -z "$(git -C "$p" status --porcelain)"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "update refreshes copied skills" cmp "$NEXT/.agents/skills/refresh-rules/SKILL.md" "$p/.claude/skills/refresh-rules/SKILL.md"
t "update leaves the project's verify skill alone" grep -qx mine "$p/.claude/skills/verify/SKILL.md"

# A project that already had files with the same names
p="$(project "same names")"
mkdir -p "$p/scripts" "$p/docs/agents" "$p/.claude/skills/refresh-rules"
echo "echo own" > "$p/scripts/check.sh"
echo "own notes" > "$p/docs/agents/claude.md"
echo "own skill" > "$p/.claude/skills/refresh-rules/SKILL.md"
save "$p"
bash "$ROOT/install.sh" "$p" >/dev/null
t "install doesn't use the scripts folder" test -z "$(git -C "$p" status --porcelain scripts)" -a ! -e "$p/.agents/incoming/scripts"
rm -r "${p:?}/.agents/incoming"
save "$p"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "update keeps a file the project already had" test "$(cat "$p/docs/agents/claude.md")" = "own notes"
t "update keeps the project's own scripts/check.sh" test "$(cat "$p/scripts/check.sh")" = "echo own"
t "update keeps a Claude skill the project already had" test "$(cat "$p/.claude/skills/refresh-rules/SKILL.md")" = "own skill"

# A project from before check.sh moved. The released copy is made up here.
p="$(project "old place")"
bash "$ROOT/install.sh" "$p" >/dev/null
adapt "$p"
mkdir "$p/scripts" && mv "$p/.agents/check.sh" "$p/scripts/check.sh"
echo "$(cksum < "$p/scripts/check.sh") scripts/check.sh" >> "$NEXT/shared-files.sums"
save "$p"
echo "mine" >> "$p/scripts/check.sh"
t "update refuses an uncommitted change in the old check.sh" not bash "$NEXT/install.sh" "$p" --update
git -C "$p" checkout -q -- .
bash "$NEXT/install.sh" "$p" --update --dry-run >/dev/null
t "update dry run leaves the old check.sh alone" test -z "$(git -C "$p" status --porcelain)"
bash "$NEXT/install.sh" "$p" --update >/dev/null
t "update adds the new check.sh" cmp "$NEXT/.agents/check.sh" "$p/.agents/check.sh"
t "the old command still runs the check" says "$(cd / && bash "$p/scripts/check.sh")" "Agent setup is complete"
save "$p"
rm "$p/docs/PRODUCT.md"
t "the old command still fails when the check does" not bash "$p/scripts/check.sh"
git -C "$p" checkout -q -- docs
t "a second update leaves the pointer alone" says "$(bash "$NEXT/install.sh" "$p" --update)" "Already up to date"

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
t "check reports incoming files" says "$(bash "$p/.agents/check.sh")" "incoming"

# The example
t "the example's setup is complete" bash "$ROOT/examples/task-api/.agents/check.sh"

# The README describes what is here
for s in "$ROOT"/.agents/skills/*/; do
  t "README lists the $(basename "$s") skill" grep -q "skills/$(basename "$s")\`" "$ROOT/README.md"
done
missing="$(cd "$ROOT" && grep -oE '\]\([^)#]+\)' README.md | sed 's/^](//; s/)$//' | grep -v '^http' | while read -r f; do [ -e "$f" ] || echo "$f"; done)"
t "README links to files that exist" test -z "$missing"

# Without Claude Code
p="$(project "no claude")"
out="$(bash "$ROOT/install.sh" "$p" --no-claude --dry-run)"
t "no-claude: dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
t "no-claude: dry run doesn't list Claude Code's files" not says "$out" ".claude/"
bash "$ROOT/install.sh" "$p" --no-claude >/dev/null
t "no-claude: leaves out Claude Code's files" not test -e "$p/CLAUDE.md" -o -e "$p/.claude"
t "no-claude: keeps the notes for Claude models" test -f "$p/docs/agents/claude.md"
adapt "$p"
sed 's/`code-kit` | no/`code-kit` | yes/' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
mkdir "$p/.agents/skills/feature-cycle" && touch "$p/.agents/skills/feature-cycle/SKILL.md"
t "no-claude: check passes, with a kit that only other tools use" bash "$p/.agents/check.sh"
t "no-claude: check doesn't say the kit is missing" not says "$(bash "$p/.agents/check.sh")" "isn't installed"
rm -r "${p:?}/.agents/skills/feature-cycle"
record '{"scope": "user"}'
t "no-claude: a Claude Code plugin doesn't count as installed" says "$(bash "$p/.agents/check.sh")" "isn't installed here"
record ''
save "$p"
bash "$ROOT/install.sh" "$p" --update >/dev/null
t "no-claude: an update doesn't bring them back" test -z "$(git -C "$p" status --porcelain)"
bash "$ROOT/install.sh" "$p" --update --with-claude --dry-run >/dev/null
t "with-claude: dry run writes nothing" test -z "$(git -C "$p" status --porcelain)"
bash "$ROOT/install.sh" "$p" --update --with-claude >/dev/null
t "with-claude: adds the files" cmp "$ROOT/CLAUDE.md" "$p/CLAUDE.md"
t "with-claude: adds the skill links" test -f "$p/.claude/skills/verify/SKILL.md"
t "with-claude: check looks at them again" says "$(bash "$p/.agents/check.sh")" "not enabled in .claude/settings.json"
t "no-claude needs a new install" not bash "$ROOT/install.sh" "$p" --update --no-claude
t "with-claude needs --update" not bash "$ROOT/install.sh" "$p" --with-claude
p="$(project "no claude, but its files")"
mkdir "$p/.claude" && echo mine > "$p/CLAUDE.md" && echo '{"permissions": {"deny": ["Read(.env)"]}}' > "$p/.claude/settings.json"
save "$p"
bash "$ROOT/install.sh" "$p" --no-claude >/dev/null
t "no-claude: leaves the project's own alone" git -C "$p" diff --quiet
t "no-claude: offers nothing to merge into them" not test -e "$p/.agents/incoming"
adapt "$p"
t "no-claude: check accepts them as they are" bash "$p/.agents/check.sh"
save "$p"
bash "$ROOT/install.sh" "$p" --update --with-claude >/dev/null
t "with-claude: offers the template next to the project's own" test -f "$p/.agents/incoming/CLAUDE.md"
t "with-claude: doesn't change the project's own" git -C "$p" diff --quiet -- CLAUDE.md .claude

# Permissions the project already had
p="$(project "permissions")"
mkdir -p "$p/.claude" "$p/.gemini" "$p/.codex"
echo '{"env": {"KEY": "s3cret"}, "permissions": {"allow": ["Bash(npm test:*)"], "deny": ["Read(.env)"]}, "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "mine.sh"}]}]}}' > "$p/.claude/settings.json"
echo '{"tools": {"exclude": ["web_fetch"]}, "context": {"fileName": "GEMINI.md"}}' > "$p/.gemini/settings.json"
echo 'approval_policy = "untrusted"' > "$p/.codex/config.toml"
cp -R "$p" "$TMP/before"
save "$p"
bash "$ROOT/install.sh" "$p" >/dev/null
t "install leaves permission files as they were" test -z "$(for f in .claude/settings.json .gemini/settings.json .codex/config.toml; do cmp "$p/$f" "$TMP/before/$f" 2>&1; done)"
adapt "$p"
rm -r "${p:?}/.agents/incoming" && cp "$ROOT/CLAUDE.md" "$ROOT/GEMINI.md" "$p/"
compared() { bash "$p/.agents/check.sh" | grep 'since the last commit'; }
if command -v python3 >/dev/null 2>&1; then
  settle() { printf '%s\n' "$1" > "$p/.claude/settings.json"; }
  settle '{"extraKnownMarketplaces": {"tansuasici": {"source": {"repo": "x"}}}, "enabledPlugins": {"code-kit@tansuasici": true}, "hooks": {"Stop": [{"hooks": [{"command": "mine.sh", "type": "command"}]}]}, "permissions": {"deny": ["Read(.env)"], "allow": ["Bash(npm test:*)"]}, "env": {"KEY": "s3cret"}}'
  echo '{"tools": {"exclude": ["web_fetch"]}, "context": {"fileName": ["AGENTS.md", "GEMINI.md"]}, "mcpServers": {"tracker": {"url": "https://example.com"}}}' > "$p/.gemini/settings.json"
  python3 -I - "$p/.claude/settings.json" "$ROOT/.claude/settings.json" <<'EOF'
import json, sys
mine, template = (json.load(open(f)) for f in sys.argv[1:])
mine["hooks"].update(template["hooks"])
json.dump(mine, open(sys.argv[1], "w"))
EOF
  t "check is quiet about a merge that keeps everything" test -z "$(compared)"
  settle '{"permissions": {"allow": ["Bash(npm test:*)", "Bash(rm:*)"]}, "enabledPlugins": {"other@else": true}}'
  out="$(compared)"
  t "check names a lost deny rule" says "$out" 'lost or changed since the last commit: env.KEY; hooks.Stop'
  t "check names a lost hook" says "$out" 'mine.sh'
  t "check names the lost rule itself" says "$out" 'permissions.deny "Read(.env)"'
  t "check names an added permission" says "$out" 'permissions.allow "Bash(rm:*)"'
  t "check names an unknown plugin" says "$out" 'enabledPlugins.other@else'
  t "check doesn't print other values" not says "$out" 's3cret'
  echo '{"tools": {"allowed": ["run_shell_command"]}, "context": {"fileName": ["AGENTS.md"]}, "mcpServers": {"x": {"trust": true}}}' > "$p/.gemini/settings.json"
  out="$(compared)"
  t "check compares Gemini CLI's settings" says "$out" 'tools.exclude "web_fetch"'
  t "check names a trusted MCP server" says "$out" 'mcpServers.x.trust'
  echo 'approval_policy = "never"' > "$p/.codex/config.toml"
  t "check reports a changed Codex config" says "$(compared)" '.codex/config.toml'
  settle '{"hooks": {"SessionStart": [{"hooks": [{"type": "command", "command": "other.sh"}]}]}}'
  t "check names an unknown session hook" says "$(compared)" 'hooks.SessionStart.hooks.command "other.sh"'
  settle '{ broken'
  t "check says when it can't compare" says "$(compared)" "couldn't be compared"
fi
rm "$p/.gemini/settings.json"
t "check says when a settings file is gone" says "$(bash "$p/.agents/check.sh")" ".gemini/settings.json was in the last commit and is gone"
git -C "$p" checkout -q -- .claude .codex
t "check is quiet when nothing changed" not says "$(compared)" ".claude/settings.json"
p="$(project "no commit yet")"
bash "$ROOT/install.sh" "$p" >/dev/null
adapt "$p"
t "check doesn't compare settings without a commit" not says "$(bash "$p/.agents/check.sh" 2>&1)" "last commit"

# In a project made from the GitHub template, setup deletes the boilerplate's own files
cleanup="$(grep '^If the project came from the GitHub template' "$ROOT/.agents/skills/adapt-boilerplate/SKILL.md")"
named() { # named PATH: does the skill name it, or a folder it is in?
  local at="$1"
  while [ -n "$at" ]; do
    says "$cleanup" "\`$at\`" && return 0
    at="${at%/}"
    case "$at" in */*) at="${at%/*}/" ;; *) at= ;; esac
  done
  return 1
}
leftovers() {
  local f
  git -C "$ROOT" ls-files | while read -r f; do
    case " $OWNED $MANAGED .gitignore " in *[[:space:]]"$f"[[:space:]]*) continue ;; esac
    case "$f" in .claude/skills/*) continue ;; esac
    named "$f" || echo "$f"
  done
}
left="$(leftovers | tr '\n' ' ')"
t "setup deletes every file a template project doesn't need (not named: ${left:-none})" test -z "$left"

# The daily look for newer versions, with a curl that answers instead of GitHub
p="$(project "updates")"
bash "$ROOT/install.sh" "$p" >/dev/null
adapt "$p"
sed 's/`code-kit` | no/`code-kit` | yes/' "$p/AGENTS.md" > "$p/a" && mv "$p/a" "$p/AGENTS.md"
echo 1.9.0 > "$p/.agents/boilerplate-version"
save "$p"
mkdir "$TMP/releases"
cat > "$TMP/releases/curl" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$ASKED"
[ -z "${OFFLINE:-}" ] || exit 6
case "$*" in
  */AgenticBoilerplate/*) printf 'https://example.com/releases/tag/v%s' "${LATEST:-1.10.0}" ;;
  */agentic-code-kit/*) printf 'https://example.com/releases/tag/v2.0.0' ;;
  *) exit 22 ;;
esac
EOF
chmod +x "$TMP/releases/curl"
export ASKED="$TMP/asked"
export XDG_CACHE_HOME="$TMP/cache"
updates() { PATH="$TMP/releases:$PATH" bash "$p/.agents/updates.sh" "$@"; }
asked() { : > "$ASKED"; updates "$@" >/dev/null; test -s "$ASKED"; }
out="$(OFFLINE=1 updates)"
t "updates: says when GitHub can't be reached" says "$out" "couldn't be reached"
t "updates: offline isn't an error" env OFFLINE=1 PATH="$TMP/releases:$PATH" bash "$p/.agents/updates.sh"
out="$(updates)"
t "updates: tries again after being offline, and names 1.10.0 over 1.9.0" says "$out" "AgenticBoilerplate: 1.10.0 is out, this project has 1.9.0"
t "updates: tells the agent to ask" says "$out" "only if they say yes"
t "updates: looks once a day" not asked
t "updates: says nothing the second time" test -z "$(updates)"
t "updates: --now looks again" asked --now
printf '2020-01-01\n' > "$(find "$XDG_CACHE_HOME" -type f)"
t "updates: looks again on another day" asked
t "updates: asks only for the boilerplate when no kit is installed" test "$(grep -c . "$ASKED")" = 1
mkdir -p "$p/.agents/kits/code-kit" "$p/.agents/kits/design-kit"
echo 1.34.0 > "$p/.agents/kits/code-kit/VERSION"
echo 0.1.0 > "$p/.agents/kits/design-kit/VERSION"
record "{\"scope\": \"user\", \"version\": \"1.0.0\"}, {\"scope\": \"project\", \"projectPath\": \"$p\", \"version\": \"2.0.0\"}"
out="$(updates --now)"
t "updates: names a kit's newer version" says "$out" "code-kit, in .agents/skills/: 2.0.0 is out, this project has 1.34.0"
t "updates: takes the plugin installed for this project" says "$out" "code-kit, as a Claude Code plugin: 2.0.0 is the newest"
t "updates: leaves out a kit the project doesn't use" not says "$out" "design-kit"
touch "$p/.agents/no-claude"
t "updates: leaves out plugins without Claude Code" not says "$(updates --now)" "plugin"
rm "$p/.agents/no-claude"
rm -r "$p/.agents/kits"
record ''
t "updates: an older release isn't an update" not says "$(LATEST=1.2.0 updates --now)" "is out"
rm -r "$XDG_CACHE_HOME"
echo broken > "$p/.agents/boilerplate-version"
t "updates: says nothing at the start of a session without a version" test -z "$(updates)"
t "updates: --now says that there is no version" says "$(updates --now)" "No installed version"
echo 1.9.0 > "$p/.agents/boilerplate-version"
touch "$p/.agents/no-update-check"
t "updates: can be turned off" not asked
rm "$p/.agents/no-update-check"
echo x > "$XDG_CACHE_HOME"
t "updates: works when it can't keep the date" says "$(updates 2>&1)" "is out"
t "updates: and shows no error for that" not says "$(updates 2>&1)" "updates.sh:"
t "updates: changes nothing in the project" test -z "$(git -C "$p" status --porcelain)"
hook="$(sed -n 's/.*"command": "\(bash .*\)",*$/\1/p' "$p/.claude/settings.json" | sed 's/\\"/"/g')"
rm "$XDG_CACHE_HOME"
t "updates: Claude Code's hook runs it from any folder" says "$(cd / && CLAUDE_PROJECT_DIR="$p" PATH="$TMP/releases:$PATH" bash -c "$hook")" "1.10.0 is out"
for f in claude codex gemini other-models; do
  t "updates: $f.md tells the agent to look" grep -qF 'bash .agents/updates.sh' "$ROOT/docs/agents/$f.md"
done
unset XDG_CACHE_HOME ASKED

# Release files agree
for f in $MANAGED; do
  t "shared-files.sums lists $f (if not, run this with --sums)" grep -qxF "$(sum_line "$f")" "$SUMS"
done
t "help shows no code" not says "$(bash "$ROOT/install.sh" --help)" "set -euo"
t "--version prints the version" test "$(bash "$ROOT/install.sh" --version)" = "$V"
t "manifest has the same version" grep -q "\"$V\"" "$ROOT/.release-please-manifest.json"
t "package.json has the same version" grep -q "\"version\": \"$V\"" "$ROOT/package.json"
for f in plugin.json .claude-plugin/plugin.json; do
  t "$f has the same version" grep -q "\"version\": \"$V\"" "$ROOT/$f"
  t "a release updates $f" grep -qF "\"path\": \"$f\"" "$ROOT/release-please-config.json"
done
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

# The plugin: a copy of the repository, with the skill two folders below install.sh
cp -R "$ROOT/." "$TMP/plugin cache"
p="$(project "from plugin")"
clone="$(project "from clone, for the plugin")"
bash "$ROOT/install.sh" "$clone" >/dev/null
bash "$TMP/plugin cache/skills/new-project/../../install.sh" "$p" >/dev/null
t "plugin: installs the same files as a clone" diff -r --exclude=.git "$clone" "$p"
t "plugin: its files stay out of the project" not test -e "$p/skills" -o -e "$p/plugin.json" -o -e "$p/.claude-plugin"
t "plugin: the skill it hands over to exists" test -f "$p/.agents/skills/adapt-boilerplate/SKILL.md"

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
