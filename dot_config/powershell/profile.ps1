$profileDir = $PSScriptRoot

# Approximation of bash's `$-` check: not interactive when stdin is redirected or
# pwsh was started to run a command or script (including chezmoi's `pwsh -File`).
$interactive = [Environment]::UserInteractive -and
  -not [Console]::IsInputRedirected -and
  -not ([Environment]::GetCommandLineArgs() -match '^-(c|command|f|file|e|encodedcommand|noni|noninteractive)$')

# --- 1. All sessions ---------------------------------------------------------

# functions.ps1 holds helpers (Test-Command, Add-PathEntry) that env.ps1 and the
# mise block below need, so it loads first and in every session.
foreach ($module in 'functions', 'env') {
  $path = Join-Path $profileDir "$module.ps1"
  if (Test-Path $path) { . $path }
}

# mise: full hook when interactive, shims otherwise (same split as bashrc/zshrc)
if (Test-Command mise) {
  if ($interactive) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
  } else {
    (& mise activate pwsh --shims) | Out-String | Invoke-Expression
  }
}

# --- 2. Early return for non-interactive sessions ----------------------------

if (-not $interactive) { return }

# --- 3. Interactive only -----------------------------------------------------

foreach ($module in 'aliases', 'completions') {
  $path = Join-Path $profileDir "$module.ps1"
  if (Test-Path $path) { . $path }
}

# Tool hooks (order matters: Starship -> Zoxide -> Direnv -> Atuin)
if (Test-Command starship) { starship init powershell | Out-String | Invoke-Expression }
if (Test-Command zoxide) { zoxide init powershell | Out-String | Invoke-Expression }
if (Test-Command direnv) { direnv hook pwsh | Out-String | Invoke-Expression }
if (Test-Command atuin) { atuin init powershell | Out-String | Invoke-Expression }

Remove-Variable interactive, module, path -ErrorAction Ignore
