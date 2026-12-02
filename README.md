# Dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/), providing a unified, XDG-compliant development environment across **Bluefin Dakota**, **WSL2 (Debian)**, and **Windows (`pwsh`)**.

## Supported Environments

| Platform | Context | Package & Runtime Management | Shell |
| :--- | :--- | :--- | :--- |
| **Bluefin Dakota** (`dakota:stable`) | Personal workstation (immutable `bootc` Linux) | Homebrew + `mise` | Zsh (interactive), Bash (scripts) |
| **WSL2 Debian** | Work Linux userspace (Windows `PATH` injection disabled) | Homebrew + `mise` | Zsh (interactive), Bash (scripts) |
| **Windows** | Work host OS | Scoop | PowerShell 7 (`pwsh`) |

## Architecture & Conventions

- **XDG Base Directory Consolidation:** Tool configurations live under `~/.config/` using lowercase directory names to keep `$HOME` clean. Cleanup scripts prune unwanted directories created by tools that ignore XDG environment variables.
- **Modular Shell Layout:** Unix shell setup is split into single-purpose modules under `~/.config/shell/` (`env.sh`, `aliases.sh`, `functions.sh`, and `init.sh`) sourced by `.zshrc` and `.bashrc`.
- **WSL2 Isolation & Windows Symlink Bridge:** Disabling Windows `PATH` injection inside WSL2 prevents host binary collisions so Homebrew- and `mise`-managed toolchains match Bluefin Dakota. On Windows, PowerShell 7 configuration remains in `~/.config/` and is symlinked into `Documents\PowerShell`.
- **Conditional Templating:** `chezmoi` templates and `.chezmoiignore` adapt OS-specific paths, package manifests (Homebrew vs. Scoop), and personal versus work context from a single source tree.

## Core Stack

- **Shell & Navigation:** Zsh, PowerShell 7 (`pwsh`), Starship, Atuin
- **Version Control & Diffs:** Jujutsu (`jj`) colocated with Git, SSH commit signing, `difftastic`, `delta`, `mergiraf`
- **Terminal & Editors:** Ghostty, Zed (`helix_mode`), Helix (`hx`)
- **Toolchains:** Go, `golangci-lint`, Terraform / OpenTofu, TFLint, `just`

## Usage

### Initialize & Apply Dotfiles

```sh
chezmoi init --apply <repo-url>
```

### Pull & Apply Updates

```sh
# Fetch upstream changes and apply them (triggers run_onchange_ package/setup scripts)
chezmoi update

# Preview pending changes without modifying local files
chezmoi diff

# Re-apply the current local source state
chezmoi apply
```

### Edit & Track Configurations

```sh
# Edit a managed file in $EDITOR (hx) and apply immediately
chezmoi edit --apply ~/.config/shell/aliases.sh

# Sync changes made directly to target files back into the chezmoi source tree
chezmoi re-add

# Track a new file (use --template for OS- or context-specific configs)
chezmoi add ~/.config/<tool>/config.toml
chezmoi add --template ~/.config/<tool>/config.toml
```

### Commit & Push Changes

```sh
# Drop into the source directory (~/.local/share/chezmoi)
chezmoi cd

# Review, commit (with SSH signing), and push via Jujutsu or Git
jj status
jj commit -m "feat: update shell aliases"
jj git push
```
