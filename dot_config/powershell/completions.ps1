# Completions for native tools. Bash and Zsh get these from Homebrew's
# site-functions, which has no Windows equivalent, so each tool's generated
# completion script is cached under $XDG_CACHE_HOME and regenerated when the
# tool's executable is newer than the cache. This avoids spawning a process per
# tool on every shell start.

function Get-ToolCompletionPath {
  param(
    [Parameter(Mandatory)][string]$Tool,
    [Parameter(Mandatory)][string[]]$Arguments
  )
  $command = Get-Command $Tool -CommandType Application -ErrorAction Ignore
  if (-not $command) { return }

  $cacheDir = Join-Path $Env:XDG_CACHE_HOME 'pwsh\completions'
  $cacheFile = Join-Path $cacheDir "$Tool.ps1"
  $stale = -not (Test-Path $cacheFile) -or
    (Get-Item $cacheFile).LastWriteTimeUtc -lt (Get-Item $command.Source).LastWriteTimeUtc
  if ($stale) {
    $script = & $command.Source @Arguments 2>$null | Out-String
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($script)) { return }
    New-Item -ItemType Directory -Path $cacheDir -Force | Out-Null
    Set-Content -Path $cacheFile -Value $script -Encoding utf8NoBOM
  }
  $cacheFile
}

# Tools that aren't installed are skipped
$completions = [ordered]@{
  # chezmoi = 'completion', 'powershell'
  # gh = 'completion', '-s', 'powershell'
  # helm = 'completion', 'powershell'
  # kubectl = 'completion', 'powershell'
  # kind = 'completion', 'powershell'
  # k9s = 'completion', 'powershell'
  # kustomize = 'completion', 'powershell'
  # cosign = 'completion', 'powershell'
  # "golangci-lint" = 'completion', 'powershell'
  # goreleaser = 'completion', 'powershell'
  # hugo = 'completion', 'powershell'
  # just = '--completions', 'powershell'
  # jj = 'util', 'completion', 'powershell'
  # rustup = 'completions', 'powershell'
  # tailscale = 'completion', 'powershell'
  # starship = 'completions', 'powershell'
  # atuin = 'gen-completions', '--shell', 'powershell'
}

# Dot-sourced here, not inside the helper, so anything the scripts define stays global
foreach ($tool in $completions.Keys) {
  $file = Get-ToolCompletionPath -Tool $tool -Arguments $completions[$tool]
  if ($file) { . $file }
}

Remove-Variable completions, tool, file -ErrorAction Ignore
