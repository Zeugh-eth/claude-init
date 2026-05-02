#!/usr/bin/env bash
# claude-init — bootstrap a project with the canonical scaffold.
#
# Usage:
#   claude-init <project-name> [--lang LANG] [--loop] [--devcontainer]
#   claude-init . [--lang LANG] [--loop] [--devcontainer]   # in-place
#   claude-init . --upgrade                                  # merge missing pieces into existing project
#
# Idempotent. Without --upgrade, existing files are skipped untouched.
# With --upgrade: .gitignore, Makefile, CLAUDE.md are merged (append-only,
# under markers so re-runs are safe). All other existing files still skipped.
#
# Output is structured: [CREATED]/[SKIPPED]/[MERGED]/[INFO] lines, then a
# summary block, then a next-steps block. Designed to be piped through agents
# without parsing.

set -euo pipefail

TEMPLATES="${CLAUDE_INIT_TEMPLATES:-$HOME/.claude/templates}"
BASE="$TEMPLATES/project-base"
OVERLAYS="$TEMPLATES/overlays"

if [[ ! -d "$BASE" ]]; then
  echo "[ERROR] template missing at $BASE" >&2
  exit 1
fi

NAME=""
LANG_OVERLAY=""
WANT_LOOP=0
WANT_DEVCONTAINER=0
UPGRADE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang)         LANG_OVERLAY="$2"; shift 2 ;;
    --lang=*)       LANG_OVERLAY="${1#*=}"; shift ;;
    --loop)         WANT_LOOP=1; shift ;;
    --devcontainer) WANT_DEVCONTAINER=1; shift ;;
    --upgrade)      UPGRADE=1; shift ;;
    -h|--help)
      sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    -*)
      echo "[ERROR] unknown flag: $1" >&2; exit 2 ;;
    *)
      [[ -z "$NAME" ]] || { echo "[ERROR] only one project name allowed" >&2; exit 2; }
      NAME="$1"; shift ;;
  esac
done

[[ -n "$NAME" ]] || { echo "[ERROR] project name required (use '.' for current dir)" >&2; exit 2; }

if [[ "$NAME" == "." ]]; then
  TARGET="$PWD"
  NAME="$(basename "$PWD")"
