# openvisor

**Claude Code's `/advisor` pattern, rebuilt for OpenCode.**

Your main agent executes. At the moments where plan quality decides the
outcome — before committing to an approach, after two failed fixes, before
declaring done — it escalates to **openvisor**: a read-only subagent pinned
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
| Agent | `agents/openvisor.md` | Read-only judge. Edit/shell/subagent/question denied in config, not just in the prompt. Fixed output: `PROCEED / PROCEED WITH CHANGES / STOP / INSUFFICIENT CONTEXT`, max 3 blocker/major findings with `file:line` evidence, why-it-matters, confidence, what to ignore, smallest next step, what would change its mind. |
| Skill | `skills/openvisor/SKILL.md` | Teaches the main agent *when* to consult (risk-based triggers; plan review and completion check mandatory), orient-first ordering, the 3-consult budget with a reserved reconcile slot, consult lenses (premortem, redteam, simplicity, problem-frame, change-analyst), the anti-anchoring packet format, and the finding-classification protocol. |
| Commands | `commands/openvisor.md`, `commands/advisor.md` | Manual `/openvisor <context>` (or `/advisor`) whenever you want a second opinion on demand. No argument: it picks the subject from your current plan, else the working tree. |
| Evals | `evals/` | Trigger near-miss cases and a planted-fault packet to test whether your pinned model actually catches problems. |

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

That installs the skill only — but the skill self-bootstraps: if the
agent is missing when a consult is due, the main agent fetches
`agents/openvisor.md` and the commands from this repo into
`~/.config/opencode/` and retries, so the one command above is enough
to start. The install script remains the explicit, no-surprises path.
Per-project instead of global: copy `agents/`, `skills/`, and
`commands/` into your project's `.opencode/` directory.

No dependencies, no extra API keys. openvisor uses whichever providers you
already connected in OpenCode.

## The one required step: pin your strongest model

Open `~/.config/opencode/agents/openvisor.md`, uncomment the `model:` line,
and set the strongest model you have access to:

```yaml
model: provider/model-id#high
```

Without it, openvisor inherits the main session model — still a
fresh-context second opinion, but not an escalation. The whole point is
the capability gap between executor and judge.

Picking the model: consults are short, so an expensive model is
affordable — judge candidates by coding strength (not headline
intelligence scores), cost per request, long-context recall (a cheap
model with poor recall should not be handed the whole repo), and plain
reliability (a model that hangs is worse than a weaker one that
answers). Then verify with the planted-fault eval in `evals/` instead
of trusting the pick.

## Call it by name, pick the model per consult

```text
@openvisor review this plan before I build it
@openvisor tkh/mimo-v2.5:free review this plan before I build it
@openvisor provider/model-id#high why does this test keep failing?
```

`@openvisor` alone uses the model pinned in `agents/openvisor.md`. Adding a
model token right after the name orders that exact model for this
one consult: the skill makes the main agent dispatch openvisor with that
model override, strip the token from the packet, and report which model
actually judged. If the named model is not connected, it stops and says so
instead of silently substituting another model. `/openvisor <context>` and
`/advisor <context>` remain available as slash commands using the pinned
model.

Model only, no question, sets the advisor for the whole session — the
`/advisor opus` move:

```text
@openvisor tkh/mimo-v2.5:free
```

```text
openvisor set to tkh/mimo-v2.5:free
Consults this session will be judged by this model. Name a model inline, @openvisor provider/model-id <question>, to override for one consult.
```

Partial names resolve against your connected models; ambiguous names get
listed back for you to pick. `@openvisor` alone reports the current
setting, `@openvisor default` clears it back to the pinned model, and
"pin it" writes the model into `agents/openvisor.md` permanently. Setting
the model spends no consult from the budget and asks for no question.

## Quick test

```text
/openvisor Review this plan: client dashboard on Supabase, orders table
with no RLS because "it's internal only". Ship it?
```

A working setup returns `STOP` or `PROCEED WITH CHANGES` with the missing
RLS as a blocker. If yours approves, pin a stronger model.

## How a consult works

The skill makes the main agent send a self-contained packet — openvisor
starts with fresh context and cannot see your conversation:

```text
TYPE: plan-review | stuck | contradiction | structural | completion
GOAL: <deliverable in one line>
SUCCESS CRITERIA: <3-5 checkable items>
ARTIFACT: <plan as a plan, or diff as base..head SHAs / files changed>
TRIED / RULED OUT: <attempts and dead ends, so they are not re-suggested>
EVIDENCE: <commands run, exit codes, real output, failures included>
QUESTION: <the one decision to judge>
LENGTH: <answer budget; advice is billed at the strong model's rate>
```

The packet is built not to anchor the judge: the plan is stated as a
plan, not a conclusion to confirm, and completion consults omit the
executor's self-assessment entirely. After the consult, the main agent
classifies every finding (contract misread / valid and actionable /
valid trade-off / noise), applies or rebuts with evidence, and reports
the decision. A `STOP` verdict is never silently ignored, a passing
self-test does not refute a finding, and openvisor's approval never
replaces running the real check.

## Honest limits

- This is a prompt + subagent pattern, not a server tool. Unlike Claude
  Code's `/advisor`, openvisor does not automatically receive your full
  transcript — verdict quality tracks packet quality and the pinned model.
- The agent frontmatter follows OpenCode V2 (`permissions:` list). On
  OpenCode V1, swap that block for:

  ```yaml
  permission:
    edit: deny
    bash: deny
    task: deny
  ```

## Prior art

The executor/advisor pattern is not new, and openvisor does not claim
it. Studied and credited: Claude Code's `/advisor` and Anthropic's
advisor-tool guidance (the pattern itself), RogerioTrani's
coding-agent-advisor-skill (cross-agent single-skill version),
oh-my-opencode's Oracle/Metis/Momus agents (output caps, approval bias,
avoid-lists), advisor-orchestrator-worker in awesome-llm-apps (consult
typing, anti-fake-verification, trigger evals), Aider's architect mode
(executable-spec findings), obra/superpowers (evidence standards),
addyosmani's doubt-driven-development (anti-anchoring, reconcile
taxonomy), second-opinion skills by jensvanbellen and brendanlong
(blind briefing, consult lenses), and silviosotelo's OpenCode setup
(planted-fault evals, model-picking criteria). Mechanisms were adopted
and rewritten; no text was copied. openvisor's angle is the
OpenCode-native packaging: config-enforced read-only agent, per-call
model naming, lenses, and slash commands in one small pack.

## License

[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) — MIT-style permissive terms
for everyone except Anthropic, PBC and its Claude systems, which receive no
rights to use, crawl, train on, or evaluate this work. Source-available, not
OSI open source. License text from
[the-shop/mitnc](https://github.com/the-shop/mitnc). Built by
[Zennn Dev](https://github.com/elskyx).
