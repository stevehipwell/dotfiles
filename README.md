# Dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/), providing a consistent, XDG-oriented development environment across **Bluefin Dakota** and **WSL2 (Debian)**, with native **Windows (PowerShell 7)** support planned.

## Supported Environments

| Platform | Context | Package & Runtime Management | Shell |
| :--- | :--- | :--- | :--- |
| **Bluefin Dakota** (`dakota:stable`) | Personal workstation (immutable `bootc` Linux) | Homebrew (global), `mise` (fallback and per-workspace) | Zsh (interactive), Bash (scripts) |
| **WSL2 Debian** | Work Linux userspace | Homebrew (global), `mise` (fallback and per-workspace) | Zsh (interactive), Bash (scripts) |
| **Windows** (planned) | Work host OS | TBC | PowerShell 7 (`pwsh`) |

The `Brewfile` skips desktop casks, fonts and GUI apps when it detects WSL2 (`/proc/sys/fs/binfmt_misc/WSLInterop`).

## Repository Layout

chezmoi maps source names to targets (`dot_` becomes `.`, `private_` sets restrictive permissions, `.tmpl` files are rendered as templates).

| Source | Target | Purpose |
| :--- | :--- | :--- |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | chezmoi settings and template data (`name`, `email`, SSH `key`); no auto-commit or auto-push, `delta` pager, `nano` editor |
| `.chezmoiignore` | n/a | Keeps repo tooling (`biome.json`, `justfile`, `README.md`) out of `$HOME` |
| `dot_zshrc`, `dot_zprofile` | `~/.zshrc`, `~/.zprofile` | Zsh setup (see [Shell Setup](#shell-setup)) |
| `dot_bashrc`, `dot_bash_profile`, `dot_profile` | `~/.bashrc`, `~/.bash_profile`, `~/.profile` | Bash setup mirroring Zsh |
| `dot_editorconfig` | `~/.editorconfig` | Global EditorConfig (2-space indent, LF, UTF-8) |
| `dot_terraformrc.tmpl` | `~/.terraformrc` | Terraform plugin cache in `~/.terraform.d/plugin-cache` |
| `dot_kube/kuberc` | `~/.kube/kuberc` | `kubectl` preferences (server-side apply, interactive delete, `gety` alias) |
| `private_dot_ssh/private_config.tmpl` | `~/.ssh/config` | Uses the templated `key` with `IdentitiesOnly` and `AddKeysToAgent` |
| `dot_config/` | `~/.config/` | Per-tool configuration (below) |

### `~/.config/` Contents

| Directory / File | Tool | Notes |
| :--- | :--- | :--- |
| `atuin/` | Atuin | Compact style, inline preview, no update checks |
| `autostart/` | GNOME | Autostarts the OpenLogi agent (Flatpak) |
| `biome/` | Biome | Formatter defaults (2 spaces, LF, no trailing commas in JSON) |
| `environment.d/` | systemd user session | Exports `XDG_CONFIG_HOME` |
| `ghostty/` | Ghostty | Catppuccin Latte/Dark, GNOME-style behavior, launches Homebrew Zsh |
| `git/` | Git | Config, global ignore and attributes, `allowed_signers` |
| `helix/` | Helix | Catppuccin Macchiato theme, keybindings, language servers and formatters |
| `homebrew/` | Homebrew | `Brewfile` and trusted taps (`trust.json`) |
| `jj/` | Jujutsu | Config, revsets and custom aliases |
| `mise/` | mise | Global tools and settings |
| `rumdl/`, `shellcheckrc`, `yamlfmt/` | Linters / formatters | Global defaults for Markdown, shell and YAML |
| `shell/` | Shell | Shared `env.sh`, `aliases.sh` and `functions.sh` |
| `starship.toml` | Starship | Single-line prompt with `jj` and Git status |
| `user-dirs.dirs` | XDG user dirs | Collapses all user directories into `$HOME` |

## Architecture & Conventions

- **XDG Base Directory Layout:** Tool configuration lives under `~/.config/`, and `env.sh` exports the `XDG_*` variables. The Zsh completion dump and cache are stored under `$XDG_CACHE_HOME/zsh`.
- **Modular Shell Layout:** Shared POSIX `sh` modules live in `~/.config/shell/`. `env.sh` (XDG variables, `EDITOR`, `VISUAL`, `MANPAGER`, `PATH`) and `aliases.sh` are sourced by every shell, while `functions.sh` is only sourced by interactive shells.
- **Tiered Shell Startup:** `.zshrc` and `.bashrc` are split into sections for all shells, an early return for non-interactive shells, and interactive-only setup. `mise` is activated with shims for non-interactive shells (editor language servers, subshells) and with the full hook for interactive shells.
- **Homebrew First, mise as Fallback:** Anything installed globally should come from Homebrew (`/home/linuxbrew/.linuxbrew`), including Zsh itself, which Zsh and Ghostty are configured to use. `mise` is only used as a fallback for global tools that Homebrew doesn't provide, and for workspace-specific tools and versions.
- **Conditional Templating:** `.tmpl` files use chezmoi data (`.chezmoi.homeDir`, `.key`) from `.chezmoi.toml.tmpl`.

## Shell Setup

- **Startup files:** `.zprofile` sources `/etc/profile` (Dakota's system `zprofile` doesn't). `.bash_profile` and `.profile` hand off to `.bashrc`, which sources `/etc/profile.d/*.sh` for non-login interactive shells.
- **Interactive tool hooks** (in order): Starship, Zoxide, Direnv, Atuin, then Ghostty shell integration.
- **Completions:** Zsh runs `compinit` once a day with a cached dump, loads Homebrew `site-functions`, bridges Bash completions with `bashcompinit`, and lazily registers `rustup` and `tailscale`. Bash loads system and Homebrew `bash_completion`.
- **Environment:** `EDITOR=hx`, `VISUAL=zed --wait`, `MANPAGER` uses `bat`, and `~/.local/bin` takes priority in `PATH`.
- **Aliases:** Modern replacements for core commands: `cat`/`cap` (`bat`), `ls`/`la`/`ll`/`lt`/`tree` (`eza`), `df` (`duf`), `du` (`dust`), `find` (`fd`), `ps` (`procs`), `top` (`btop`), `help` (`tldr`), plus `wsudo` to run `sudo` with the current `PATH`.

## Windows (PowerShell 7)

> [!NOTE]
> Native Windows support is planned (TBC).

Details to follow:

- **Package & runtime management:** TBC
- **Shell configuration:** `pwsh` profile and modules, and where they live in the source tree
- **chezmoi handling:** Windows-specific templating and `.chezmoiignore` rules so Linux-only files (Zsh, Bash, Homebrew, Ghostty and so on) are skipped
- **Setup:** Windows-specific install and bootstrap steps

## Core Stack

- **Shell & Navigation:** Zsh, Bash, Starship, Atuin, Zoxide, Direnv, `fzf`, `tmux`
- **Version Control:** Jujutsu (`jj`) colocated with Git, SSH commit signing, `delta`, `difftastic`, `mergiraf`, `gh`, `gitsign`
- **Terminal & Editors:** Ghostty, Helix (`hx`), Zed (installed on Dakota, used as `VISUAL`)
- **Languages & Build:** Go (`gopls`, `golangci-lint`, `delve`, `goreleaser`), Node, Hugo, Sass, `just`
- **Infrastructure:** Terraform / OpenTofu, TFLint, Helm, Kustomize, `kubectl`, `k9s`, `kind`, `kubebuilder`
- **Supply Chain & Security:** `cosign`, `syft`, `grype`, `crane`, `oras`, `ykman`
- **Linting & Formatting:** `shellcheck`, `shfmt`, `rumdl`, `yamlfmt`, Biome, `tombi`, `editorconfig`

### Package Management

- **Homebrew (preferred for global tools):** `~/.config/homebrew/Brewfile` defines taps, formulae and casks. The taps are listed as trusted in `trust.json`. Install or update with:

  ```sh
  brew bundle --file ~/.config/homebrew/Brewfile
  ```

- **mise (fallback and workspace-specific tools):** `~/.config/mise/config.toml` enables experimental features and global auto-updates, disables the `node` tool so Homebrew's `node` is used, and only installs the global tools that aren't available from Homebrew (`golangci-lint-langserver` and `actdocs-rs`). Add new global tools to the `Brewfile` first, and use `mise` for project-specific tools and versions.

## Version Control

### Git

- Commits are SSH-signed (`gpg.format = ssh`, key `~/.ssh/id_ed25519.pub`).
- `delta` is the pager and `difftastic` is the difftool (`git difft`, `git showt`). `mergiraf` is the merge driver for all files.
- Linear history is preferred: `pull.rebase`, `merge.ff = only`, `rebase.autoSquash`, `rebase.autoStash`, `rerere`, and `zdiff3` conflict style.
- `fsckObjects` is enabled for transfer, fetch and receive.
- Aliases: `st`, `ll`, `last`, `hist`, `difft`, `showt`, `sha`, `fixup`, `fixupsha`, `tagp`.

### Jujutsu

- Colocated with Git, SSH signing, `mergiraf` as the merge editor, and `delta` for `diff` and `show`.

- Revset aliases: `immutable_heads()` protects `main`/`master`/`trunk` on `origin` and `upstream` (and `gh-pages`), and `tip()` selects the active non-empty commit.

- Custom aliases:

  | Alias | Description |
  | :--- | :--- |
  | `difft`, `showt` | Structural diffs with Difftastic |
  | `fixup` | Commit working-copy changes as `fixup! <subject>` |
  | `restack` | Rebase mutable stacks onto `trunk()`, dropping emptied commits |
  | `tug` | Move the nearest non-trunk bookmark to the current commit |
  | `advance` | Set a bookmark on the current commit |
  | `publish` | Create, track and push a bookmark (named, or auto-generated as `stevehipwell/<change_id>`) |
  | `republish` | Advance the nearest bookmark if needed, then push |

- `origin` auto-tracks all bookmarks. `upstream` only fetches and tracks `main`, `master` and `stevehipwell/*`, with no tags.

## Editors

### Helix

- Relative line numbers, bufferline, inline diagnostics, soft wrap, and auto-format enabled.

- Shortcuts: `Ctrl-s` saves, and `Space` followed by `q`/`Q`/`s`/`S` quits, force-quits, saves, or saves all.

- Language servers and formatters (`languages.toml`):

  | Language | Server | Formatter |
  | :--- | :--- | :--- |
  | Bash | `bash-language-server` | `shfmt` |
  | Go | `gopls` (with `gofumpt`) | `goimports` |
  | Helm templates | `helm_ls` | `yamlfmt` |
  | HCL / tfvars | `terraform-ls` | n/a |
  | JSON / JSONC | `vscode-json-language-server` | `prettier` (JSON) |
  | Just | `just-lsp` | n/a |
  | Markdown | `marksman`, `rumdl` | `rumdl` |
  | Rust | `rust-analyzer` | n/a |
  | TOML | `tombi` | `tombi` |
  | YAML | `yaml-language-server` (Kubernetes and Kustomize schemas) | `yamlfmt` |

## Usage

### Initialize & Apply Dotfiles

```sh
chezmoi init --apply <repo-url>
```

### Pull & Apply Updates

```sh
# Fetch upstream changes and apply them
chezmoi update

# Preview pending changes without modifying local files
chezmoi diff

# Re-apply the current local source state
chezmoi apply
```

### Edit & Track Configurations

```sh
# Edit a managed file and apply immediately (chezmoi is configured to use nano)
chezmoi edit --apply ~/.config/shell/aliases.sh

# Sync changes made directly to target files back into the chezmoi source tree
chezmoi re-add

# Track a new file (use --template for context-specific configs)
chezmoi add ~/.config/<tool>/config.toml
chezmoi add --template ~/.config/<tool>/config.toml
```

### Commit & Push Changes

`chezmoi` is configured with `autoCommit = false` and `autoPush = false`, so changes are committed manually.

```sh
# Drop into the source directory (~/.local/share/chezmoi)
chezmoi cd

# Review, commit (with SSH signing), and push via Jujutsu or Git
jj status
jj commit -m "feat: update shell aliases"
jj publish
```

## Development

The `justfile` provides formatting and linting for the repository. The tools are installed by the `Brewfile`.

| Command | Description |
| :--- | :--- |
| `just check` | Run all format checks and lints (CI target) |
| `just fmt` | Format shell, Markdown and YAML files in place |
| `just fmt-check` | Verify formatting without modifying files |
| `just lint` | Run `shellcheck`, `rumdl` and template linting |

Individual targets (`fmt-sh`, `lint-md`, `fmt-check-yaml`, and so on) are also available. Run `just` to list them. `lint-templates` renders each `.tmpl` file with `chezmoi execute-template` and then runs the relevant linters on the output.

Formatting is driven by `.editorconfig` (`shfmt`), `.rumdl.toml` (Markdown), `.yamlfmt.yaml` (YAML) and `.shellcheckrc` (shell).
