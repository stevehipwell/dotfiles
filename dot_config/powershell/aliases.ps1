# PowerShell aliases can't carry arguments, so these are functions. Aliases take
# precedence over functions, so each built-in alias is removed only when its
# replacement tool is available.

if (Test-Command bat) {
  Remove-Alias cat -Force -ErrorAction Ignore
  function cat { bat --style=auto --paging=never @args }
  function cap { bat --style=plain --paging=never @args }
}
if (Test-Command duf) { function df { duf @args } }
if (Test-Command dust) { function du { dust @args } }
if (Test-Command fd) { function find { fd @args } }
if (Test-Command tldr) { function help { tldr @args } }
if (Test-Command btop) { function top { btop @args } }
if (Test-Command procs) {
  Remove-Alias ps -Force -ErrorAction Ignore
  function ps { procs @args }
}
if (Test-Command eza) {
  Remove-Alias ls -Force -ErrorAction Ignore
  function ls { eza --group-directories-first @args }
  function la { eza --all --group-directories-first @args }
  function ll { eza --icons=auto --all --long --git @args }
  function lt { eza --tree --icons=auto --level=2 @args }
  function tree { eza --tree --icons=auto @args }
}
