---
description: Bootstrap a project with the canonical scaffold (git, docs, ADRs, CI, pre-commit, .claude/, memory wiring). Idempotent. Use --upgrade on an existing repo to merge missing pieces without overwriting.
argument-hint: "<name|.> [--lang python|node|rust|go] [--loop] [--devcontainer] [--upgrade]"
---

Run `~/.claude/scripts/claude-init.sh $ARGUMENTS` and pass its output through unchanged. The script's structured output ([CREATED]/[SKIPPED]/[MERGED]/[INFO] lines, `=== SUMMARY ===`, `next steps:`) is already the user-facing report — do not rewrite or summarize it further.

If `$ARGUMENTS` is empty, ask for a project name. Suggest `.` if the current directory looks like a fresh project.

If the script prints `[INFO] ... already bootstrapped`, ask whether to re-run with `--upgrade` to merge missing pieces. Do not auto-add `--upgrade`.

Do NOT run `make bootstrap` automatically. The user decides when to install hooks/binaries.
