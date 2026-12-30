#!/usr/bin/env bash
#
# check.sh: is this project's agent setup complete and consistent?
#
#   bash .agents/check.sh
#
# Exits 0 when nothing is left to do. Warnings don't fail it. It checks form
# only: it can't tell whether what the files say is true.
#
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

FAILS=0
fail() { printf 'FAIL  %s\n' "$1"; FAILS=$((FAILS + 1)); }
warn() { printf 'warn  %s\n' "$1"; }

# Does the project leave out Claude Code's files (install.sh --no-claude)?
claude=yes
[ -f .agents/no-claude ] && claude=no

[ "$claude" = no ] || [ -f CLAUDE.md ] || fail "CLAUDE.md is missing"
for f in AGENTS.md GEMINI.md docs/PRODUCT.md docs/DEVELOPMENT.md docs/SECURITY.md \
  docs/agents/claude.md docs/agents/codex.md docs/agents/gemini.md \
  docs/agents/other-models.md docs/agents/kits.md docs/agents/mcp.md .agents/skills/verify/SKILL.md; do
  [ -f "$f" ] || fail "$f is missing"
done

# Adaptation finished?
if grep -q 'NOT ADAPTED YET' AGENTS.md 2>/dev/null; then
  fail "AGENTS.md still has the NOT ADAPTED YET notice"
fi
for f in AGENTS.md CLAUDE.md GEMINI.md docs/*.md docs/agents/*.md .agents/skills/verify/SKILL.md; do
  [ -f "$f" ] || continue
  while IFS=: read -r line _; do
    [ -n "$line" ] && fail "$f:$line has an unfilled placeholder"
  done < <(grep -n '{{FILL' "$f")
done
if [ -d .agents/incoming ]; then
  fail ".agents/incoming still has files to merge"
fi

# Each tool reaches the shared instructions?
if [ "$claude" = yes ] && [ -f CLAUDE.md ]; then
  grep -q '^@AGENTS\.md' CLAUDE.md || fail "CLAUDE.md doesn't import @AGENTS.md"
  grep -q '^@docs/agents/claude\.md' CLAUDE.md || fail "CLAUDE.md doesn't import @docs/agents/claude.md"
fi
if [ -f GEMINI.md ] && ! grep -q 'AGENTS\.md' GEMINI.md; then
  fail "GEMINI.md doesn't point to AGENTS.md"
fi
grep -q 'AGENTS\.md' .gemini/settings.json 2>/dev/null ||
  fail ".gemini/settings.json doesn't list AGENTS.md, so Gemini CLI won't load it"
for d in .agents/skills/*/; do
  [ "$claude" = yes ] || break
  [ -f "${d}SKILL.md" ] || continue
  name="$(basename "$d")"
  case "$name" in adapt-boilerplate | refresh-rules | agent-structure | verify) ;; *) continue ;; esac
  if ! cmp -s "${d}SKILL.md" ".claude/skills/$name/SKILL.md"; then
    fail ".claude/skills/$name doesn't match .agents/skills/$name (link it: ln -s ../../.agents/skills/$name .claude/skills/$name)"
  fi
done

# Is a kit installed here? Yes if another tool's skills are in .agents/skills/, or
# if Claude Code's record of plugins has it for this folder or for every project.
kit_installed() { # kit_installed KIT
  local skill
  case "$1" in code-kit) skill=feature-cycle ;; design-kit) skill=stress-ui ;; *) skill=playbook-process ;; esac
  [ -f ".agents/skills/$skill/SKILL.md" ] && return 0
  [ "$claude" = yes ] || return 1
  command -v python3 >/dev/null 2>&1 || return 0 # can't tell, so don't warn
  python3 -I - "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plugins/installed_plugins.json" "$1@tansuasici" <<'PY' 2>/dev/null
import json, os, sys
here = os.path.realpath(".")
for i in json.load(open(sys.argv[1]))["plugins"].get(sys.argv[2], []):
    if i.get("scope") == "user" or os.path.realpath(i.get("projectPath") or "/") == here:
        sys.exit(0)
