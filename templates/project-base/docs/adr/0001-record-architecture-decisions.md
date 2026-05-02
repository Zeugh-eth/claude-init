# 1. Record architecture decisions

Date: __TODAY__
Status: Accepted

## Context

We need a way to record the architectural decisions made on this project,
both for future maintainers and for our own future selves.

## Decision

We will use Architecture Decision Records (ADRs) as described by Michael Nygard.
Each ADR is a numbered Markdown file in `docs/adr/` with the structure:
**Context · Decision · Consequences**.

Light-weight choices live in `.claude/memory/decisions.md`. Promote a decision
to an ADR when it has architectural reach (affects more than one component,
shapes how others build on top, or would be expensive to reverse).

## Consequences

- Decisions are versioned with the code that implements them.
- Newcomers can read ADRs in order to understand "why is it this way?".
- Reversing a decision requires a new ADR — the old one is kept for history.
