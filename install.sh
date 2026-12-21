#!/usr/bin/env bash
# openvisor installer for macOS / Linux
# Copies the agent, skill, and commands into the global OpenCode config.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"

mkdir -p "$dest/agents" "$dest/skills/openvisor" "$dest/commands"
cp "$root/agents/openvisor.md" "$dest/agents/"
cp "$root/skills/openvisor/SKILL.md" "$dest/skills/openvisor/"
cp "$root/commands/openvisor.md" "$root/commands/advisor.md" "$dest/commands/"

echo "openvisor installed to $dest"
echo "Next: uncomment the model: line in $dest/agents/openvisor.md and pin your strongest model."
