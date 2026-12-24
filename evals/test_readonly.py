#!/usr/bin/env python3
"""Regression test: the openvisor agent must be read-only in config.

Asserts that agents/openvisor.md (or a path passed as argv[1]) denies
every write-capable capability, in either frontmatter dialect:

- OpenCode V2: `permissions:` list of {action, resource, effect: deny}
  covering edit, shell, subagent, and question.
- OpenCode V1: `permission:` map with edit/bash/task: deny.

It also fails if a `tools:` block enables a write tool, if the agent is
not a subagent, or if the prompt stops saying it never edits/delegates.
Config is the enforcement; the prompt checks are a tripwire against
someone weakening one without the other.

Usage: python3 evals/test_readonly.py [path/to/openvisor.md]
Exit 0 = read-only enforced, 1 = regression found.
"""

import re
import sys
from pathlib import Path

# action -> aliases across dialects
REQUIRED_DENY = {
    "edit": {"edit", "write"},
    "shell": {"shell", "bash"},
    "subagent": {"subagent", "task"},
    "question": {"question"},
}
WRITE_TOOLS = {"edit", "write", "bash", "shell", "task", "subagent"}


def frontmatter(text):
    text = text.lstrip("\ufeff").replace("\r\n", "\n")
    m = re.match(r"^---\n(.*?)\n---\n?", text, re.S)
    if not m:
        raise SystemExit("FAIL: no YAML frontmatter found")
    # Strip comment lines so a commented-out deny cannot pass the test.
    lines = [ln for ln in m.group(1).splitlines()
             if not ln.lstrip().startswith("#")]
    return "\n".join(lines), text[m.end():]


def v2_denied(fm):
    """Actions denied by a V2 permissions: list (resource '*').

    Field order inside a list item is not significant in YAML, so each
    item is parsed as a small map; a deny scoped to anything but '*'
    does not count.
    """
    denied = set()
    items = re.split(r"(?m)^\s*-\s+", fm)
    for item in items[1:]:
        fields = dict(re.findall(
            r"(?m)^\s*(action|resource|effect):\s*\"?([^\"\n]+?)\"?\s*$",
            item))
        if fields.get("effect") == "deny" and fields.get("resource") == "*":
            if "action" in fields:
                denied.add(fields["action"])
    return denied


def v1_denied(fm):
    """Actions denied by a V1 permission: map."""
    denied = set()
    m = re.search(r"^permission:\s*\n((?:[ \t]+.*\n?)+)", fm, re.M)
    if m:
        for action, effect in re.findall(
                r"^[ \t]+([\w-]+):\s*(\w+)\s*$", m.group(1), re.M):
            if effect == "deny":
                denied.add(action)
    return denied


def enabled_write_tools(fm):
    m = re.search(r"^tools:\s*\n((?:[ \t]+.*\n?)+)", fm, re.M)
    if not m:
        return set()
    enabled = set()
    for tool, value in re.findall(
            r"^[ \t]+([\w-]+):[ \t]*(\S.*)?$", m.group(1), re.M):
        if tool not in WRITE_TOOLS:
            continue
        v = (value or "").strip().lower()
        # true/yes/on/1 enable; an empty value means a nested map follows,
        # which also enables the tool. Only an explicit false/no/off/0
        # counts as disabled.
        if v not in ("false", "no", "off", "0"):
            enabled.add(tool)
    return enabled


def main():
    default = Path(__file__).resolve().parent.parent / "agents" / "openvisor.md"
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else default
    text = path.read_text()
    fm, body = frontmatter(text)
    failures = []

    if not re.search(r"^mode:\s*subagent\s*$", fm, re.M):
        failures.append("mode is not 'subagent'")

    denied = v2_denied(fm) | v1_denied(fm)
    for canonical, aliases in REQUIRED_DENY.items():
        # The README V1 swap includes question: deny, so require it in
        # both dialects; a config with neither block fails everything.
        if canonical == "question" and not (v2_denied(fm) or v1_denied(fm)):
            continue
        if not (denied & aliases):
            failures.append(
                f"{canonical} is not denied in config "
                f"(looked for {sorted(aliases)}, denied={sorted(denied)})")

    enabled = enabled_write_tools(fm)
    if enabled:
        failures.append(f"tools: enables write-capable tools {sorted(enabled)}")

    if not re.search(r"never (edit|execute)", body.lower()):
        failures.append("prompt no longer says it never edits/executes")
    if "do not delegate" not in body.lower():
        failures.append("prompt no longer forbids delegating further")

    if failures:
        for f in failures:
            print(f"FAIL: {f}")
        return 1
    print(f"OK: {path} is read-only in config "
          f"(denied: {', '.join(sorted(denied))})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
