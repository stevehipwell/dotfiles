# Dotfiles Agent Instructions

## Chezmoi

- Edit chezmoi source files in this checkout, not the live files they manage. Preserve filename prefixes such as `dot_`, `private_`, and `symlink_`, and preserve `.tmpl` suffixes unless changing how chezmoi manages the file is intentional.
- Keep repo-only files, including this `AGENTS.md`, in `.chezmoiignore.tmpl` so they aren't deployed to the home directory.
- Preview deployment with `chezmoi --source "$PWD" diff` from the repo root. Do not run `chezmoi apply`, `chezmoi update`, or `chezmoi re-add` unless explicitly asked.

## Platforms and Verification

- Preserve support for Bluefin Dakota, Fedora on WSL2, and native Windows. Check whether a change affects platform or work-machine conditions in the templates or `.chezmoiignore.tmpl`.
- Use the relevant `just` recipe for focused validation and `just check` for the full formatting and lint suite. When changing a template, verify its rendered output and call out any affected platform branches you couldn't check.
