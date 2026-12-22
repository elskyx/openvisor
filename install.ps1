# openvisor installer for Windows (PowerShell)
# Copies the agent, skill, and commands into the global OpenCode config.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:USERPROFILE ".config\opencode"

# Older versions pinned the model inside the agent file, which is about to
# be overwritten. Read that pin first so it is reported, not lost.
$agent = Join-Path $dest "agents\openvisor.md"
$oldPin = $null
if (Test-Path $agent) {
  $found = Select-String -Path $agent -Pattern '^model:\s*["'']?([^"''\s]+)' | Select-Object -First 1
  if ($found) { $oldPin = $found.Matches[0].Groups[1].Value }
}

New-Item -ItemType Directory -Force `
  (Join-Path $dest "agents"), `
  (Join-Path $dest "skills\openvisor"), `
  (Join-Path $dest "commands") | Out-Null

Copy-Item (Join-Path $root "agents\openvisor.md") (Join-Path $dest "agents\") -Force
Copy-Item (Join-Path $root "skills\openvisor\SKILL.md") (Join-Path $dest "skills\openvisor\") -Force
Copy-Item (Join-Path $root "commands\openvisor.md") (Join-Path $dest "commands\") -Force
Copy-Item (Join-Path $root "commands\advisor.md") (Join-Path $dest "commands\") -Force

Write-Host "openvisor installed to $dest"
if ($oldPin) {
  Write-Host "Your old agent file pinned $oldPin. That line is gone, so move the pin to opencode.json."
}
$pin = if ($oldPin) { $oldPin } else { "provider/model-id" }
Write-Host "Next: pin your strongest model in $dest\opencode.json (or opencode.jsonc):"
Write-Host "  `"agents`": { `"openvisor`": { `"model`": `"$pin`" } }"
