# openvisor installer for Windows (PowerShell)
# Copies the agent, skill, and commands into the global OpenCode config.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$configHome = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $env:USERPROFILE ".config" }
$dest = Join-Path $configHome "opencode"

New-Item -ItemType Directory -Force `
  (Join-Path $dest "agents"), `
  (Join-Path $dest "skills\openvisor"), `
  (Join-Path $dest "commands") | Out-Null

$agentDst = Join-Path $dest "agents\openvisor.md"
$keptAgent = Test-Path $agentDst
if ($keptAgent) {
  Write-Host "Keeping existing $agentDst (model pin preserved)."
  Write-Host "Delete it first if you want the shipped version instead."
} else {
  Copy-Item (Join-Path $root "agents\openvisor.md") (Join-Path $dest "agents\") -Force
}
Copy-Item (Join-Path $root "skills\openvisor\SKILL.md") (Join-Path $dest "skills\openvisor\") -Force
Copy-Item (Join-Path $root "commands\openvisor.md") (Join-Path $dest "commands\") -Force
Copy-Item (Join-Path $root "commands\advisor.md") (Join-Path $dest "commands\") -Force

Write-Host "openvisor installed to $dest"
if (-not (Test-Path $agentDst) -or -not $keptAgent) {
  Write-Host "Next: uncomment the model: line in $dest\agents\openvisor.md and pin your strongest model."
}
