# claude-init

One-command project bootstrapper for security- and quality-by-default repositories — wired for use with Claude Code (Skill + slash command + shell alias).

Drops a canonical scaffold into any directory:

- **Git**: `.gitignore`, `.gitattributes`, signed-commit-friendly init
- **Pre-commit**: gitleaks (secret scanning) + housekeeping hooks
- **CI**: GitHub Actions (`ci.yml` running `make verify`, weekly `security.yml` running semgrep + gitleaks, `dependabot.yml`)
- **Verification gate**: `scripts/verify.sh` + `Makefile` (`verify` / `bootstrap` / `fmt` / `lint` / `test` / `security` / `clean`) — same gate everywhere
- **Docs**: `ARCHITECTURE.md`, `SECURITY.md`, `docs/adr/` (Architecture Decision Records)
- **Memory & lessons**: `CLAUDE.md` referencing global lessons, `AGENTS.md`, `LESSONS.md`, `.claude/memory/decisions.md`, `CHANGELOG.md`
- **Claude Code wiring**: `.claude/settings.json` (Stop hook running `verify.sh --quiet`), `.claude/agents/`, `.claude/commands/`
- **Env**: `.editorconfig`, `.envrc` (direnv-ready), `.env.example`

Optional language overlays (`--lang`): Python (`pyproject.toml` with uv + ruff + ty + pytest). Add Node / Rust / Go by dropping files into `templates/overlays/<lang>/`.

Optional opt-ins: `--loop` (loop-it config), `--devcontainer` (`.devcontainer/devcontainer.json` with persistent Claude cache volume).

## Install

```sh
git clone <this-repo> ~/path/to/claude-init
cd ~/path/to/claude-init
./install.sh
```

`install.sh` symlinks the repo into `~/.claude/`:

| Repo path | Linked to |
| --- | --- |
| `bin/claude-init.sh` | `~/.claude/scripts/claude-init.sh` |
| `skill/` | `~/.claude/skills/claude-init/` |
| `commands/init-project.md` | `~/.claude/commands/init-project.md` |
| `memory/lessons-global.md` | `~/.claude/memory/lessons-global.md` |
| `templates/project-base/` | `~/.claude/templates/project-base/` |
| `templates/overlays/` | `~/.claude/templates/overlays/` |

Edits in the repo are immediately live in any Claude Code session.

If a target path already exists and isn't our symlink, `install.sh` backs it up to `<path>.pre-claude-init.<timestamp>` before linking.

For a convenient shell command:

```sh
echo 'alias claude-init="$HOME/.claude/scripts/claude-init.sh"' >> ~/.zshrc
```

## Usage

### Greenfield project

```sh
claude-init my-app                         # bare scaffold
claude-init my-app --lang python           # + Python overlay
claude-init my-app --lang python --loop --devcontainer
```

### In-place on the current directory

```sh
mkdir my-app && cd my-app
claude-init . --lang python
```

### Add the scaffold to an existing repository

```sh
cd existing-repo
claude-init . --upgrade
```

`--upgrade` merges into existing files (append-only, under markers):

| File | Behavior |
| --- | --- |
| `.gitignore` | Append patterns not already present, under `# --- claude-init managed ---` |
| `Makefile` | Append missing canonical targets (`verify`, `bootstrap`, `fmt`, `lint`, `test`, `security`, `clean`) under `### claude-init targets ###` |
| `CLAUDE.md` | Append a `<!-- claude-init:lessons-global -->` section pointing to global lessons |
| Anything else that already exists | Skipped untouched |

`claude-init` detects already-bootstrapped folders (`.claude/memory/decisions.md` + `scripts/verify.sh` both present) and short-circuits unless `--upgrade` is passed.

### From within a Claude Code session

The Skill auto-triggers on intents like "set up a new project" / "scaffold X" / "add CI to existing repo". You can also invoke directly:

```
/init-project my-app --lang python
/init-project . --upgrade
```

## Output

Designed for agent consumption. Structured lines:

```
[CREATED] path
[SKIPPED] path — reason
[MERGED]  path — what was merged
[INFO]    ...

=== SUMMARY ===
  created: N
  skipped: N
  merged:  N

next steps:
  cd /path/to/project
  make bootstrap   # only suggested if a relevant toolchain is installed
  make verify

manual touch-ups:
  - update docs/SECURITY.md disclosure email
  - flip Dependabot ecosystems on
```

## Layout

```
claude-init/
├── bin/
│   └── claude-init.sh           # the orchestrator
├── skill/
│   └── SKILL.md                 # Claude Code Skill (decision tree, pre/post-flight)
├── commands/
│   └── init-project.md          # /init-project slash command
├── memory/
│   └── lessons-global.md        # cross-project lessons seed
├── templates/
│   ├── project-base/            # language-agnostic scaffold
│   └── overlays/
│       ├── python/              # uv + ruff + ty + pytest
│       ├── loop/                # loop-it config (--loop)
│       └── devcontainer/        # .devcontainer/ (--devcontainer)
├── install.sh                   # wires repo into ~/.claude/ via symlinks
├── README.md
├── LICENSE
└── .gitignore
```

## Updating

```sh
cd ~/path/to/claude-init
git pull
./install.sh    # idempotent — refreshes any new/changed link
```

## Uninstall

```sh
./install.sh --uninstall
```

Removes only symlinks pointing at this repo. Anything else under `~/.claude/` is left alone. Backed-up originals (`*.pre-claude-init.*`) are kept; remove manually if you don't want them.

## Adding a new language overlay

```sh
mkdir templates/overlays/rust
# drop in Cargo.toml, .rustfmt.toml, src/main.rs, etc.
git add . && git commit -m "feat: rust overlay"
```

The orchestrator picks it up automatically the next time someone runs `claude-init . --lang rust`.

## License

[Fair Profit License (FPL) v2.0](./LICENSE) — three paths for commercial use:

- **Path A — Full Transparency** (zero cost): open-source all derivatives + publish annual financial statements.
- **Path B — Traditional Commercial License** (paid): private code/financials, fee tier based on attributable revenue.
- **Path C — Deep Funding** (paid, ecosystem-first): same fee as Path B, 100% routed to dependencies and public goods.

Non-commercial use is free, perpetual, and irrevocable. See [LICENSE](./LICENSE) for the full text.
