# openvisor installer for Windows (PowerShell)
# Copies the agent, skill, and commands into the global OpenCode config.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:USERPROFILE ".config\opencode"

New-Item -ItemType Directory -Force `
  (Join-Path $dest "agents"), `
  (Join-Path $dest "skills\openvisor"), `
  (Join-Path $dest "commands") | Out-Null

Copy-Item (Join-Path $root "agents\openvisor.md") (Join-Path $dest "agents\") -Force
Copy-Item (Join-Path $root "skills\openvisor\SKILL.md") (Join-Path $dest "skills\openvisor\") -Force
Copy-Item (Join-Path $root "commands\openvisor.md") (Join-Path $dest "commands\") -Force
Copy-Item (Join-Path $root "commands\advisor.md") (Join-Path $dest "commands\") -Force

Write-Host "openvisor installed to $dest"
Write-Host "Next: uncomment the model: line in $dest\agents\openvisor.md and pin your strongest model."
