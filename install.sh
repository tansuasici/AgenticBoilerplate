#!/usr/bin/env bash
#
# install.sh: add AgenticBoilerplate to a project
#
#   bash install.sh [TARGET_DIR] [--no-claude] [--dry-run]
#   bash install.sh [TARGET_DIR] --update [--with-claude] [--dry-run]
#   bash install.sh --version
#
# Installing never overwrites a file. Where the project already has one, the
# template goes to .agents/incoming/ for the adapt-boilerplate skill to merge.
#
#   --update    Replace only the files projects don't edit: docs/agents/, the
#               adapt-boilerplate, refresh-rules and agent-structure skills,
#               and check.sh and updates.sh in .agents/. One that the project
#               changed or wrote itself stays, and the new version goes to
#               .agents/incoming/. Stops if any has uncommitted changes.
#   --no-claude Leave out the files only Claude Code reads: CLAUDE.md,
#               .claude/settings.json and the links in .claude/skills/. Updates
#               leave them out too.
#   --with-claude
#               With --update, add the files that --no-claude left out
#   --dry-run   Say what would happen and change nothing
#   --version   Print this copy's version
#
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="$PWD"
VERSION="$(cut -d' ' -f1 "$SRC/VERSION")"
STAMP=.agents/boilerplate-version # the version a project has
NO_CLAUDE=.agents/no-claude # there if the project leaves out Claude Code's files
DRYRUN=0
UPDATE=0
CLAUDE= # or no, or add
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRYRUN=1 ;;
    --update) UPDATE=1 ;;
    --no-claude) CLAUDE=no ;;
    --with-claude) CLAUDE=add ;;
    --version)
      echo "$VERSION"
      exit 0
      ;;
    -h | --help)
      sed -n '3,24p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    -*)
      echo "install: unknown option $1" >&2
      exit 2
      ;;
    *) TARGET="$1" ;;
  esac
  shift
done

case "$UPDATE$CLAUDE" in
  1no) echo "install: --no-claude is for a new install; it can't be used with --update" >&2; exit 2 ;;
  0add) echo "install: --with-claude needs --update" >&2; exit 2 ;;
