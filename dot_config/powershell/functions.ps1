function Test-Command {
  param([Parameter(Mandatory)][string]$Name)
  [bool](Get-Command $Name -CommandType Application -ErrorAction Ignore)
}

# Moves (or adds) an entry to the front of a PATH-style variable. Idempotent,
# so nested sessions don't grow PATH.
function Add-PathEntry {
  param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Variable = 'PATH'
  )
  $separator = [IO.Path]::PathSeparator
  $current = [Environment]::GetEnvironmentVariable($Variable, 'Process')
  $entries = if ($current) { @($current -split [regex]::Escape($separator)) | Where-Object { $_ -ne $Path } } else { @() }
  [Environment]::SetEnvironmentVariable($Variable, ((@($Path) + $entries) -join $separator), 'Process')
}

function Invoke-Starship-PreCommand {
  $Host.UI.RawUI.WindowTitle = (Get-Location).Path.Replace($HOME, '~').Replace('\', '/')
}
