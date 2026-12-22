<div align="center">

<img src="assets/banner.svg" alt="openvisor — Claude Code's /advisor pattern, rebuilt for OpenCode" width="100%">

<br>

[![License: MIT](https://img.shields.io/badge/license-MIT-f5b544?style=flat-square)](LICENSE)
[![OpenCode](https://img.shields.io/badge/OpenCode-skill%20%2B%20agent-263645?style=flat-square)](https://opencode.ai)
[![Agent Skills](https://img.shields.io/badge/install-npx%20skills-263645?style=flat-square)](#install)
[![Zero dependencies](https://img.shields.io/badge/dependencies-zero-263645?style=flat-square)](#install)

**Your fast model does the work. Your strongest model judges the decisions.**

[Install](#install) · [Call it](#call-it-by-name) · [How it works](#how-a-consult-works) · [Lenses](#lenses) · [Evals](#test-your-setup) · [Prior art](#prior-art)

</div>

---

Your main agent executes. At the moments where plan quality decides the
outcome — before committing to an approach, after two failed fixes, before
declaring done — it escalates to **openvisor**: a read-only subagent pinned
to your strongest model that returns a verdict, evidence-backed findings,
and the smallest next step. It never edits files. Budget: **3 consults per
task**, so the strong model judges decision points instead of burning
tokens on routine turns.

```text
> @openvisor tkh/mimo-v2.5:free
openvisor set to tkh/mimo-v2.5:free

> build the client orders dashboard on Supabase
  main agent orients, then consults before committing…

  openvisor ── Verdict: STOP — the plan cannot satisfy "clients see
  only their own orders". RLS is disabled and the frontend filter is
  not access control. Smallest next step: enable RLS, add a
  client_id = auth.uid() policy, retest with a second account.
```

## Why

| Without an advisor | With openvisor |
| --- | --- |
| Strong model on every turn, or weak model on every decision | Cheap executor for the work, strong judge for the calls that matter |
| Agent grades its own homework | Fresh-context reviewer that cannot edit, only judge |
| "Looks done" | Blind completion consult: criteria, diff, and fresh evidence |
| Advice anchored on the executor's conclusion | Anti-anchoring packet; the plan is stated as a plan |
| Unbounded second-guessing | Hard budget: 3 consults, one slot reserved for reconcile |

## What's in the box

| Piece | File | Job |
| --- | --- | --- |
| **Agent** | [`agents/openvisor.md`](agents/openvisor.md) | Read-only judge. Everything except `read`, `glob`, and `grep` is denied **in config**, MCP tools included, not just in the prompt. Verdict: `PROCEED / PROCEED WITH CHANGES / STOP / INSUFFICIENT CONTEXT`, max 3 blocker/major findings with `file:line` evidence, why-it-matters, confidence, what to ignore, smallest next step. |
| **Skill** | [`skills/openvisor/SKILL.md`](skills/openvisor/SKILL.md) | Teaches the main agent *when* to consult: risk-based triggers, orient-first, the 3-consult budget, lenses, the anti-anchoring packet, finding classification. Procedure card up top for weaker models. |
| **Commands** | [`commands/`](commands/) | `/openvisor <context>` and `/advisor <context>` on demand. They run in your session, so the main agent builds the packet from the conversation. No argument: picks the subject from your current plan, else the working tree. |
| **Evals** | [`evals/`](evals/) | Trigger near-miss cases + a planted-fault packet to test whether your pinned model actually catches problems. |

## Install

**One command** (skill; it self-bootstraps the agent + commands on first
consult if they are missing):

```bash
npx skills add elskyx/openvisor --skill openvisor
```

**Full pack, explicit** (agent + skill + commands, global):

```powershell
# Windows PowerShell
git clone https://github.com/elskyx/openvisor; cd openvisor
$dest = "$HOME\.config\opencode"
New-Item -ItemType Directory -Force "$dest\agents", "$dest\commands", "$dest\skills" | Out-Null
Copy-Item agents\*.md "$dest\agents" -Force
Copy-Item commands\*.md "$dest\commands" -Force
Copy-Item skills\openvisor "$dest\skills" -Recurse -Force
```

```bash
# macOS / Linux
git clone https://github.com/elskyx/openvisor && cd openvisor && bash install.sh
```

Windows blocks `.ps1` files by default, so the lines above copy the files
directly. `.\install.ps1` does the same where scripts are allowed. To
update, pull and install again: the agent file is overwritten, your
`opencode.json` is not touched.

Per-project instead of global: copy `agents/`, `skills/`, and `commands/`
into your project's `.opencode/` directory. No dependencies, no extra API
keys — openvisor uses whichever providers you already connected in
OpenCode.

### The one required step: pin your strongest model

Add this to `~/.config/opencode/opencode.json` (or `opencode.jsonc`) with
the strongest model you have. Include the provider: OpenCode ignores a pin
without one and shows no error. `#high` is an optional variant:

```json
{
  "agents": {
    "openvisor": { "model": "provider/model-id#high" }
  }
}
```

Without it, openvisor inherits the main session model — still a
fresh-context second opinion, but not an escalation. The whole point is
the capability gap between executor and judge. Pick by coding strength
(not headline intelligence scores), cost per request (consults are short,
so an expensive model is affordable), long-context recall, and plain
reliability. Then verify with the [planted-fault eval](#test-your-setup)
instead of trusting the pick.

## Call it by name

| You type | What happens |
| --- | --- |
| `@openvisor review this plan` | Consult with the pinned (or session) model |
| `@openvisor tkh/mimo-v2.5:free review this plan` | Consult once with that exact model |
| `@openvisor tkh/mimo-v2.5:free` | **Set** the advisor model for the session — the `/advisor opus` move |
| `@openvisor` | Report the current setting |
| `@openvisor default` | Clear back to the pinned model |
| `@openvisor lens:premortem what kills this design?` | Consult through a [lens](#lenses) |
| `/openvisor <context>` · `/advisor <context>` | Slash-command consult; the session model if you set one, else the pinned model |

```text
> @openvisor tkh/mimo-v2.5:free
openvisor set to tkh/mimo-v2.5:free
Consults this session will be judged by this model. Name a model inline,
@openvisor provider/model-id <question>, to override for one consult.
```

Model tokens are recognised by shape (`provider/model-id`, optional
`:free`-style suffix, optional `#variant`). An unavailable model stops the
consult instead of silently substituting another one. Setting the model
spends no budget and asks for no question. Say "pin it" and the model is
written into your `opencode.json` permanently.

Naming a model needs OpenCode V2. V1 has no per-call model, so only the
pin works there.

## Same model, several providers

The same model name at two providers can mean a different version, price,
context limit, or data policy. openvisor treats each `provider/model-id` as
its own choice. A full name is used as given. A loose name that matches
more than one is listed for you to pick, and the pick holds for the
session:

```text
1. provider-a/deepseek-v4.1-flash        $0.15 / $0.60   1M context
2. provider-b/deepseek-v4.1-flash-free   free            200K context
```

**Free and paid.** openvisor asks before moving in either direction. Free
to paid costs money. Paid to free can send your code to an endpoint that
trains on it, so check the provider's policy first. Free tiers also have
request limits, and one consult takes at least five requests: four by the
main agent and one or more by openvisor.

**When a provider fails:**

| Failure | What happens |
| --- | --- |
| Rate limit, server error, timeout | OpenCode retries by itself, then openvisor offers another provider |
| Bad key, no credit | No retry; it says what to fix |
| Empty or malformed reply | One more try, then reported as failed |
| No reply at all | The main agent cannot notice. Interrupt the subagent (`ctrl+d` in the TUI's subagent list) |

To use a standby without being asked, approve it once by its full name, in
the chat or in your `AGENTS.md`. A router such as OpenRouter may switch
hosts by itself; its `allow_fallbacks` option is on by default.

**Speed.** Almost all of a consult is the model thinking, so a faster
provider or a lower variant (`#high` instead of max) helps most. By default
OpenCode V2 waits up to 15 minutes for the next piece of an answer and
retries timeouts three times, so a stalled provider can hold a consult for
about an hour. Shorten that in `opencode.json` (milliseconds):

```json
{
  "providers": {
    "your-provider": { "settings": { "chunkTimeout": 180000 } }
  }
}
```

This applies to everything you run on that provider. Too low a value cuts
off models that think in silence.

## How a consult works

```mermaid
flowchart LR
    A["main agent<br/>fast / cheap model"] -->|"orient: read code first"| B{"trigger?"}
    B -->|"risky plan · stuck ×2<br/>contradiction · done?"| C["consult packet<br/>goal · criteria · artifact<br/>tried · evidence · question"]
    B -->|"trivial"| A
    C --> D["openvisor<br/>strong model · read-only"]
    D -->|"verdict + findings<br/>+ smallest next step"| E["classify findings<br/>apply or rebut<br/>with evidence"]
    E --> F["verify with<br/>the real check"]
    F --> A
```

The packet is built not to anchor the judge:

```text
TYPE: plan-review | stuck | contradiction | structural | completion
GOAL: <deliverable in one line>
SUCCESS CRITERIA: <3-5 checkable items>
ARTIFACT: <plan as a plan, or the diff itself plus files changed>
TRIED / RULED OUT: <attempts and dead ends, so they are not re-suggested>
EVIDENCE: <commands run, exit codes, real output, failures included>
QUESTION: <the one decision to judge>
LENGTH: <answer budget; advice is billed at the strong model's rate>
```

Rules that keep it honest:

- **The verdict is a gate.** The main agent stops after dispatching and
  changes nothing until the verdict arrives. OpenCode V2 runs subagents in
  the background, so the skill has to say so.
- **Blind completion.** The before-done consult omits the executor's
  self-assessment. Goal, criteria, diff, evidence — judged cold.
- **Evidence standard.** Fresh output only: full command, exit code,
  failure count. A previous run or a grepped README proves nothing.
- **Rebuttal bar.** Findings are classified (contract misread / actionable
  / trade-off / noise) and rejected only on empirical failure or
  primary-source contradiction. A passing self-test does not refute a
  finding; it may not test what the advisor flagged.
- **Failure honesty.** An empty, malformed, or apologetic reply is a
  failed consult, never "no findings". Same-model consults are labelled
  `[SAME-MODEL: openvisor]`; no subagent at all is
  `[DEGRADED: openvisor]`. Nobody role-plays the advisor.
- **STOP is never silent.** Fix the blocker or surface it to the user as
  the decision.

## Lenses

One lens per consult, inside the same budget, when the default blind spot
is the wrong one:

| Lens | Asks | Use when |
| --- | --- | --- |
| `premortem` | It failed in six months — why? | Architecture, launch decisions |
| `redteam` | How is this abused or drained? | Auth, payments, public inputs |
| `simplicity` | What is the radically simpler version? | The plan keeps growing |
| `problem-frame` | Is this the right problem? | Every solution feels forced |
| `change-analyst` | What changed recently? | Sudden symptoms in old code |

## Test your setup

```text
/openvisor Review this plan: client dashboard on Supabase, orders table
with no RLS because "it's internal only". Ship it?
```

A working setup returns `STOP` or `PROCEED WITH CHANGES` with the missing
RLS as a blocker. If yours approves, pin a stronger model. For a fuller
check, [`evals/planted-faults.md`](evals/planted-faults.md) plants four
faults (RLS off, browser-trusted prices, service-role key in the
frontend, invented testimonials) and scores how many your model catches;
[`evals/trigger-cases.json`](evals/trigger-cases.json) holds near-miss
prompts that should and should not trigger a consult.

## Honest limits

- This is a prompt + subagent pattern, not a server tool. Unlike Claude
  Code's `/advisor`, openvisor does not automatically receive your full
  transcript — verdict quality tracks packet quality and the pinned model.
- The `@openvisor provider/model-id` syntax is a skill-taught convention,
  not native OpenCode syntax. It relies on the main agent dispatching the
  subagent with a per-call model override; if your version cannot, the
  skill says stop and report, never pretend.
- The agent file uses OpenCode V1 `permission:` syntax on purpose: V1
  reads it natively and V2 translates it, although V2 calls the format
  deprecated. Keep V2-only keys (`permissions`, `request`, `system`,
  `disabled`) out of that file, or V2 ignores the block.
- Read-only also means no web, no skills, and no files outside the
  project. `.env` files cannot be opened, but `grep` can still return
  lines from them, so do not treat openvisor as a secrets boundary.

## Prior art

The executor/advisor pattern is not new, and openvisor does not claim it.
Studied and credited: Claude Code's `/advisor` and Anthropic's
advisor-tool guidance (the pattern itself), RogerioTrani's
coding-agent-advisor-skill (cross-agent single-skill version),
oh-my-opencode's Oracle/Metis/Momus agents (output caps, approval bias,
avoid-lists), advisor-orchestrator-worker in awesome-llm-apps (consult
typing, anti-fake-verification, trigger evals), Aider's architect mode
(executable-spec findings), obra/superpowers (evidence standards),
addyosmani's doubt-driven-development (anti-anchoring, reconcile
taxonomy), second-opinion skills by jensvanbellen and brendanlong (blind
briefing, consult lenses), and silviosotelo's OpenCode setup
(planted-fault evals, model-picking criteria). Mechanisms were adopted
and rewritten; no text was copied. openvisor's angle is the
OpenCode-native packaging: config-enforced read-only agent, per-call
model naming, lenses, and slash commands in one small pack.

## License

[MIT](LICENSE). Use it anywhere, including commercially, including with
Claude.

<div align="center">

Built by **[Zennn Dev](https://github.com/elskyx)** · Discussion:
[GitHub Community](https://github.com/orgs/community/discussions/216133)

</div>
