#!/usr/bin/env bash
# bootstrap.sh — first-time setup. Idempotent. Safe to re-run.
# Installs hooks and tools if missing; does not overwrite anything.

set -euo pipefail

have() { command -v "$1" >/dev/null 2>&1; }

if have pre-commit; then
  pre-commit install --install-hooks >/dev/null && echo "✓ pre-commit hooks installed"
else
  echo "! pre-commit not installed — skipping. Install with: pipx install pre-commit"
fi

if [[ -f pyproject.toml ]] && have uv; then
  uv sync && echo "✓ uv synced"
fi

if [[ -f package.json ]] && have npm; then
  npm install --silent && echo "✓ npm installed"
fi

if [[ -f Cargo.toml ]] && have cargo; then
  cargo fetch --quiet && echo "✓ cargo fetched"
fi

echo "✓ bootstrap done — try: make verify"
