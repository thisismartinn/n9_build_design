#!/usr/bin/env bash
# install.sh — install the n9_build_design skills for OpenCode / Claude Code / other agents.
#
#   ./install.sh                 # global OpenCode: ~/.config/opencode/skills/
#   ./install.sh --global        # same
#   ./install.sh --project DIR   # DIR/.opencode/skills/
#   ./install.sh --claude        # ~/.claude/skills/
#   ./install.sh --agents        # ~/.agents/skills/
#   options: --force (overwrite existing), --dry-run, --list, -h|--help
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/.opencode/skills"
SKILLS="n9-build n9-design"
MODE="global" DEST="" FORCE=0 DRY=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [MODE] [options]

Modes (default: --global):
  --global          install to ~/.config/opencode/skills/ (or $XDG_CONFIG_HOME/opencode/skills)
  --project DIR     install to DIR/.opencode/skills/
  --claude          install to ~/.claude/skills/
  --agents          install to ~/.agents/skills/

Options:
  --force           overwrite existing skill directories
  --dry-run         print what would happen, copy nothing
  --list            list the bundled skills and exit
  -h, --help        show this help

Environment: OPENCODE_SKILLS_DIR overrides the global OpenCode destination.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --global) MODE="global"; shift ;;
    --project)
      [ $# -ge 2 ] || { echo "error: --project needs a directory" >&2; exit 2; }
      MODE="project"; DEST="$2"; shift 2 ;;
    --claude) MODE="claude"; shift ;;
    --agents) MODE="agents"; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --list) printf '%s\n' $SKILLS; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown argument: $1 (try --help)" >&2; exit 2 ;;
  esac
done

case "$MODE" in
  global)  TARGET="${OPENCODE_SKILLS_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills}" ;;
  claude)  TARGET="$HOME/.claude/skills" ;;
  agents)  TARGET="$HOME/.agents/skills" ;;
  project)
    [ -n "$DEST" ] || { echo "error: --project needs a directory" >&2; exit 2; }
    mkdir -p "$DEST"
    TARGET="$(cd "$DEST" && pwd)/.opencode/skills" ;;
esac

echo "n9_build_design installer"
echo "  source: $SRC_DIR"
echo "  target: $TARGET"
echo

[ -d "$SRC_DIR" ] || { echo "error: skills source dir not found: $SRC_DIR" >&2; exit 1; }

for s in $SKILLS; do
  [ -f "$SRC_DIR/$s/SKILL.md" ] || { echo "error: missing $SRC_DIR/$s/SKILL.md" >&2; exit 1; }
  if [ "$DRY" = "1" ]; then
    echo "would install $s -> $TARGET/$s"
    continue
  fi
  mkdir -p "$TARGET"
  if [ -e "$TARGET/$s" ] && [ "$FORCE" != "1" ]; then
    echo "skip  $s (already exists; use --force to overwrite)"
    continue
  fi
  rm -rf "$TARGET/$s"
  cp -R "$SRC_DIR/$s" "$TARGET/$s"
  echo "ok    $s -> $TARGET/$s"
done

echo
if [ "$DRY" = "1" ]; then
  echo "Dry run — nothing was copied."
else
  echo "Done. OpenCode discovers skills in $TARGET automatically; in a session mention"
  echo "@n9-build or @n9-design, or simply describe the task."
fi
