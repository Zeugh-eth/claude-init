# Security

## Reporting a vulnerability

Email **security@example.com** (replace) with:
- A description of the issue and its impact
- Steps to reproduce
- Affected versions

We aim to acknowledge within 72 hours and will coordinate disclosure.

## Scope

In scope: this repository's source code, configurations, and CI workflows.
Out of scope: third-party dependencies (report upstream), social engineering,
denial-of-service against shared infrastructure.

## Posture

- Secrets scanned on every commit (gitleaks via pre-commit + CI).
- Static analysis on every PR (semgrep, language linters).
- Weekly: dependency updates (Dependabot), security workflow.
- All commits signed where signing keys are configured.
