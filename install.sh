#!/usr/bin/env bash
# install.sh — wire this repo into ~/.claude/ via symlinks.
#
# After running, edits in this repo take effect immediately. To uninstall,
# run with --uninstall (removes our symlinks; does not touch other files).
#
# Idempotent. Re-run anytime; symlinks get refreshed without losing config.

set -euo pipefail

REPO="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
DRY=0
UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--dry-run) DRY=1; shift ;;
    --uninstall)  UNINSTALL=1; shift ;;
    -h|--help)
      sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "[ERROR] unknown flag: $1" >&2; exit 2 ;;
  esac
done

# Map of repo-path → ~/.claude/path
declare -a LINKS=(
  "$REPO/bin/claude-init.sh:$CLAUDE_HOME/scripts/claude-init.sh"
  "$REPO/skill:$CLAUDE_HOME/skills/claude-init"
  "$REPO/commands/init-project.md:$CLAUDE_HOME/commands/init-project.md"
  "$REPO/memory/lessons-global.md:$CLAUDE_HOME/memory/lessons-global.md"
  "$REPO/templates/project-base:$CLAUDE_HOME/templates/project-base"
  "$REPO/templates/overlays:$CLAUDE_HOME/templates/overlays"
)

run() { [[ $DRY -eq 1 ]] && echo "  [dry] $*" || eval "$@"; }

if [[ $UNINSTALL -eq 1 ]]; then
  echo "[UNINSTALL] removing symlinks (preserving anything that isn't a symlink to this repo)"
  for pair in "${LINKS[@]}"; do
    src="${pair%%:*}"; dst="${pair##*:}"
    if [[ -L "$dst" ]]; then
      target="$(readlink "$dst")"
      if [[ "$target" == "$src" ]]; then
        run "rm \"$dst\""
        echo "  - removed $dst"
      else
        echo "  · skip $dst (symlink points elsewhere: $target)"
      fi
    elif [[ -e "$dst" ]]; then
      echo "  · skip $dst (not a symlink — leaving alone)"
    fi
  done
  exit 0
fi

echo "[INSTALL] linking $REPO into $CLAUDE_HOME"
for pair in "${LINKS[@]}"; do
  src="${pair%%:*}"; dst="${pair##*:}"

  if [[ ! -e "$src" ]]; then
    echo "  ! source missing: $src" >&2
    continue
  fi

  parent="$(dirname "$dst")"
  [[ -d "$parent" ]] || run "mkdir -p \"$parent\""

  if [[ -L "$dst" ]]; then
    cur="$(readlink "$dst")"
    if [[ "$cur" == "$src" ]]; then
      echo "  · ok $dst -> $src"
      continue
    fi
    run "rm \"$dst\""
  elif [[ -e "$dst" ]]; then
    # If existing content is byte-identical to the repo source, no backup —
    # just remove (covers the initial-install case where we already copied
    # files into the repo). Otherwise, back it up so user data isn't lost.
    if diff -rq "$dst" "$src" >/dev/null 2>&1; then
      run "rm -rf \"$dst\""
      echo "  · removed existing $dst (identical to repo source — no backup needed)"
    else
      backup="${dst}.pre-claude-init.$(date +%s)"
      run "mv \"$dst\" \"$backup\""
      echo "  · backed up existing $dst -> $backup"
    fi
  fi

  run "ln -s \"$src\" \"$dst\""
  echo "  + linked $dst -> $src"
done

echo
echo "✓ done. Verify with:  ls -la $CLAUDE_HOME/skills/claude-init"
echo "  Update later with:  (cd $REPO && git pull) && $REPO/install.sh"
