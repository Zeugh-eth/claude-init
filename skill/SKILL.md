---
name: claude-init
description: Bootstrap a project with the canonical scaffold (git, docs, ADRs, CI, pre-commit, .claude/, memory wiring) or upgrade an existing project to the same baseline. Use when the user wants to "set up a new project", "scaffold X", "init a repo with security/quality defaults", or "add CI/pre-commit/CLAUDE.md to an existing folder". Runs `~/.claude/scripts/claude-init.sh` — idempotent, never overwrites, supports merge-mode (`--upgrade`) for repos with existing config.
---

# claude-init

Bootstraps any project with a security- and quality-by-default scaffold:
git, `.gitignore`/`.gitattributes`, pre-commit (gitleaks + lint), `Makefile`
with a `verify` gate, `docs/` (ARCHITECTURE/SECURITY/ADRs), `.github/workflows/`
(CI + weekly security + Dependabot), `.claude/{settings,agents,commands,memory}/`,
`CLAUDE.md` wired to global lessons, `LESSONS.md`, `CHANGELOG.md`, `README.md`.

Optional overlays: `--lang python` (uv + ruff + ty + pytest), `--loop` (loop-it
config), `--devcontainer`.

## Decision tree

```
Is the target directory a git repo or has any of {Makefile, CLAUDE.md, pyproject.toml, .github/}?
├─ NO  →  greenfield
│         claude-init <name>           # creates <name>/ in cwd
│         claude-init .                # in current empty dir
│         add --lang <X> if the user named a language
│
└─ YES →  has the user signaled they want our scaffold added on top?
          ├─ YES  →  claude-init . --upgrade [--lang <X>]
          │          merges .gitignore, Makefile, CLAUDE.md (under markers,
          │          append-only); skips everything else.
          │
          └─ NO   →  ASK FIRST. The user might just want a different repo to
                     bootstrap, not this one to be touched.
```

The script auto-detects "already bootstrapped" (`.claude/memory/decisions.md` +
`scripts/verify.sh` both present) and short-circuits with a hint to use
`--upgrade`. Trust this — don't try to detect bootstrapped-ness yourself.

## Pre-flight (before invoking)

Ask only what's missing — none of these if the user gave a one-liner like
"set up a new Python project called widgetron":

1. **Project name** — required. Use `.` only if the user said "this folder" or "in place".
2. **Language** — `python | node | rust | go`. Skip if the user didn't name one;
   the base scaffold is language-agnostic and an overlay can be added later
   with `claude-init . --upgrade --lang X`.
3. **Opt-in flags** — `--loop` (only if the user mentioned ralph-loop / iterate-until-green)
   or `--devcontainer` (only if user mentioned containers / reproducible env).
4. **License / security email** — DO NOT ask. The scaffold ships with placeholders;
   surface them as post-flight touch-ups.

## Invocation

```
~/.claude/scripts/claude-init.sh <args>
```

or via the slash command: `/init-project <args>`.

**Pass output through unchanged.** The script emits `[CREATED]/[SKIPPED]/[MERGED]/[INFO]`
lines, then `=== SUMMARY ===`, then `next steps:`, then optional `manual touch-ups:`.
Don't summarize, don't re-format, don't re-derive next steps. The script already
suppresses suggestions for tools that aren't installed.

## Post-flight

- If the script printed `[INFO] ... already bootstrapped`, ask the user whether
  to re-run with `--upgrade`. Do not auto-add it.
- If `manual touch-ups:` appeared, surface them as a checklist.
- **Never** auto-run `make bootstrap` or `make verify`. Both install/execute
  things; the user decides when.

## When NOT to use

- The user wants to add a single specific file (e.g. "give me a `.gitignore`"). Use Write directly.
- The user asked for a CI workflow tailored to their project. Write a custom workflow; don't run claude-init for one file.
- The user explicitly said "no scaffold" or "minimal setup".

## Layout reference

- Script: `~/.claude/scripts/claude-init.sh`
- Templates: `~/.claude/templates/{project-base, overlays/{python,loop,devcontainer}}`
- Slash command: `~/.claude/commands/init-project.md`
- Memory ref: `~/.claude/memory/bootstrapper.md` (more detail on internals)
- Cross-project lessons file the scaffold points at: `~/.claude/memory/lessons-global.md`

To add a new language overlay: drop files into `~/.claude/templates/overlays/<lang>/`.
The script picks them up automatically when invoked with `--lang <lang>`.
