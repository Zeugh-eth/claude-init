# Cross-project lessons

> Lessons that apply broadly across projects. Read this at the start of any
> non-trivial task. Project-specific lessons live in each project's `LESSONS.md`.

Promote here when a project-local lesson turns out to be generally true.

## Format

```
## YYYY-MM-DD — short title
**Lesson:** the rule.
**Why:** the reason / incident behind it.
**How to apply:** when this rule kicks in.
```

---

## 2026-05-01 — Verify is the gate, not the linter

**Lesson:** `make verify` (or `scripts/verify.sh`) is the single source of truth for "is this green?". CI, pre-commit, loop-it, and human verification all call the same script.
**Why:** When CI and local checks diverge, you get false greens — work passes locally but fails in CI, and people stop trusting either.
**How to apply:** Whenever a new check appears (a new linter, type-checker, security scan), wire it into `verify.sh` first, then optionally surface it as its own Make target. Never leave a check that runs only in CI.
