.PHONY: help bootstrap verify fmt lint test security clean

help:
	@echo "Targets:"
	@echo "  bootstrap  install hooks + sync deps (idempotent)"
	@echo "  verify     run the full local gate (fmt + lint + types + tests + security)"
	@echo "  fmt        auto-format"
	@echo "  lint       lint only"
	@echo "  test       tests only"
	@echo "  security   security checks only (gitleaks, semgrep, audits)"
	@echo "  clean      remove caches and build output"

bootstrap:
	@./scripts/bootstrap.sh

verify:
	@./scripts/verify.sh

fmt:
	@command -v uv >/dev/null && [ -f pyproject.toml ] && uv run ruff format . || true
	@command -v npm >/dev/null && [ -f package.json ] && npm run -s fmt 2>/dev/null || true
	@command -v cargo >/dev/null && [ -f Cargo.toml ] && cargo fmt --all || true

lint:
	@command -v uv >/dev/null && [ -f pyproject.toml ] && uv run ruff check . || true
	@command -v npm >/dev/null && [ -f package.json ] && npm run -s lint 2>/dev/null || true
	@command -v cargo >/dev/null && [ -f Cargo.toml ] && cargo clippy --all-targets -- -D warnings || true

test:
	@command -v uv >/dev/null && [ -f pyproject.toml ] && uv run pytest -q || true
	@command -v npm >/dev/null && [ -f package.json ] && npm test --silent || true
	@command -v cargo >/dev/null && [ -f Cargo.toml ] && cargo test --quiet || true

security:
	@command -v gitleaks >/dev/null && gitleaks detect --no-banner --redact || echo "! gitleaks not installed"
	@command -v semgrep  >/dev/null && semgrep --error --config=auto . || echo "! semgrep not installed"

clean:
	rm -rf .ruff_cache .mypy_cache .pytest_cache .ty_cache target dist build node_modules/.cache
