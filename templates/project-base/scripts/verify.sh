#!/usr/bin/env bash
# verify.sh — single source of truth for "is this project green?"
# Exit 0 = green. CI, pre-commit, loop-it, and `make verify` all call this.
#
# Usage: scripts/verify.sh [--quiet]

set -euo pipefail

QUIET=0
[[ "${1:-}" == "--quiet" ]] && QUIET=1

step() { [[ $QUIET -eq 1 ]] || echo "▸ $*"; }
ok()   { [[ $QUIET -eq 1 ]] || echo "  ✓"; }
warn() { echo "  ! $*" >&2; }

have() { command -v "$1" >/dev/null 2>&1; }

# --- format / lint / type / test, gated on what's installed and what files exist ---

if [[ -f pyproject.toml ]] && have uv; then
  step "ruff format --check"
  uv run --quiet ruff format --check . && ok
  step "ruff check"
  uv run --quiet ruff check . && ok
  if have ty || uv run --quiet ty --version >/dev/null 2>&1; then
    step "ty (type check)"
    uv run --quiet ty check . && ok
  fi
  if [[ -d tests ]] || compgen -G "**/*test*.py" >/dev/null; then
    step "pytest"
    uv run --quiet pytest -q && ok
  fi
fi

if [[ -f package.json ]] && have npm; then
  if jq -e '.scripts.lint' package.json >/dev/null 2>&1; then
    step "npm run lint" && npm run -s lint && ok
  fi
  if jq -e '.scripts.typecheck' package.json >/dev/null 2>&1; then
    step "npm run typecheck" && npm run -s typecheck && ok
  fi
  if jq -e '.scripts.test' package.json >/dev/null 2>&1; then
    step "npm test" && npm test --silent && ok
  fi
fi

if [[ -f Cargo.toml ]] && have cargo; then
  step "cargo fmt --check" && cargo fmt --all -- --check && ok
  step "cargo clippy" && cargo clippy --all-targets -- -D warnings && ok
  step "cargo test" && cargo test --quiet && ok
fi

# --- security gates (only if tools are installed; CI runs the full set) ---

if have gitleaks; then
  step "gitleaks (staged)"
  gitleaks detect --staged --no-banner --redact && ok
fi

if have semgrep && [[ -d .semgrep || -f .semgrep.yml ]]; then
  step "semgrep" && semgrep --error --config=auto && ok
fi

[[ $QUIET -eq 1 ]] || echo "✓ verify passed"
