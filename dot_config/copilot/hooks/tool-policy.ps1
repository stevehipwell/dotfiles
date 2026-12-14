#!/usr/bin/env pwsh
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Decision {
    param(
        [Parameter(Mandatory)]
        [string]$Decision,
        [Parameter(Mandatory)]
        [string]$Reason
    )

    [pscustomobject]@{
        permissionDecision       = $Decision
        permissionDecisionReason = $Reason
    } | ConvertTo-Json -Compress
    exit 0
}

function Test-UnsafeSyntax {
    param(
        [Parameter(Mandatory)]
        [string]$Src
    )

    if ($Src.Contains("`n") -or $Src.Contains("`r")) {
        return $true
    }

    $quote = [char]0
    for ($i = 0; $i -lt $Src.Length; $i++) {
        $ch = $Src[$i]
        if ($quote -ne [char]0) {
            if ($ch -eq $quote) {
                $quote = [char]0
            } elseif ($quote -eq '"') {
                if ($ch -eq '\') {
                    if (($i + 1) -lt $Src.Length) {
                        $i++
                    } else {
                        return $true
                    }
                } elseif ($ch -in @('$', '`')) {
                    return $true
                }
            }
        } else {
            if ($ch -eq "'" -or $ch -eq '"') {
                $quote = $ch
            } elseif ($ch -eq '\') {
                if (($i + 1) -lt $Src.Length) {
                    $i++
                } else {
                    return $true
                }
            } elseif ($ch -in @('$', '`', '{', '}', '<', '>', '(', ')')) {
                return $true
            }
        }
    }

    return ($quote -ne [char]0)
}

function Split-CommandSegments {
    param(
        [Parameter(Mandatory)]
        [string]$Src
    )

    $segments = [System.Collections.Generic.List[string]]::new()
    $sb = [System.Text.StringBuilder]::new()
    $quote = [char]0

    for ($i = 0; $i -lt $Src.Length; $i++) {
        $ch = $Src[$i]
        $next = if (($i + 1) -lt $Src.Length) { $Src[$i + 1] } else { [char]0 }

        if ($quote -ne [char]0) {
            [void]$sb.Append($ch)
            if ($ch -eq $quote) {
                $quote = [char]0
            } elseif ($quote -eq '"' -and $ch -eq '\' -and ($i + 1) -lt $Src.Length) {
                [void]$sb.Append($next)
                $i++
            }
        } else {
            if ($ch -eq "'" -or $ch -eq '"') {
                $quote = $ch
                [void]$sb.Append($ch)
            } elseif ($ch -eq '\') {
                if (($i + 1) -lt $Src.Length) {
                    [void]$sb.Append($ch)
                    [void]$sb.Append($next)
                    $i++
                } else {
                    Write-Decision -Decision 'ask' -Reason 'Trailing escape requires approval'
                }
            } elseif ($ch -eq ';' -or $ch -eq '|') {
                $segments.Add($sb.ToString())
                [void]$sb.Clear()
                if ($ch -eq '|' -and $next -eq '|') {
                    $i++
                }
            } elseif ($ch -eq '&') {
                if ($next -eq '&') {
                    $segments.Add($sb.ToString())
                    [void]$sb.Clear()
                    $i++
                } else {
                    Write-Decision -Decision 'ask' -Reason 'Background operator requires approval'
                }
            } else {
                [void]$sb.Append($ch)
            }
        }
    }

    $segments.Add($sb.ToString())
    return ,$segments
}

function Split-SegmentTokens {
    param(
        [Parameter(Mandatory)]
        [string]$Segment
    )

    $tokens = [System.Collections.Generic.List[string]]::new()
    $sb = [System.Text.StringBuilder]::new()
    $quote = [char]0
    $hasTok = $false

    for ($i = 0; $i -lt $Segment.Length; $i++) {
        $ch = $Segment[$i]
        if ($quote -ne [char]0) {
            if ($ch -eq $quote) {
                $quote = [char]0
                $hasTok = $true
            } elseif ($quote -eq '"' -and $ch -eq '\' -and ($i + 1) -lt $Segment.Length) {
                $i++
                [void]$sb.Append($Segment[$i])
                $hasTok = $true
            } else {
                [void]$sb.Append($ch)
                $hasTok = $true
            }
        } else {
            if ($ch -eq "'" -or $ch -eq '"') {
                $quote = $ch
                $hasTok = $true
            } elseif ($ch -eq '\') {
                if (($i + 1) -lt $Segment.Length) {
                    $i++
                    [void]$sb.Append($Segment[$i])
                    $hasTok = $true
                } else {
                    Write-Decision -Decision 'ask' -Reason 'Trailing escape requires approval'
                }
            } elseif ([char]::IsWhiteSpace($ch)) {
                if ($hasTok) {
                    $tokens.Add($sb.ToString())
                    [void]$sb.Clear()
                    $hasTok = $false
                }
            } else {
                [void]$sb.Append($ch)
                $hasTok = $true
            }
        }
    }

    if ($quote -ne [char]0) {
        Write-Decision -Decision 'ask' -Reason 'Unclosed quote requires approval'
    }
    if ($hasTok) {
        $tokens.Add($sb.ToString())
    }
    return ,$tokens
}