elif [[ "$NAME" == /* ]]; then
  TARGET="$NAME"
  NAME="$(basename "$TARGET")"
  mkdir -p "$TARGET"
else
  TARGET="$PWD/$NAME"
  mkdir -p "$TARGET"
fi

# --- already-bootstrapped detection ---------------------------------------------
if [[ -f "$TARGET/.claude/memory/decisions.md" && -f "$TARGET/scripts/verify.sh" && $UPGRADE -eq 0 ]]; then
  echo "[INFO] $TARGET already bootstrapped (.claude/memory/ + scripts/verify.sh present)"
  echo "[HINT] re-run with --upgrade to top up missing files and merge new defaults"
  exit 0
fi

echo "[INFO] target=$TARGET name=$NAME upgrade=$UPGRADE"

# --- tracking -------------------------------------------------------------------
CREATED=(); SKIPPED=(); MERGED=()

created() { CREATED+=("$1"); echo "[CREATED] $1"; }
skipped() { SKIPPED+=("$1"); echo "[SKIPPED] $1${2:+ — $2}"; }
merged()  { MERGED+=("$1");  echo "[MERGED]  $1${2:+ — $2}"; }

# --- merge helpers (only used in --upgrade mode) --------------------------------
merge_gitignore() {
  local src="$1" out="$2"
  local marker="# --- claude-init managed ---"
  local tmp added=0
  tmp=$(mktemp)
  while IFS= read -r line; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue
    grep -qxF "$line" "$out" || { echo "$line" >> "$tmp"; added=$((added+1)); }
  done < "$src"
  if [[ $added -eq 0 ]]; then
    skipped ".gitignore" "all entries present"
  else
    grep -qF "$marker" "$out" || printf '\n%s\n' "$marker" >> "$out"
    cat "$tmp" >> "$out"
    merged ".gitignore" "+$added lines"
  fi
  rm -f "$tmp"
}

merge_makefile() {
  local src="$1" out="$2"
  local marker="### claude-init targets ###"
  local missing=()
  local target
  for target in verify bootstrap fmt lint test security clean; do
    grep -qE "^${target}:" "$out" || missing+=("$target")
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    skipped "Makefile" "all canonical targets present"
    return
  fi
  grep -qF "$marker" "$out" || printf '\n%s\n' "$marker" >> "$out"
  for target in "${missing[@]}"; do
    awk -v t="^${target}:" '
      $0 ~ t {found=1}
      found && /^[a-zA-Z_][a-zA-Z0-9_-]*:/ && !/'"^${target}:"'/ {exit}
      found {print}
    ' "$src" >> "$out"
  done
  merged "Makefile" "+${#missing[@]} target(s): ${missing[*]}"
}

merge_claude_md() {
  local out="$1"
  local marker="<!-- claude-init:lessons-global -->"
  if grep -qF "$marker" "$out"; then
    skipped "CLAUDE.md" "lessons-global section already present"
    return
  fi
  cat >> "$out" <<'EOF'

<!-- claude-init:lessons-global -->
## Cross-project lessons (added by claude-init)

Read `~/.claude/memory/lessons-global.md` at the start of any non-trivial task.
Project-specific lessons live in this repo's `LESSONS.md`. Promote generally-
applicable ones upward when you find them.
EOF
  merged "CLAUDE.md" "+lessons-global section"
}

# --- copy with skip / merge ------------------------------------------------------
copy_tree() {
  local src="$1" dst="$2" rel out
  while IFS= read -r f; do
    rel="${f#./}"
    out="$dst/$rel"
    if [[ -e "$out" ]]; then
      if [[ $UPGRADE -eq 1 ]]; then
        case "$rel" in
          .gitignore)  merge_gitignore "$src/$rel" "$out" ;;
          Makefile)    merge_makefile  "$src/$rel" "$out" ;;
          CLAUDE.md)   merge_claude_md "$out" ;;
          *)           skipped "$rel" "exists" ;;
        esac
      else
        skipped "$rel" "exists"
      fi
    else
      mkdir -p "$(dirname "$out")"
      cp "$src/$rel" "$out"
      created "$rel"
    fi
  done < <(cd "$src" && find . -type f -print)
}

# --- run the copies --------------------------------------------------------------
copy_tree "$BASE" "$TARGET"

if [[ -n "$LANG_OVERLAY" ]]; then
  if [[ -d "$OVERLAYS/$LANG_OVERLAY" ]]; then
    echo "[INFO] applying overlay: $LANG_OVERLAY"
    copy_tree "$OVERLAYS/$LANG_OVERLAY" "$TARGET"
  else
    echo "[WARN] overlay '$LANG_OVERLAY' not found at $OVERLAYS/$LANG_OVERLAY"
  fi
fi

if [[ $WANT_LOOP -eq 1 && -d "$OVERLAYS/loop" ]]; then
  echo "[INFO] applying overlay: loop"
  mkdir -p "$TARGET/loop"
  copy_tree "$OVERLAYS/loop" "$TARGET/loop"
fi

if [[ $WANT_DEVCONTAINER -eq 1 && -d "$OVERLAYS/devcontainer" ]]; then
  echo "[INFO] applying overlay: devcontainer"
  copy_tree "$OVERLAYS/devcontainer" "$TARGET"
fi

# --- name + date substitutions (only on files we just created) -------------------
sed_inplace() {
  if [[ "$(uname)" == "Darwin" ]]; then sed -i '' "$@"; else sed -i "$@"; fi
}
TODAY="$(date +%Y-%m-%d)"
for rel in "${CREATED[@]:-}"; do
  [[ -z "$rel" ]] && continue
  f="$TARGET/$rel"
  [[ -f "$f" ]] || continue
  case "$rel" in
    README.md|pyproject.toml|.devcontainer/devcontainer.json|docs/adr/0001-record-architecture-decisions.md)
      sed_inplace "s|__PROJECT_NAME__|$NAME|g" "$f" ;;
  esac
  if [[ "$rel" == "docs/adr/0001-record-architecture-decisions.md" ]]; then
    sed_inplace "s|__TODAY__|$TODAY|g" "$f"
  fi
done

# --- script perms ---------------------------------------------------------------
chmod +x "$TARGET/scripts/"*.sh 2>/dev/null || true

# --- direnv --------------------------------------------------------------------
if command -v direnv >/dev/null 2>&1; then
  ( cd "$TARGET" && direnv allow . 2>/dev/null || true )
else
  echo "[INFO] direnv not installed — .envrc inert until you install it (brew install direnv)"
fi

# --- git -----------------------------------------------------------------------
if [[ ! -d "$TARGET/.git" ]]; then
  ( cd "$TARGET" && git init -q -b main && git add -A && git commit -q -m "chore: bootstrap project scaffold via claude-init" || true )
  echo "[INFO] git initialized + initial commit"
else
  echo "[INFO] .git exists — skipping git init"
fi

# --- summary -------------------------------------------------------------------
echo
echo "=== SUMMARY ==="
echo "  created: ${#CREATED[@]}"
echo "  skipped: ${#SKIPPED[@]}"
echo "  merged:  ${#MERGED[@]}"

# --- next steps (tool-aware) ---------------------------------------------------
NEXT=()
NEXT+=("cd $TARGET")

# only suggest `make bootstrap` if at least one tool it would invoke is present
if command -v pre-commit >/dev/null 2>&1 \
   || ( [[ -f "$TARGET/pyproject.toml" ]] && command -v uv     >/dev/null 2>&1 ) \
   || ( [[ -f "$TARGET/package.json"   ]] && command -v npm    >/dev/null 2>&1 ) \
   || ( [[ -f "$TARGET/Cargo.toml"     ]] && command -v cargo  >/dev/null 2>&1 ); then
  NEXT+=("make bootstrap   # install hooks + sync deps")
else
  NEXT+=("# (no language toolchain installed — install pre-commit/uv/npm/cargo before 'make bootstrap')")
fi
NEXT+=("make verify      # run the gate")

echo
echo "next steps:"
for line in "${NEXT[@]}"; do echo "  $line"; done

# --- final hints (only when relevant) ------------------------------------------
HINTS=()
[[ -f "$TARGET/docs/SECURITY.md" ]] && grep -q "security@example.com" "$TARGET/docs/SECURITY.md" 2>/dev/null \
  && HINTS+=("update docs/SECURITY.md disclosure email")
[[ -f "$TARGET/.github/dependabot.yml" ]] && grep -q "Uncomment for the language" "$TARGET/.github/dependabot.yml" 2>/dev/null \
  && HINTS+=("flip Dependabot ecosystems on for the languages you actually use")

if [[ ${#HINTS[@]} -gt 0 ]]; then
  echo
  echo "manual touch-ups:"
  for h in "${HINTS[@]}"; do echo "  - $h"; done
fi
