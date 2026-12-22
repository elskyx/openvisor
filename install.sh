#!/usr/bin/env bash
# openvisor installer for macOS / Linux
# Copies the agent, skill, and commands into the global OpenCode config.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"

# Older versions pinned the model inside the agent file, which is about to
# be overwritten. Read that pin first so it is reported, not lost.
old_pin=""
if [ -f "$dest/agents/openvisor.md" ]; then
  old_pin="$(awk '$1 == "model:" { gsub(/["\047\r]/, "", $2); print $2; exit }' "$dest/agents/openvisor.md")"
fi

mkdir -p "$dest/agents" "$dest/skills/openvisor" "$dest/commands"
cp "$root/agents/openvisor.md" "$dest/agents/"
cp "$root/skills/openvisor/SKILL.md" "$dest/skills/openvisor/"
cp "$root/commands/openvisor.md" "$root/commands/advisor.md" "$dest/commands/"

echo "openvisor installed to $dest"
if [ -n "$old_pin" ]; then
  echo "Your old agent file pinned $old_pin. That line is gone, so move the pin to opencode.json."
fi
echo "Next: pin your strongest model in $dest/opencode.json (or opencode.jsonc):"
echo "  \"agents\": { \"openvisor\": { \"model\": \"${old_pin:-provider/model-id}\" } }"
