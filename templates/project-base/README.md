# __PROJECT_NAME__

> One sentence: what does this do, and for whom.

## Quick start

```sh
make bootstrap   # one-time: install hooks, sync deps
make verify      # run the gate
```

## Layout

- `src/` — source
- `tests/` — tests
- `scripts/` — local helpers (`verify.sh`, `bootstrap.sh`)
- `docs/` — `ARCHITECTURE.md`, `SECURITY.md`, `adr/` (decisions)
- `.claude/` — Claude Code instructions, project-local agents and commands

## Contributing

See `CLAUDE.md` for how we work. `make verify` must pass before opening a PR.