sys.exit(1)
PY
}

# The skills a kit's own record lists but the project doesn't have. Plugins leave
# no record here, so this covers installs into .agents/skills/ only.
kit_record() { # kit_record KIT
  case "$1" in playbook-kit) echo playbook/.kit-manifest ;; *) echo ".agents/kits/$1/manifest" ;; esac
}
missing_skills() { # missing_skills RECORD
  grep -oE '\.agents/skills/[^/]+/SKILL\.md$' "$1" 2>/dev/null | sort -u | while read -r f; do
    [ -f "$f" ] || basename "$(dirname "$f")"
  done | paste -sd, - | sed 's/,/, /g'
}

if [ -f AGENTS.md ]; then
  # Files that AGENTS.md sends agents to must exist.
  while read -r ref; do
    [ -e "$ref" ] || fail "AGENTS.md mentions $ref, which doesn't exist"
  done < <(grep -oE '`((docs|scripts|\.agents)/[A-Za-z0-9_./-]+|[^`*<>{}]+/AGENTS\.md)`' AGENTS.md | tr -d '`' | sort -u)

  # Size. Antigravity cuts a rule file at 24,000 bytes.
  bytes="$(wc -c < AGENTS.md | tr -d ' ')"
  lines="$(wc -l < AGENTS.md | tr -d ' ')"
  if [ "$bytes" -gt 24000 ]; then
    fail "AGENTS.md is $bytes bytes; tools start cutting it at 24000"
  elif [ "$bytes" -gt 8192 ] || [ "$lines" -gt 150 ]; then
    warn "AGENTS.md is $lines lines, $bytes bytes; move detail into docs/ or a skill"
  fi

  # The kit table and Claude Code's settings agree.
  for kit in code-kit design-kit playbook-kit; do
    row="$(grep -E "^\|.*\`$kit\`.*\|" AGENTS.md | head -n 1)"
    used="$(printf '%s' "$row" | awk -F'|' '{ gsub(/[ \t]/, "", $4); print tolower($4) }')"
    enabled=no
    grep -qE "\"$kit@tansuasici\"[[:space:]]*:[[:space:]]*true" .claude/settings.json 2>/dev/null && enabled=yes
    [ "$claude" = yes ] || enabled="$used" # nothing to agree with
    case "$used" in
      yes) [ "$enabled" = yes ] || fail "$kit is 'yes' in AGENTS.md but not enabled in .claude/settings.json"
        missing="$(missing_skills "$(kit_record "$kit")")"
        if [ -n "$missing" ]; then
          warn "$kit is missing skills: $missing; docs/agents/kits.md says how to install them"
        else
          kit_installed "$kit" || warn "$kit is 'yes' but isn't installed here; docs/agents/kits.md says how"
        fi ;;
      no) [ "$enabled" = no ] || fail "$kit is 'no' in AGENTS.md but enabled in .claude/settings.json" ;;
      *'{{fill'*) ;; # already reported as a placeholder
      *) fail "AGENTS.md doesn't say yes or no for $kit" ;;
    esac
  done
fi

# Declared MCP servers are documented.
if [ -f .mcp.json ] && [ -f AGENTS.md ] && command -v python3 >/dev/null 2>&1; then
  if names="$(python3 -I -c 'import json; print("\n".join(json.load(open(".mcp.json")).get("mcpServers", {})))' 2>/dev/null)"; then
    while read -r name; do
      [ -z "$name" ] || grep -qF -- "$name" AGENTS.md || fail "MCP server '$name' is in .mcp.json but not in AGENTS.md"
    done <<< "$names"
  else
    fail ".mcp.json isn't valid JSON"
  fi
fi

# Merging a settings file mustn't lose what the project had, or allow more. Values
# are shown only for permissions and hooks, because others can hold secrets.
compare_settings() { # compare_settings FILE
  python3 -I - "$1" <<'PY'
import json, subprocess, sys
name = sys.argv[1]
SHOWN = ("permissions", "sandbox", "hooks", "tools", "security", "approval_policy")
def parse(text):
    if not name.endswith(".toml"):
        return json.loads(text)
    import tomllib
    return tomllib.loads(text)
def settings(value, path=()):
    if isinstance(value, (dict, list)) and value:
        pairs = value.items() if isinstance(value, dict) else ((None, v) for v in value)
        return set().union(*(settings(v, path + ((k,) if k is not None else ())) for k, v in pairs))
    return {(path, json.dumps(value, ensure_ascii=False, default=str))}
UPDATES = [json.dumps(v) for v in ("startup", "command", 15, 'bash "$CLAUDE_PROJECT_DIR/.agents/updates.sh"')]
def expected(path, value):  # what setup itself adds
    if path[0] == "mcpServers" or path[0] == "mcp_servers":
        return path[-1] != "trust"
    if path[:2] == ("hooks", "SessionStart"):
        return value in UPDATES
    return (path[:2] == ("context", "fileName") or path[:2] == ("extraKnownMarketplaces", "tansuasici")
            or path[0] == "enabledPlugins" and path[-1].endswith("@tansuasici"))
def text(found):
    items = sorted({".".join(p) + (" " + v[:100] if p[0].startswith(SHOWN) else "") for p, v in found})
    return "; ".join(items[:10]) + (f"; and {len(items) - 10} more" if len(items) > 10 else "")
old = subprocess.run(["git", "show", "HEAD:./" + name], capture_output=True, check=True).stdout.decode()
old = settings(parse(old))
new = settings(parse(open(name, encoding="utf-8").read()))
lost = {s for s in old - new if s[0]}
added = {s for s in new - old if s[0] and not expected(*s)}
if lost:
    print("lost or changed since the last commit: " + text(lost))
if added:
    print("added since the last commit: " + text(added))
PY
}
for f in .claude/settings.json .gemini/settings.json .codex/config.toml; do
  git diff --quiet HEAD -- "$f" 2>/dev/null
  [ $? = 1 ] || continue # the same, new, or not in git
  if [ ! -f "$f" ]; then
    warn "$f was in the last commit and is gone"
  elif found="$(compare_settings "$f" 2>/dev/null)"; then
    while read -r line; do
      [ -z "$line" ] || warn "$f: $line"
    done <<< "$found"
  else
    warn "$f changed since the last commit and couldn't be compared; check that no permission was lost or added"
  fi
done

# Vendor advice and project rules age.
days_since() { # days_since YYYY-MM-DD
  local day
  day="$(date -j -f %Y-%m-%d "$1" +%s 2>/dev/null || date -d "$1" +%s 2>/dev/null)" || return 1
  echo $((($(date +%s) - day) / 86400))
}
for f in docs/agents/*.md; do
  [ -f "$f" ] || continue
  day="$(sed -n 's/^Snapshot: \([0-9-]*\)$/\1/p' "$f" | head -n 1)"
  [ -n "$day" ] && age="$(days_since "$day")" || continue
  [ "$age" -le 90 ] || warn "$f is $age days old; update it from AgenticBoilerplate"
done
if [ -f .agents/rules-checked ]; then
  if age="$(days_since "$(head -n 1 .agents/rules-checked)")"; then
    [ "$age" -le 90 ] || warn "the rules were last compared with the code $age days ago; run the refresh-rules skill"
  else
    fail ".agents/rules-checked doesn't hold a YYYY-MM-DD date"
  fi
elif ! grep -q 'NOT ADAPTED YET' AGENTS.md 2>/dev/null; then
  warn "no record of when the rules were last compared with the code; run the refresh-rules skill"
fi

if [ "$FAILS" -gt 0 ]; then
  printf '\n%s problem(s) left.\n' "$FAILS"
  exit 1
fi
echo "Agent setup is complete."
