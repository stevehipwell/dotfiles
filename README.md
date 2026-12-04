# Dotfiles

Dotfiles managed with [chezmoi](https://www.chezmoi.io/), providing a consistent, XDG-oriented development environment. **Bluefin Dakota** is the primary target. **WSL2 (Fedora)** and **Windows (PowerShell 7)** are also supported (see [Other Platforms](#other-platforms)).

## Supported Environments

| Platform | Context | Package & Runtime Management | Shell |
| :--- | :--- | :--- | :--- |
| **Bluefin Dakota** (`dakota:stable`) (primary) | Personal workstation (immutable `bootc` Linux) | Homebrew (global), `mise` (fallback and per-workspace) | Zsh (interactive), Bash (scripts) |
| **WSL2 Fedora** | Work Linux userspace on the Windows host | Homebrew (global), `mise` (fallback and per-workspace) | Zsh (interactive), Bash (scripts) |
| **Windows** | Work host OS | Scoop (global), `mise` (fallback and per-workspace) | PowerShell 7 (`pwsh`) |

The `Brewfile` skips desktop casks, fonts and GUI apps when it detects WSL2 (`/proc/sys/fs/binfmt_misc/WSLInterop`).

## Bluefin Dakota

Bluefin Dakota (`dakota:stable`) is a personal workstation on an immutable `bootc` Linux image. Because the base OS is immutable, user-space tooling comes from Homebrew (`/home/linuxbrew/.linuxbrew`) rather than the system package manager, including Zsh itself.

### Setup

1. Install chezmoi (for example `brew install chezmoi`) and apply the dotfiles. `chezmoi init` prompts for the projects directory and whether this is a work machine:

   ```sh
   chezmoi init --apply <repo-url>
   ```

2. Install the tools. On Linux outside WSL2 this also installs the desktop casks (Zed, the Nerd Fonts and the Bluefin tools):

   ```sh
   brew bundle --file ~/.config/homebrew/Brewfile
   ```

3. Open Ghostty. It is configured to launch Homebrew Zsh directly, so no login shell change is needed.

### Dakota-Specific Details

- **Zsh startup:** `.zprofile` sources `/etc/profile`, because Dakota's system `zprofile` doesn't. `.zshrc` clears the `ZSH_THEME` variable set by Dakota's `/etc/zshrc`, and runs `compinit` again after adding Homebrew's `site-functions` to `fpath`, because the system `/etc/zshrc` runs an early `compinit` before they are present.
- **Immutable OS:** Ghostty's `command` points at Homebrew Zsh for this reason, and `.bashrc` and `.zshrc` load Homebrew's environment from `/home/linuxbrew/.linuxbrew`.
- **Session and desktop:** `environment.d/10-xdg.conf` exports `XDG_CONFIG_HOME` for the systemd user session, and `autostart/` starts the OpenLogi agent (Flatpak) under GNOME.
- **Updates:** see [Usage](#usage) for applying changes. Add new global tools to the `Brewfile` first (see [Package Management](#package-management)).

## Repository Layout

chezmoi maps source names to targets (`dot_` becomes `.`, `private_` sets restrictive permissions, `.tmpl` files are rendered as templates).

| Source | Target | Purpose |
| :--- | :--- | :--- |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | chezmoi settings and template data. Prompts for the projects directory and whether this is a work machine, and sets `name`, `email`, SSH `key`, `projectsPath`, `wsl` (detected from the kernel release) and `work.*`; no auto-commit or auto-push, `delta` pager |
| `.chezmoiignore.tmpl` | n/a | Keeps repo tooling (`biome.json`, `justfile`, `README.md`) out of `$HOME`, and gates files by OS, WSL and work machine (see [Platform Gating](#architecture--conventions)) |
| `dot_zshrc`, `dot_zprofile` | `~/.zshrc`, `~/.zprofile` | Zsh setup (see [Shell Setup](#shell-setup)) |
| `dot_bashrc`, `dot_bash_profile`, `dot_profile` | `~/.bashrc`, `~/.bash_profile`, `~/.profile` | Bash setup mirroring Zsh |
| `dot_editorconfig` | `~/.editorconfig` | Global EditorConfig (2-space indent, LF, UTF-8) |
| `dot_terraformrc.tmpl` | `~/.terraformrc` | Terraform plugin cache in `~/.terraform.d/plugin-cache` |
| `dot_kube/kuberc` | `~/.kube/kuberc` | `kubectl` preferences (server-side apply, interactive delete, `gety` alias) |
| `private_dot_ssh/private_config.tmpl` | `~/.ssh/config` | Uses the templated `key` with `IdentitiesOnly` and `AddKeysToAgent` |
| `dot_config/` | `~/.config/` | Per-tool configuration (below) |
| `dot_wslconfig` | `~/.wslconfig` | Global WSL2 VM settings (Windows only, see [WSL2 (Fedora)](#wsl2-fedora)) |
| `appdata/`, `documents/` | `%APPDATA%`, `~/Documents` | Windows-only symlinks (see [Windows (PowerShell 7)](#windows-powershell-7)) |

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
| `jj/` | Jujutsu | Config, revsets and custom aliases; `conf.d/` holds drop-ins (a work-only one, and `windows.toml`) |
| `mise/` | mise | Global tools and settings |
| `powershell/` | PowerShell 7 | Profile modules (Windows only) |
| `rumdl/`, `shellcheckrc`, `yamlfmt/` | Linters / formatters | Global defaults for Markdown, shell and YAML |
| `scoop/` | Scoop | Settings merged by a modify-template, and `packages.json` (Windows only) |
| `shell/` | Shell | Shared `env.sh`, `aliases.sh` and `functions.sh` |
| `starship.toml` | Starship | Single-line prompt with `jj` and Git status |
| `user-dirs.dirs` | XDG user dirs | Downloads go to `~/downloads`; all other user directories are disabled (set to `$HOME`) |
| `wsl/` | WSL | Per-distro `wsl.conf` (WSL only, linked into `/etc` by hand) |
| `zed/` | Zed | Settings merged by a modify-template |

## Architecture & Conventions

- **XDG Base Directory Layout:** Tool configuration lives under `~/.config/`, and `env.sh` (or `env.ps1` on Windows) exports the `XDG_*` variables. The Zsh completion dump and cache are stored under `$XDG_CACHE_HOME/zsh`.
- **Modular Shell Layout:** Shared POSIX `sh` modules live in `~/.config/shell/`. `env.sh` (XDG variables, `EDITOR`, `VISUAL`, `MANPAGER`, `PATH`) and `aliases.sh` are sourced by every shell, while `functions.sh` is only sourced by interactive shells. Windows has its own PowerShell equivalents in `~/.config/powershell/`.
- **Tiered Shell Startup:** `.zshrc`, `.bashrc` and the PowerShell `profile.ps1` are split into sections for all shells, an early return for non-interactive shells, and interactive-only setup. `mise` is activated with shims for non-interactive shells (editor language servers, subshells) and with the full hook for interactive shells.
- **Homebrew First, mise as Fallback:** On Linux and WSL2, anything installed globally should come from Homebrew (`/home/linuxbrew/.linuxbrew`), including Zsh itself, which Zsh and Ghostty are configured to use. `mise` is only used as a fallback for global tools that Homebrew doesn't provide, and for workspace-specific tools and versions.
- **Platform Gating:** `.chezmoiignore.tmpl` decides what each machine gets. Windows skips the POSIX shell files and Linux-only config (Zsh, Bash, Homebrew, Ghostty, `environment.d`, autostart). Linux and WSL2 skip everything Windows-only (`appdata/`, `documents/`, `.config/powershell/`, `.config/scoop/`, `.wslconfig` and any path containing `windows`). WSL2 additionally skips the desktop-only config, and `.config/wsl/` is only applied inside WSL2. Work-only files (names containing `lnrisk`) are skipped unless the machine was marked as a work machine.
- **Modify Templates:** `dot_config/scoop/modify_config.json` and `dot_config/zed/modify_private_settings.json` are chezmoi modify-templates. Each one merges a managed JSON patch into the existing file, so other keys are kept and the managed values win. They need no external interpreter, so they work on every platform. Comments in the target file are dropped when the content changes.
- **Conditional Templating:** `.tmpl` files use chezmoi data (`.chezmoi.homeDir`, `.key`) from `.chezmoi.toml.tmpl`.

## Shell Setup

- **Startup files:** `.zprofile` sources `/etc/profile` (Dakota's system `zprofile` doesn't). `.bash_profile` and `.profile` hand off to `.bashrc`, which sources `/etc/profile.d/*.sh` for non-login interactive shells.
- **Interactive tool hooks** (in order): Starship, Zoxide, Direnv, Atuin, then Ghostty shell integration.
- **Completions:** Zsh runs `compinit` once a day with a cached dump, loads Homebrew `site-functions`, bridges Bash completions with `bashcompinit`, and lazily registers `rustup` and `tailscale`. Bash loads system and Homebrew `bash_completion`.
- **Environment:** `EDITOR=hx`, `VISUAL=hx`, `MANPAGER` uses `bat`, and `~/.local/bin` takes priority in `PATH`.
- **Aliases:** Modern replacements for core commands: `cat`/`cap` (`bat`), `ls`/`la`/`ll`/`lt`/`tree` (`eza`), `df` (`duf`), `du` (`dust`), `find` (`fd`), `ps` (`procs`), `top` (`btop`), `help` (`tldr`), plus `wsudo` to run `sudo` with the current `PATH`.

## Core Stack

- **Shell & Navigation:** Zsh, Bash, PowerShell 7 (Windows), Starship, Atuin, Zoxide, Direnv, `fzf`, `tmux`
- **Version Control:** Jujutsu (`jj`) colocated with Git, SSH commit signing, `delta`, `difftastic`, `mergiraf`, `gh`, `gitsign`
- **Terminal & Editors:** Ghostty (Dakota), Helix (`hx`), Zed (installed on Dakota and Windows; its settings are managed on every platform), Windows Terminal (Windows, and the front end for WSL2)
- **Languages & Build:** Go (`gopls`, `golangci-lint`, `delve`, `goreleaser`), Node, Hugo, Sass, `just`
- **Infrastructure:** Terraform / OpenTofu, TFLint, Helm, Kustomize, `kubectl`, `k9s`, `kind`, `kubebuilder`
- **Supply Chain & Security:** `cosign`, `syft`, `grype`, `crane`, `oras`, `ykman`
- **Linting & Formatting:** `shellcheck`, `shfmt`, `rumdl`, `yamlfmt`, Biome, `tombi`, `editorconfig`

### Package Management

- **Homebrew (preferred for global tools on Linux and WSL2):** `~/.config/homebrew/Brewfile` defines taps, formulae and casks. The taps are listed as trusted in `trust.json`. Install or update with:

  ```sh
  brew bundle --file ~/.config/homebrew/Brewfile
  ```

- **mise (fallback and workspace-specific tools):** `~/.config/mise/config.toml` enables experimental features and global auto-updates, disables the `node` tool so Homebrew's `node` is used, and only installs the global tools that aren't available from Homebrew (`golangci-lint-langserver` and `actdocs-rs`). Add new global tools to the `Brewfile` first, and use `mise` for project-specific tools and versions.

- **Scoop (global tools on Windows):** see [Package Management (Scoop)](#package-management-scoop).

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

## SSH Keys & Agent

chezmoi manages the SSH client config (`~/.ssh/config`), but not the keys or the agent. Set these up after the first `chezmoi init --apply`, and before the first commit or push, because Git and Jujutsu use the same keys for signing and for remote access.

The keys aren't needed to bootstrap the dotfiles, as long as you initialise from the HTTPS URL (`chezmoi init --apply https://github.com/stevehipwell/dotfiles.git`). Cloning over SSH instead needs a key registered with GitHub and a running agent first, which is why the HTTPS URL is the simpler choice. Once the keys exist, switch the source repository's `origin` to SSH so pushes use them (`chezmoi cd`, then `git remote set-url origin git@github.com:stevehipwell/dotfiles.git`, or the `jj git remote set-url` equivalent).

### Keys

The key paths come from `.chezmoi.toml.tmpl`, and the matching `.pub` files are used for commit signing in both Git and Jujutsu.

| Key | Used for | When |
| :--- | :--- | :--- |
| `~/.ssh/id_ed25519` | Default identity, and signing | Always |
| `~/.ssh/lnrisk_ed25519` | `lnrisk.github.com` host, and work signing | Work machines only |

1. Generate the key (and the work key on a work machine), using a passphrase:

   ```sh
   ssh-keygen -t ed25519 -C "steve.hipwell@gmail.com" -f ~/.ssh/id_ed25519
   ssh-keygen -t ed25519 -C "steve.hipwell@lexisnexisrisk.com" -f ~/.ssh/lnrisk_ed25519
   ```

   On Windows run the same commands in `pwsh`, which uses Windows OpenSSH.

2. Add each public key to the matching GitHub account twice: once as an **Authentication Key** and once as a **Signing Key** (GitHub treats these as separate entries, even for the same key).

3. Check that the keys work:

   ```sh
   ssh -T git@github.com
   ssh -T git@lnrisk.github.com   # work machines only
   ```

`~/.ssh/config` is a `private_` file, so chezmoi keeps it at mode `0600`. It sets `IdentitiesOnly yes`, so only the configured key is offered for each host, and `AddKeysToAgent yes`, so a key is loaded into the agent the first time it is used and you only enter its passphrase once per session.

### Agent

The dotfiles don't start an agent or set `SSH_AUTH_SOCK`, so the agent has to come from the platform. Check that one is running and reachable with:

```sh
echo "$SSH_AUTH_SOCK"
ssh-add -l
```

`ssh-add -l` printing `The agent has no identities.` is fine, because keys are added on first use. Run `ssh-add ~/.ssh/id_ed25519` to load a key by hand.

- **Bluefin Dakota:** if the GNOME session already exports `SSH_AUTH_SOCK` in a terminal, there is nothing to do. If it is empty, use the [systemd user agent](#systemd-user-agent).

- **WSL2 (Fedora):** use the [systemd user agent](#systemd-user-agent). Systemd is enabled by `wsl.conf`, and the Windows agent can't be shared because Windows interop is disabled.

- **Windows:** use the Windows OpenSSH agent, which is the OpenSSH that Git is pointed at. Run the first two commands once in an elevated `pwsh`, then add the keys as a normal user:

  ```powershell
  Get-Service ssh-agent | Set-Service -StartupType Automatic
  Start-Service ssh-agent
  ssh-add $HOME\.ssh\id_ed25519
  ```

  Git for Windows' bundled `ssh-agent` isn't used, because `core.sshCommand` and `gpg.ssh.program` both point at `C:\Program Files\OpenSSH`.

#### systemd user agent

For Linux machines without a session agent, run `ssh-agent` as a systemd user service. Create `~/.config/systemd/user/ssh-agent.service` (chezmoi doesn't manage this file):

```ini
[Unit]
Description=SSH key agent

[Service]
Type=simple
Environment=SSH_AUTH_SOCK=%t/ssh-agent.socket
ExecStart=/usr/bin/ssh-agent -D -a $SSH_AUTH_SOCK

[Install]
WantedBy=default.target
```

Enable it, and point the shells at the socket. Shells don't pick it up on their own, so add the `export` line to `~/.config/shell/env.sh` with `chezmoi edit --apply ~/.config/shell/env.sh`:

```sh
systemctl --user enable --now ssh-agent.service
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
```

> [!NOTE]
> Commit signing signs through the agent, so a passphrase-protected key that isn't loaded prompts on the first commit of a session. Run `ssh-add` first to load it up front.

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

`chezmoi init` prompts for the projects directory and whether this is a work machine, and stores the answers in `~/.config/chezmoi/chezmoi.toml`. The same command works on Linux, WSL2 and Windows (run it in `pwsh` there, with Developer Mode on). See [Bluefin Dakota](#bluefin-dakota) for the full setup, and [Other Platforms](#other-platforms) for the others.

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
# Edit a managed file and apply immediately (chezmoi uses $EDITOR / $VISUAL, which is hx)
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

## Other Platforms

Everything in this section is skipped on Bluefin Dakota, and the Dakota-only files are skipped on these platforms (see [Platform Gating](#architecture--conventions)).

### WSL2 (Fedora)

WSL2 Fedora is the Linux userspace on a Windows host, and you work in it from Windows through Windows Terminal and Zed (see [Using WSL2 from Windows](#using-wsl2-from-windows)). It uses the same Linux dotfiles as Dakota (Zsh, Bash, Homebrew), with these WSL-specific differences:

- **Detection:** `.chezmoi.toml.tmpl` sets `wsl` when the kernel release contains `microsoft`.
- **Skipped config:** the desktop-only config (`autostart/`, `environment.d/` and `ghostty/`) is not applied.
- **Applied config:** `.config/wsl/` is only applied inside WSL2.
- **Package management:** `dnf` is only used to bootstrap Homebrew. Everything else comes from Homebrew, and `mise` is the fallback, as on Dakota.

#### Setup

1. Install the Fedora distro for WSL2. `wsl --list --online` shows the available names, and `wsl --install <name>` installs one.

2. Install the Homebrew prerequisites (from the [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) docs):

   ```sh
   sudo dnf group install development-tools
   sudo dnf install procps-ng curl file
   ```

3. Install Homebrew with its official installer, then add it to the current shell:

   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
   ```

4. Install chezmoi and apply the dotfiles. `chezmoi init` prompts for the projects directory and whether this is a work machine:

   ```sh
   brew install chezmoi
   chezmoi init --apply <repo-url>
   ```

5. Install the tools:

   ```sh
   brew bundle --file ~/.config/homebrew/Brewfile
   ```

6. Link `wsl.conf` into `/etc` and restart the distro. chezmoi only manages your home directory, so this step is manual:

   ```sh
   sudo ln -sf ~/.config/wsl/wsl.conf /etc/wsl.conf
   ```

   Then, from Windows (PowerShell):

   ```powershell
   wsl --shutdown
   ```

   `wsl.conf` is read when the distro starts, so changes only apply after it has fully stopped (WSL needs about 8 seconds, and `wsl --shutdown` stops every distro). To restart only this one, close all its shells, run `wsl --terminate <name>` and start it again. Check that the settings took effect, for example by confirming systemd is running with `systemctl list-unit-files --type=service`. If they didn't, copy the file with `sudo cp` instead of linking it, and copy it again after any change.

7. Start Zsh. It comes from Homebrew (the `Brewfile` installs it), so start it from your Windows Terminal profile (see below) or set it as your login shell.

#### Using WSL2 from Windows

Windows Terminal and Zed, both running on the Windows host, are the primary ways to work in the distro.

- **Windows Terminal:** open the distro in a Windows Terminal profile and start Homebrew Zsh from it, for example by setting the profile's command line to `wsl.exe -d <name> --cd ~ -e /home/linuxbrew/.linuxbrew/bin/zsh -l`. Inside the distro, `EDITOR` and `VISUAL` are `hx`.
- **Zed:** Zed on Windows opens folders in WSL natively. Use the `projects: open folder in wsl` action to open a Windows folder inside the distro, or `projects: open wsl` to pick the distro and then a folder that already lives in it.
- **Where things run:** Zed starts a headless server in the distro. Language servers, tasks and terminals run there, so they use the distro's Homebrew tools. Extensions installed locally are propagated to the server.
- **Settings:** Zed forwards your local user settings to the server, where the server's settings override them. chezmoi applies the same managed Zed settings inside the distro (`~/.config/zed/settings.json`), so both ends get them.
- **Limitations:** you can't open files from the distro's terminal by typing `zed`, which is a limitation of Zed's remote development, and Windows interop is disabled in `wsl.conf`. Use `hx` in the terminal, or open the folder from Zed.

#### WSL Configuration Files

| File | Lives in | Scope | Source in this repo |
| :--- | :--- | :--- | :--- |
| `wsl.conf` | `/etc/wsl.conf` inside the distro | This distro only | `dot_config/wsl/wsl.conf.tmpl`, applied to `~/.config/wsl/wsl.conf` and linked by hand |
| `.wslconfig` | `%UserProfile%\.wslconfig` on Windows | Global WSL2 VM settings | `dot_wslconfig`, applied by chezmoi on Windows |

- **`wsl.conf`:** enables systemd, sets the DrvFs automount options (`metadata,umask=22,fmask=11`), disables Windows interop and Windows `PATH` appending, and sets the default user to the account that ran chezmoi. With interop disabled, Windows executables such as `explorer.exe` can't be launched from the distro.
- **`.wslconfig`:** mostly commented-out examples, with `localhostforwarding=true` and `[experimental] sparseVhd=true` set.

### Windows (PowerShell 7)

Windows is configured natively with PowerShell 7 (`pwsh`), and is also the host for the [WSL2 Fedora](#wsl2-fedora) distro.

#### Prerequisites

- **PowerShell 7.4 or later:** the Windows `jj` aliases use `pwsh -CommandWithArgs`, which needs 7.4.
- **Developer Mode:** chezmoi needs it to create symlinks on Windows.
- **chezmoi and Git for Windows**, plus Windows OpenSSH: Git is pointed at `C:\Program Files\OpenSSH` for `ssh` and for commit signing.
- **Tools the profile uses:** `starship`, `zoxide`, `fzf`, `direnv`, `atuin`, `mise`, `eza`, `bat`, `fd`, `duf`, `dust`, `procs`, `btop` and `tldr`. The profile skips any that are missing, silently.

#### Windows-Specific Source Files

| Source | Target | Purpose |
| :--- | :--- | :--- |
| `dot_config/powershell/` | `~/.config/powershell/` | `pwsh` profile modules (below) |
| `documents/symlink_microsoft.powershell_profile.ps1.tmpl` | the `pwsh` profile | Points the `pwsh` profile at `~/.config/powershell/profile.ps1` |
| `appdata/roaming/symlink_dot_terraformrc` | Terraform CLI config under `%APPDATA%` | Links to `~/.terraformrc` |
| `appdata/roaming/symlink_zed.tmpl` | `%APPDATA%\Zed` | Links Zed's config directory to `~/.config/zed` |
| `dot_config/scoop/` | `~/.config/scoop/` | Scoop settings (merged into `config.json` by a modify-template) and `packages.json` |
| `dot_config/jj/conf.d/windows.toml` | `~/.config/jj/conf.d/windows.toml` | `pwsh` versions of the `jj` aliases that use `sh -c`, loaded only on Windows |
| `dot_wslconfig` | `~/.wslconfig` | Global WSL2 VM settings |

#### PowerShell Profile

- **Layout:** `profile.ps1` mirrors `.bashrc`. It loads `functions.ps1` and `env.ps1` and activates `mise` for every session, returns early for non-interactive sessions, and then loads `aliases.ps1`, `completions.ps1` and the tool hooks.
- **Interactive check:** a session counts as non-interactive when stdin is redirected or `pwsh` was started with `-File`, `-Command`, `-NonInteractive` or `-EncodedCommand`. This keeps aliases and the prompt out of scripts, including chezmoi's `pwsh -File` scripts. It is an approximation: abbreviated flags such as `-comm` are not recognised.
- **Helpers (`functions.ps1`):** `Test-Command` checks that an executable exists, and `Add-PathEntry` moves or adds an entry at the front of a path variable without creating duplicates.
- **Environment (`env.ps1`):** the four `XDG_*` variables under `~`, `EDITOR` and `VISUAL` set to `hx`, `TERM`, `GOPATH`, `GOTELEMETRY` and `HELIX_CONFIG_DIR`. `~\.local\bin` and `$GOPATH\bin` go at the front of `PATH`, and `~\scoop\modules` goes on `PSModulePath`. These variables only exist inside `pwsh` sessions, so anything launched from elsewhere needs them set separately at user scope.
- **Aliases (`aliases.ps1`):** the same replacements as the POSIX shells, written as functions because `pwsh` aliases cannot carry arguments. They shadow the built-in `cat`, `ls`, `ps` and `help`, and each built-in alias is only removed when its replacement is installed. The built-ins are still available as `Get-Content`, `Get-ChildItem`, `Get-Process` and `Get-Help`, which also keeps object pipelines working.
- **Completions (`completions.ps1`):** there is no Windows equivalent of Homebrew's `site-functions`, so each tool's generated completion script is cached under `$XDG_CACHE_HOME\pwsh\completions` and regenerated when the tool's executable is newer than the cache. The tool list is a table at the bottom of the file. Tools that aren't installed are skipped.
- **Tool hooks:** Starship, Zoxide, Direnv and Atuin, in that order. There is no Ghostty integration, because Ghostty isn't supported on Windows. Don't run `atuin setup`: it appends to your PowerShell profile, which here is a symlink into this repository.

#### Package Management (Scoop)

Scoop manages global tools on Windows. `~/.config/scoop/packages.json` is currently empty. When it is populated, install from it with:

```powershell
scoop import ~/.config/scoop/packages.json
```

`~/.config/scoop/config.json` is managed by a modify-template that sets the repository's Scoop settings and leaves any other keys alone.

#### Git, Jujutsu and Zed on Windows

- **Git:** a Windows-only block in `config.tmpl` sets `core.longpaths`, `core.fsmonitor`, `core.sshCommand` and `gpg.ssh.program` (both pointing at Windows OpenSSH) and `http.sslBackend = schannel`. Git aliases starting with `!` run through the `sh` that ships with Git for Windows, so they need no override.
- **Jujutsu:** `jj util exec` starts `sh` directly, and Git for Windows' `sh` is normally not on `PATH`. `conf.d/windows.toml` is loaded only on Windows (`--when.platforms = ["windows"]`) and overrides `fixup`, `publish`, `republish` and `ws` with `pwsh` versions.
- **Zed:** Zed reads its config from `%APPDATA%\Zed` on Windows and ignores `XDG_CONFIG_HOME`, so chezmoi symlinks that whole directory to `~/.config/zed`, where the settings are managed.

> [!WARNING]
> If `%APPDATA%\Zed` already exists as a real directory (Zed has been run on the machine), the first `chezmoi apply` replaces it with the symlink without prompting. Move or delete it first if it contains anything you want to keep, such as `keymap.json`, `tasks.json` or custom themes.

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
