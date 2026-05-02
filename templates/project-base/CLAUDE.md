# CLAUDE.md

> Repo-local instructions for Claude Code. Read this first when opening this project.

## What this project is

(One paragraph. Replace before merging.)

## How we work

- **Verification gate:** `make verify` (or `scripts/verify.sh`). It must pass before
  declaring work complete. Same gate runs in CI.
- **Decisions:** light → `.claude/memory/decisions.md` · heavy → `docs/adr/`.
- **Lessons:** project-specific lessons go in `LESSONS.md`. Generally-applicable
  lessons should be promoted to `~/.claude/memory/lessons-global.md`.

## Cross-project lessons

Read `~/.claude/memory/lessons-global.md` at the start of any non-trivial task.
It contains lessons from other projects that apply broadly.

## Skills to reach for

| When | Skill |
| --- | --- |
| Code review on a PR / branch | `differential-review` |
| Static analysis | `static-analysis:semgrep`, `static-analysis:codeql` |
| Spot dangerous defaults | `insecure-defaults`, `sharp-edges` |
| Hunt similar bugs across the repo | `variant-analysis` |
| Multi-step plan | `superpowers:writing-plans` |
| Bug / test failure | `superpowers:systematic-debugging` |
| Implementing a feature | `superpowers:test-driven-development` |
| Need a diagram | `diagram-generator` (D2 → SVG) |
| Iterate-until-green | `loop-it` (if `loop/` exists) |

## Don't

- Don't commit `.env` or files matching `*.key`, `*.pem`.
- Don't bypass `make verify` (no `--no-verify` on commits).
- Don't add abstractions for hypothetical future requirements.

## Sub-agents and slash commands

Project-local agents live in `.claude/agents/`; slash commands in `.claude/commands/`.
Add them as the project's domain demands.