esac
[ -d "$TARGET" ] || { echo "install: no such folder: $TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"
[ "$SRC" != "$TARGET" ] || { echo "install: run this from, or point it at, another project" >&2; exit 2; }

# Replaced by --update, unless the project has its own version.
MANAGED="docs/agents/claude.md docs/agents/codex.md docs/agents/gemini.md
docs/agents/other-models.md docs/agents/kits.md docs/agents/mcp.md
.agents/skills/adapt-boilerplate/SKILL.md .agents/skills/refresh-rules/SKILL.md
.agents/skills/agent-structure/SKILL.md
.agents/check.sh .agents/updates.sh"
# Filled in or merged by the project.
OWNED="AGENTS.md CLAUDE.md GEMINI.md .gemini/settings.json .claude/settings.json
docs/PRODUCT.md docs/DEVELOPMENT.md docs/DESIGN.md docs/SECURITY.md .agents/skills/verify/SKILL.md"
# The part of OWNED that only Claude Code reads. docs/agents/claude.md isn't here:
# it is for Claude models, which other tools run too.
CLAUDE_ONLY="CLAUDE.md .claude/settings.json"

exists() { [ -e "$1" ] || [ -L "$1" ]; }
copy() { # copy REL DEST_REL
  [ "$DRYRUN" = 1 ] && return 0
  mkdir -p "$(dirname "$TARGET/$2")"
  cp "$SRC/$1" "$TARGET/$2"
}

OLD_CHECK=scripts/check.sh # where check.sh was up to 0.1.4

# Is FILE a released version of REL? Then the project didn't change it.
ours() { # ours FILE REL
  grep -qxF "$(tr -d '\r' < "$1" | cksum) $2" "$SRC/shared-files.sums"
}

stamp() {
  [ "$DRYRUN" = 1 ] && return 0
  mkdir -p "$TARGET/.agents"
  echo "$VERSION" > "$TARGET/$STAMP"
}

# Copy a file the project fills in, or leave it for merging if there is one.
add_owned() { # add_owned REL
  if exists "$TARGET/$1"; then
    if cmp -s "$SRC/$1" "$TARGET/$1"; then return 0; fi
    copy "$1" ".agents/incoming/$1"
    echo "  kept     $1 (template is in .agents/incoming/)"
    waiting=1
  else
    copy "$1" "$1"
    echo "  added    $1"
  fi
}

# Claude Code reads skills only from .claude/skills.
link_skills() {
  local s link
  [ "$CLAUDE" != no ] || return 0
  for s in adapt-boilerplate refresh-rules agent-structure verify; do
    link=".claude/skills/$s"
    if exists "$TARGET/$link"; then
      # A copy, from a system without symlinks, has to follow the shared skill.
      if [ "$UPDATE" = 1 ] && [ "$s" != verify ] && [ ! -L "$TARGET/$link" ] &&
        ! cmp -s "$SRC/.agents/skills/$s/SKILL.md" "$TARGET/$link/SKILL.md"; then
        if [ -f "$TARGET/$link/SKILL.md" ] && ! ours "$TARGET/$link/SKILL.md" ".agents/skills/$s/SKILL.md"; then
          echo "  kept     $link (this project's own version)"
          continue
        fi
        copy ".agents/skills/$s/SKILL.md" "$link/SKILL.md"
        echo "  updated  $link"
        changed=1
      fi
      continue
    fi
    if [ "$DRYRUN" = 0 ]; then
      mkdir -p "$TARGET/.claude/skills"
      ln -s "../../.agents/skills/$s" "$TARGET/$link" 2>/dev/null ||
        cp -R "$TARGET/.agents/skills/$s" "$TARGET/$link"
    fi
    echo "  linked   $link"
  done
}

if [ "$UPDATE" = 1 ]; then
  [ -f "$TARGET/docs/agents/kits.md" ] || { echo "install: not installed here yet; run without --update" >&2; exit 2; }
  git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1 ||
    { echo "install: --update needs a git repository, so you can review and undo it" >&2; exit 2; }
  # shellcheck disable=SC2086 # a list of paths without spaces
  dirty="$(git -C "$TARGET" status --porcelain --ignored -- $MANAGED "$STAMP" "$NO_CLAUDE" "$OLD_CHECK" .agents/incoming \
    .claude/skills/adapt-boilerplate .claude/skills/refresh-rules .claude/skills/agent-structure)"
  if [ -n "$dirty" ]; then
    echo "install: commit these first; --update could replace them:" >&2
    echo "$dirty" >&2
    exit 2
  fi
  from="$(cat "$TARGET/$STAMP" 2>/dev/null || echo unknown)"
  changed=0
  waiting=0
  for f in $MANAGED; do
    cmp -s "$SRC/$f" "$TARGET/$f" && continue
    if exists "$TARGET/$f" && ! { [ -f "$TARGET/$f" ] && ours "$TARGET/$f" "$f"; }; then
      if [ "$from" = "$VERSION" ]; then # offered when this version arrived
        echo "  kept     $f (this project's own version)"
      else
        old=".agents/incoming/$f"
        if [ -f "$TARGET/$old" ] && ! ours "$TARGET/$old" "$f"; then
          echo "  replaced $old (your changes to it are in the git history)"
        fi
        copy "$f" ".agents/incoming/$f"
        echo "  kept     $f (the new version is in .agents/incoming/)"
        waiting=1
      fi
      continue
    fi
    copy "$f" "$f"
    echo "  updated  $f"
    changed=1
  done
  # The project's AGENTS.md may still name the old place, so leave a pointer there.
  if [ -f "$TARGET/$OLD_CHECK" ] && ours "$TARGET/$OLD_CHECK" "$OLD_CHECK"; then
    if [ "$DRYRUN" = 0 ]; then
      cat > "$TARGET/$OLD_CHECK" <<'EOF'
#!/usr/bin/env bash
# Moved to .agents/check.sh. Delete this file once nothing refers to it.
exec bash "$(dirname "$0")/../.agents/check.sh" "$@"
EOF
    fi
    echo "  updated  $OLD_CHECK (now runs .agents/check.sh)"
    changed=1
  fi
  if [ -f "$TARGET/$NO_CLAUDE" ]; then
    if [ "$CLAUDE" = add ]; then
      for f in $CLAUDE_ONLY; do add_owned "$f"; done
      [ "$DRYRUN" = 1 ] || rm "$TARGET/$NO_CLAUDE"
      changed=1
    else
      CLAUDE=no
    fi
  fi
  link_skills
  if [ "$from" != "$VERSION" ]; then
    stamp
    echo "AgenticBoilerplate $from -> $VERSION"
    echo "Read what changed, and any steps for your own files, in the changelog:"
    echo "  https://github.com/tansuasici/AgenticBoilerplate/blob/main/CHANGELOG.md"
  elif [ "$changed" = 0 ]; then
    echo "Already up to date ($VERSION)."
  fi
  if [ "$waiting" = 1 ]; then
    echo "This project changed the files marked \"kept\", or had its own. Merge what you want"
    echo "from .agents/incoming/, then delete that folder."
  fi
  exit 0
fi

if [ -f "$TARGET/docs/agents/kits.md" ]; then
  echo "install: AgenticBoilerplate is already here. Use --update to refresh its files." >&2
  exit 2
fi

echo "AgenticBoilerplate $VERSION -> $TARGET"
[ "$DRYRUN" = 0 ] || echo "(dry run, nothing will change)"
waiting=0
for f in $OWNED $MANAGED; do
  case "$CLAUDE: $CLAUDE_ONLY " in "no:"*" $f "*) continue ;; esac
  add_owned "$f"
done

stamp
if [ "$CLAUDE" = no ] && [ "$DRYRUN" = 0 ]; then
  echo "This project leaves out Claude Code's files. Updating with --with-claude adds them." > "$TARGET/$NO_CLAUDE"
fi

link_skills

[ "$DRYRUN" = 0 ] || exit 0
echo
[ "$waiting" = 0 ] || echo "Your existing files were not changed. The agent will merge the templates."
echo "Next: open any coding agent in the project and say:"
echo "  Follow .agents/skills/adapt-boilerplate/SKILL.md to set up this project."
