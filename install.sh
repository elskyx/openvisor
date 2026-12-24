#!/usr/bin/env bash
# openvisor installer for macOS / Linux
# Copies the agent, skill, and commands into the global OpenCode config.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"

mkdir -p "$dest/agents" "$dest/skills/openvisor" "$dest/commands"
kept_agent=0
if [ -e "$dest/agents/openvisor.md" ]; then
  kept_agent=1
  echo "Keeping existing $dest/agents/openvisor.md (model pin preserved)."
  echo "Delete it first if you want the shipped version instead."
else
  cp "$root/agents/openvisor.md" "$dest/agents/"
fi
cp "$root/skills/openvisor/SKILL.md" "$dest/skills/openvisor/"
cp "$root/commands/openvisor.md" "$root/commands/advisor.md" "$dest/commands/"

echo "openvisor installed to $dest"
if [ "$kept_agent" -eq 0 ]; then
  echo "Next: uncomment the model: line in $dest/agents/openvisor.md and pin your strongest model."
fi
