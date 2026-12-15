# Requires Add-PathEntry from functions.ps1

$Env:XDG_CONFIG_HOME = "${HOME}\.config"
$Env:XDG_CACHE_HOME = "${HOME}\.cache"
$Env:XDG_DATA_HOME = "${HOME}\.local\share"
$Env:XDG_STATE_HOME = "${HOME}\.local\state"

$Env:EDITOR = "ms"
$Env:VISUAL = "ms"
$Env:TERM = "xterm-256color"

$Env:GOTELEMETRY = "local"

$Env:GOPATH = "${HOME}\go"
$Env:JJ_CONFIG = "${Env:XDG_CONFIG_HOME}\jj"
$ENV:KREW_ROOT = "${HOME}\.krew"
$Env:K9S_CONFIG_DIR = "${Env:XDG_CONFIG_HOME}\k9s"
$ENV:REX_CONFIG = "${Env:XDG_CONFIG_HOME}\rex\init.lua"
$ENV:ZELLIJ_CONFIG_DIR = "${Env:XDG_CONFIG_HOME}\zellij"

$Env:COPILOT_HOME = "${Env:XDG_CONFIG_HOME}\copilot"
$Env:COPILOT_CUSTOM_INSTRUCTIONS_DIRS = "${Env:XDG_CONFIG_HOME}\agents"

# Last call ends up first: GOPATH\bin, then .local\bin, then the rest
Add-PathEntry -Path "${HOME}\.local\bin"
Add-PathEntry -Path "${Env:GOPATH}\bin"
Add-PathEntry -Path "${HOME}\scoop\modules" -Variable PSModulePath
