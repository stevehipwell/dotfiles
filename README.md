# Dotfiles

Cross-platform development environment managed with [chezmoi](https://www.chezmoi.io/). The primary target is Bluefin Dakota with Fedora on WSL2 and native Windows also supported.

The configuration provides consistent shell, editor, version-control and developer-tool defaults across these environments. On Linux Zsh is preferred for interactive shells with Bash preferred for scripting; Windows is configured for PowerShell. Mitos (`ms`) is used as the terminal editor, Zed as the GUI editor, and Jujutsu (`jj`) colocated with Git is used for version control. OS package managers such as DNF and WinGet should be used sparingly with Homebrew (`brew`) on Linux and Scoop (`scoop`) on Windows being the preferred package managers for system tools. For workspace tool Mise (`mise`) is the preffereld package manager, with `just` used for task automation.

## Setup

### Bluefin Dakota

1. Install chezmoi and initialize the repository:

   ```sh
   chezmoi init --apply https://github.com/stevehipwell/dotfiles.git
   ```

   The first run asks for the projects directory and whether this is a work machine.

2. Install the tools:

   ```sh
   brew bundle --file ~/.config/homebrew/Brewfile
   ```

3. Open Ghostty to start the configured shell.

### Fedora on WSL2

1. Install a Fedora distribution with `wsl --install <name>`.

2. Install Homebrew's prerequisites and Homebrew itself, following the [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) instructions.

3. Initialize chezmoi as above, then install tools:

   ```sh
   brew bundle --file ~/.config/homebrew/Brewfile
   ```

4. Link the managed WSL configuration into `/etc` and restart the distribution. chezmoi only manages files in your home directory:

   ```sh
   sudo ln -sf ~/.config/wsl/wsl.conf /etc/wsl.conf
   ```

   From Windows, run `wsl --shutdown` and start the distribution again for the change to take effect.

### Windows

Use PowerShell 7.4 or later, enable Developer Mode so chezmoi can create symlinks, and install Git for Windows and Windows OpenSSH. Then initialize chezmoi:

```powershell
chezmoi init --apply https://github.com/stevehipwell/dotfiles.git
```

## SSH keys and agent

The dotfiles configure SSH signing and remote access, but do not create keys or start an SSH agent. Set these up after initialization and before your first commit or push:

1. Generate `~/.ssh/id_ed25519` with `ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519`; on work machines, also generate `~/.ssh/lnrisk_ed25519`. Protect each key with a passphrase.
2. Add each public key to GitHub as both an authentication key and a signing key.
3. Ensure a platform SSH agent is running, then load the key with `ssh-add ~/.ssh/id_ed25519` (and the work key when applicable).

Use the HTTPS URL for the initial setup if you do not yet have SSH access. Once your key is registered, switch the chezmoi source repository's `origin` to SSH:

```sh
chezmoi cd
git remote set-url origin git@github.com:stevehipwell/dotfiles.git
```

On Windows, use the Windows OpenSSH agent. On Linux, use the agent provided by your desktop session or a systemd user service.

## Everyday use

```sh
chezmoi update  # fetch changes and apply them
chezmoi diff    # preview pending changes
chezmoi apply   # apply the current source state
```

Edit managed files with `chezmoi edit --apply <target>`. To bring direct edits back into the source, run `chezmoi re-add`. Add new files with `chezmoi add <target>`; use `--template` when the file needs machine-specific values.

Changes are committed and published manually. `chezmoi cd` opens the source directory; use `jj` or Git there to review and commit, then publish or push.

## Development

Run the repository's formatting and lint checks with:

```sh
just check
```

Run `just` to see the available formatting, linting and individual check targets.
