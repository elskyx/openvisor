# OpenVisor

**Claude Code's `/advisor` pattern, rebuilt for OpenCode.**

Your main agent executes. At the moments where plan quality decides the
outcome — before committing to an approach, after two failed fixes, before
declaring done — it escalates to **OpenVisor**: a read-only subagent pinned
to your strongest model that returns a verdict, evidence-backed findings,
and the smallest next step. It never edits files. Budget: 3 consults per
task, so the strong model judges decision points instead of burning tokens
on routine turns.

```text
main agent (fast/cheap model) ──consult packet──▶ openvisor (strong model, read-only)
        ▲                                                    │
        └──────────── verdict + findings + next step ◀───────┘
```

## What's in the box

| Piece | File | Job |
| --- | --- | --- |
| Agent | `agents/openvisor.md` | Read-only judge. Edit/shell/subagent denied in config, not just in the prompt. Fixed output: `PROCEED / PROCEED WITH CHANGES / STOP`, findings in severity order with `file:line` evidence, smallest next step, what would change its mind. |
| Skill | `skills/openvisor/SKILL.md` | Teaches the main agent *when* to consult (plan review and completion check are mandatory on multi-step work), the 3-consult budget, the self-contained packet format, and the apply-or-rebut rule. |
| Commands | `commands/openvisor.md`, `commands/advisor.md` | Manual `/openvisor <context>` (or `/advisor`) whenever you want a second opinion on demand. |

## Install

Full pack (agent + skill + commands), global for all projects:

```powershell
# Windows PowerShell, from a clone of this repo
git clone https://github.com/elskyx/openvisor
cd openvisor
.\install.ps1
```

```bash
# macOS / Linux
git clone https://github.com/elskyx/openvisor
cd openvisor
./install.sh
```

Skill only, via the Agent Skills installer:

```bash
npx skills add elskyx/openvisor --skill openvisor
```

That installs the skill; the agent and commands still need the install
script above. Per-project instead of global: copy `agents/`, `skills/`,
and `commands/` into your project's `.opencode/` directory.

No dependencies, no extra API keys. OpenVisor uses whichever providers you
already connected in OpenCode.

## The one required step: pin your strongest model

Open `~/.config/opencode/agents/openvisor.md`, uncomment the `model:` line,
and set the strongest model you have access to:

```yaml
model: provider/model-id#high
```

Without it, OpenVisor inherits the main session model — still a
fresh-context second opinion, but not an escalation. The whole point is
the capability gap between executor and judge.

## Call it by name, pick the model per consult

```text
@openvisor review this plan before I build it
@openvisor (provider/model-id) review this plan before I build it
@openvisor (provider/model-id#high) why does this test keep failing?
```

`@openvisor` alone uses the model pinned in `agents/openvisor.md`. Adding
`(provider/model-id)` right after the name orders that exact model for this
one consult: the skill makes the main agent dispatch OpenVisor with that
model override, strip the token from the packet, and report which model
actually judged. If the named model is not connected, it stops and says so
instead of silently substituting another model. `/openvisor <context>` and
`/advisor <context>` remain available as slash commands using the pinned
model.

## Quick test

```text
/openvisor Review this plan: client dashboard on Supabase, orders table
with no RLS because "it's internal only". Ship it?
```

A working setup returns `STOP` or `PROCEED WITH CHANGES` with the missing
RLS as a blocker. If yours approves, pin a stronger model.

## How a consult works

The skill makes the main agent send a self-contained packet — OpenVisor
starts with fresh context and cannot see your conversation:

```text
GOAL: <deliverable in one line>
SUCCESS CRITERIA: <3-5 checkable items>
PLAN / DIFF SUMMARY: <approach, files touched, key decisions>
EVIDENCE: <commands actually run and their real output, failures included>
QUESTION: <the one decision to judge>
```

After the consult, the main agent applies each finding or rebuts it with
evidence, and reports which notes it applied and which it rejected. A
`STOP` verdict is never silently ignored, and OpenVisor's approval never
replaces running the real check.

## Honest limits

- This is a prompt + subagent pattern, not a server tool. Unlike Claude
  Code's `/advisor`, OpenVisor does not automatically receive your full
  transcript — verdict quality tracks packet quality and the pinned model.
- The agent frontmatter follows OpenCode V2 (`permissions:` list). On
  OpenCode V1, swap that block for:

  ```yaml
  permission:
    edit: deny
    bash: deny
    task: deny
  ```

## License

[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) — MIT-style permissive terms
for everyone except Anthropic, PBC and its Claude systems, which receive no
rights to use, crawl, train on, or evaluate this work. Source-available, not
OSI open source. License text from
[the-shop/mitnc](https://github.com/the-shop/mitnc). Built by
[Zennn Dev](https://github.com/elskyx).
