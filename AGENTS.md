# Justin Williams' Dotfiles

Shared instructions for every LLM tool. Tool-specific files add only behavior
unique to that tool.

## Editing

- Edit chezmoi source state under `files/`, not the rendered files in the home
  directory, because the next apply overwrites those.
- Assume Apple silicon on macOS. Debian and Ubuntu are also supported, including
  Codespaces and containers, on any architecture.
- Use `.yml` for YAML, except in `files/private_dot_config/llm/templates/`,
  because `llm` only loads `.yaml`.
- Global npm packages and uv tools are listed in `files/.chezmoidata/shared.yml`,
  and agent skills in `skills.yml` beside it.
- Reference secrets through 1Password or environment data in templates. Don't
  commit them. Ephemeral machines have no 1Password.
- Read [docs/llm-config.md](docs/llm-config.md) before editing MCP servers, LLM
  instruction fragments, or Claude, Codex, or Copilot settings.
- Read [.github/workflows/AGENTS.md](.github/workflows/AGENTS.md) before editing
  GitHub Actions.

## Scripts

- Write scripts in zsh with `set -euo pipefail`. Use `sh` only where zsh may not
  be installed yet, such as `install.sh`.
- Don't name a zsh variable `path`, because it is tied to `PATH`.
- Make `run_once_` and `run_onchange_` scripts idempotent, because chezmoi can
  run them again.
- Use the helpers in `files/functions/_logging` and `_utilities`, sourced with
  `joinPath .chezmoi.sourceDir`. Ask before adding another logging abstraction.

## Commands that change the machine

Ask Justin before running `chezmoi apply`, bootstrap scripts, package installs
or upgrades, or `sudo`, unless the task already authorizes them. Test a fresh
install only in a disposable environment.

You can run a scoped `chezmoi apply` without asking when the change affects one
managed file, a dry run shows only that target changing, and it needs no
authentication, 1Password, network access, or chezmoi scripts.

## Validation

- Managed file or template: `chezmoi diff`
- Apply-time script: a syntax check plus `chezmoi apply --dry-run --verbose`,
  which renders scripts but doesn't run them
- Chezmoi data: `chezmoi data | jq .`
- `.chezmoi.toml.tmpl`: `chezmoi execute-template --init < files/.chezmoi.toml.tmpl`
- Justfile: `just --justfile files/private_dot_config/just/justfile --list`

Diffs and dry runs can include unrelated local differences. Report those and
leave them alone.