$copilotDir = if (-not [string]::IsNullOrWhiteSpace($env:COPILOT_HOME)) {
    $env:COPILOT_HOME.TrimEnd('\', '/')
} else {
    Join-Path $HOME '.copilot'
}
$configPath = Join-Path $copilotDir 'tool-policy.json'

if (-not (Test-Path -LiteralPath $configPath)) {
    exit 1
}

$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
if ($null -eq $config) {
    exit 1
}

$rawInput = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($rawInput)) {
    exit 1
}

$payload = $rawInput | ConvertFrom-Json
$toolName = if ($payload.PSObject.Properties['toolName']) {
    [string]$payload.toolName
} elseif ($payload.PSObject.Properties['tool_name']) {
    [string]$payload.tool_name
} else {
    ''
}

if ([string]::IsNullOrWhiteSpace($toolName)) {
    exit 1
}

$allowTools = if ($config.PSObject.Properties['allowTools'] -and $null -ne $config.allowTools) {
    @($config.allowTools)
} else {
    @()
}

if ($allowTools -contains $toolName) {
    Write-Decision -Decision 'allow' -Reason "Tool allowed by policy: $toolName"
}

if ($toolName -notin @('bash', 'shell', 'powershell')) {
    Write-Decision -Decision 'ask' -Reason "Approval required for tool: $toolName"
}

$rawArgs = if ($payload.PSObject.Properties['toolArgs']) {
    $payload.toolArgs
} elseif ($payload.PSObject.Properties['tool_input']) {
    $payload.tool_input
} else {
    $null
}

$cmd = ''
if ($rawArgs -is [string]) {
    $parsedArgs = $rawArgs | ConvertFrom-Json
    if ($null -ne $parsedArgs -and $parsedArgs.PSObject.Properties['command']) {
        $cmd = [string]$parsedArgs.command
    }
} elseif ($null -ne $rawArgs -and $rawArgs.PSObject.Properties['command']) {
    $cmd = [string]$rawArgs.command
}

if ([string]::IsNullOrWhiteSpace($cmd)) {
    Write-Decision -Decision 'ask' -Reason 'Empty command requires approval'
}

if (Test-UnsafeSyntax -Src $cmd) {
    Write-Decision -Decision 'ask' -Reason 'Shell expansion, multiline command, subshell, or redirection requires approval'
}

$allowCommands = if ($config.PSObject.Properties['allowCommands'] -and $null -ne $config.allowCommands) {
    $config.allowCommands
} else {
    [pscustomobject]@{}
}

$segments = Split-CommandSegments -Src $cmd
foreach ($seg in $segments) {
    $trimmed = $seg.Trim()
    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        Write-Decision -Decision 'ask' -Reason 'Empty command segment requires approval'
    }

    $tokens = Split-SegmentTokens -Segment $trimmed
    if ($tokens.Count -eq 0) {
        Write-Decision -Decision 'ask' -Reason 'Empty command segment requires approval'
    }

    $idx = 0
    while ($idx -lt $tokens.Count -and $tokens[$idx] -match '^[A-Za-z_][A-Za-z0-9_]*=') {
        $idx++
    }
    if ($idx -ge $tokens.Count) {
        Write-Decision -Decision 'ask' -Reason "Assignment-only segment requires approval: $trimmed"
    }

    $bin = $tokens[$idx]
    if (-not $allowCommands.PSObject.Properties[$bin]) {
        Write-Decision -Decision 'ask' -Reason "Command not in allowlist: $trimmed"
    }

    $rule = $allowCommands.$bin
    if ($rule.PSObject.Properties['anyArgs'] -and $rule.anyArgs -eq $true) {
        continue
    }

    $subcmd = $null
    for ($j = $idx + 1; $j -lt $tokens.Count; $j++) {
        if ($tokens[$j] -eq '--') {
            break
        }
        if (-not $tokens[$j].StartsWith('-')) {
            $subcmd = $tokens[$j]
            break
        }
    }

    $subcommands = if ($rule.PSObject.Properties['subcommands'] -and $null -ne $rule.subcommands) {
        @($rule.subcommands)
    } else {
        @()
    }

    if ([string]::IsNullOrWhiteSpace($subcmd) -or ($subcommands -notcontains $subcmd)) {
        Write-Decision -Decision 'ask' -Reason "Command not in allowlist: $trimmed"
    }
}

Write-Decision -Decision 'allow' -Reason 'Command matched allowlist'
