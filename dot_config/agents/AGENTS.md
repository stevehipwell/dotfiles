# Global Agent Instructions

## Version Control (Jujutsu)

- Repositories with a `.jj/` directory are managed with Jujutsu (`jj`) in colocated mode. A detached Git `HEAD` is normal and expected; do not attempt to "fix" it or switch branches.
- Do not run any VCS write commands (`jj` or `git` commits, checkouts, resets, stashes, rebases, or pushes) unless explicitly asked; working-copy edits are snapshotted automatically by `jj`.
- When inspecting workspace changes or history, prefer `jj status`, `jj diff`, and `jj log` over `git` equivalents so newly created files and change IDs are included.

## CLI & Environment

- Prefer terminal-based workflows. Use command-line tools when practical, and suggest a browser or GUI only when it is required or offers a clear advantage.
- Run commands non-interactively; avoid pagers (`--no-pager`) and interactive prompts.
- Prefer `rg` for text search, `fd` for file discovery, and `gh` for GitHub interactions.
- Use repo-configured task runners (`just`, `make`) and version shims (`mise`) when present.

## Engineering & Verification

- Do not modify code or other project files unless I explicitly request or approve changes. For questions and investigations, explain findings and propose changes without applying them.
- Before making requested changes, briefly explain what you intend to change and why. Afterward, explain the rationale, verification performed, and any material tradeoffs or limitations.
- Format and lint changes using the repo's existing tooling (`golangci-lint fmt`, `tofu fmt` / `terraform fmt`, `tflint`, etc.) before finishing.
- Run targeted tests covering modified behavior and verify third-party APIs against local dependencies or official docs rather than guessing.
- Keep diffs minimal and scoped to the task; avoid unsolicited refactoring or new dependencies.

## Safety Boundaries

- Do not modify files outside the active repository root unless explicitly instructed.
- Do not expose or commit secrets, tokens, or `.env` contents.
- Ask for confirmation before destructive operations or mutations against remote infrastructure and services.

## Communication

- Be concise and direct; omit introductory filler and redundant summaries of changes already visible in the diff.
- Call out assumptions, edge cases, or uncertainties explicitly.
