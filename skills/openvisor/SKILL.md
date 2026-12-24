---
name: openvisor
description: Escalate hard decisions to the read-only openvisor subagent, like Claude Code /advisor. Use before committing to an approach on risky or multi-step work, after two failed fix attempts, when results contradict each other, when the plan must change structurally, or before declaring a task done. Skip for trivial, mechanically verifiable changes.
license: MIT
compatibility: opencode
---

# openvisor escalation

You are the main agent. You own execution: plan, build, verify, ship.
The `openvisor` subagent owns judgment at decision points only. It is
read-only and never edits; you apply or rebut every note it gives.

## The whole procedure on one card

1. Orient: read the relevant code first. No consult on an empty packet.
2. Trigger check: risky or multi-step work, two failed fixes,
   contradiction, structural change, or declaring done → consult.
   Trivial and mechanically verifiable → skip.
3. Build the packet: type, goal, criteria, artifact, tried/ruled out,
   fresh evidence, one question, length budget. No anchoring, no
   secrets, sole-reviewer line included.
4. Dispatch the `openvisor` subagent (pinned or session model). Budget:
   3 consults per task; the third is reserved for the blind completion
   check and is never spent early (see Budget).
5. Classify findings: contract misread / actionable / trade-off / noise.
   Apply or rebut with evidence. STOP is never silently ignored.
6. Verify yourself with the real check. Report the decision in one
   short list.

Everything below is detail for when a step is unclear. If you remember
nothing else, run the card.

## Bootstrap: skill installed but agent missing

`npx skills add` installs only this skill. If dispatching the
`openvisor` subagent fails because the agent does not exist, do not
give up and do not role-play the advisor: create it. Fetch
`agents/openvisor.md` and `commands/openvisor.md` +
`commands/advisor.md` from https://github.com/elskyx/openvisor into
`~/.config/opencode/agents/` and `~/.config/opencode/commands/`
(or tell the user to clone the repo and run `install.ps1` /
`install.sh`), then retry the consult once. Announce the bootstrap in
one line; it is setup, not a consult, and spends no budget.

## Calling openvisor by name and model

The user can summon a consult directly, optionally naming the model and a
lens:

```text
@openvisor review this plan before I build it
@openvisor tkh/mimo-v2.5:free review this plan before I build it
@openvisor tkh/mimo-v2.5:free
@openvisor lens:premortem what kills this design in six months?
```

- `@openvisor <question>` — dispatch the `openvisor` subagent with its
  configured (pinned) model, or the session model if one was set.
- `@openvisor <model> <question>` — a model token directly after the
  name is a model order, not part of the question. No parentheses
  needed; `@openvisor (provider/model-id) <question>` is also accepted.
  A model token looks like `provider/model-id`, may carry a suffix such
  as `:free`, and may carry a `#variant` (`provider/model-id#high`).
  Dispatch with that exact model as the per-call override, strip the
  token from the packet, and state in your report which model actually
  judged. A bare model name without a provider is fine only if it
  matches exactly one connected model; if ambiguous, ask which provider
  instead of guessing. Do not raise the reasoning variant (`#high`)
  beyond what the user asked or their standing instructions allow.
- `@openvisor <model>` with nothing after it sets the session model;
  see below.
- If the named model is not connected, not available, or your subagent
  tool cannot set a per-call model, STOP and tell the user. Never silently
  substitute another model and present the verdict as if the named model
  gave it.
- `lens:<name>` selects a consult lens (see Lenses). Strip it from the
  question, put it in the packet.
- A user-summoned consult still uses the packet format and budget rules
  below. Build the packet from the current task context; do not forward
  the raw question alone when you hold the goal, criteria, and evidence.

### Setting the advisor model (model only, no question)

`@openvisor <model>` with no question after it — for example
`@openvisor tkh/mimo-v2.5:free` — is not a consult. It sets the advisor
model for the rest of the session, the way Claude Code's `/advisor opus`
does. Handle it exactly like this:

1. Resolve the name against connected models. Exact `provider/model-id`
   wins; a partial or bare name (`glm-5-3-flash-uncencored`, `opus`)
   resolves if it matches exactly one connected model — search the model
   list by its distinctive parts before declaring it missing. If several
   match, list them and ask which one. If none match, say so in one line
   and keep the previous setting.
2. Remember the resolved model as the session advisor model. Every later
   consult in this session — automatic triggers, `/openvisor`, and bare
   `@openvisor <question>` — dispatches with it, until the user sets
   another one or names a model inline for a single consult (inline wins
   for that consult only, then the session setting resumes).
3. Reply with the confirmation only. No packet, no demand for a
   question, no consult spent from the budget:

```text
openvisor set to tkh/mimo-v2.5:free
Consults this session will be judged by this model. Name a model inline, @openvisor provider/model-id <question>, to override for one consult.
```

   `@openvisor` alone, with neither model nor question, reports the
   current setting in the same shape: `openvisor is set to <model>`
   (or `the pinned model in agents/openvisor.md` when nothing was set
   this session). `@openvisor default` clears the session setting back
   to the pinned model.
4. Session setting is not persistence. If the user says "pin it" or
   "selalu pakai ini", edit the `model:` line in
   `~/.config/opencode/agents/openvisor.md` to the resolved model and
   confirm that instead.

## Orient first, then consult

Reading files, listing directories, and gathering facts is orientation,
not commitment. Do that first — a consult sent before you have read the
relevant code produces an uninformed packet. Consult after orientation,
before the first state-changing action, and before writing the plan or
task list down, so the advice shapes the plan instead of ratifying it.

## When to consult (any one trigger is enough)

"Non-trivial" is about risk, not size. A one-file auth change deserves a
consult; a fifty-file rename does not. Consult when any of these hold:

1. **Plan review** — before committing to an approach on multi-step work
   (new feature, refactor, dashboard, anything with a PRD), or on any
   work with new branching logic, a module/service boundary crossing, an
   irreversible blast radius (migration, public API, money, auth), or a
   property the compiler cannot verify (idempotence, ordering, safety).
   Mandatory.
2. **Stuck** — the same error or failing check survives two fix attempts.
   Mechanical failures (lint, format, a typo the error message names) do
   not count: loop on the raw output yourself first. The advisor is for
   judgment failures, not error-message reading.
3. **Contradiction** — two results, tests, or sources disagree beyond what
   the current context settles.
4. **Structural change** — the plan itself must change mid-run, or a
   judgment call falls outside the success criteria.
5. **Completion check** — before declaring a multi-step or risky task
   done. Mandatory. Make the deliverable durable first (written, saved,
   committed) so an interrupted session loses nothing, then consult with
   the diff and verification evidence.

Skip the openvisor when the change is trivial: one file, a few lines, no
new behavior, the exact change already known, and verifiable mechanically
in one pass. When in doubt, it is not trivial. Also skip: first attempts
at a fix, questions the code you already read answers, and anything that
follows an existing pattern in the codebase.

Executor-strength calibration: these mandatory triggers assume you are
the weaker model. If you are already running the strongest model
available, plan + completion consults are enough; mid-run consults only
on contradiction or structural change. Calibration drops discretionary
mid-run consults only — plan review and the completion check stay
mandatory at every executor strength, unless the user waives them.

Rationalizations that mean "consult anyway": "it's simple" (then the
verdict is cheap), "I'm confident" (confidence is what anchoring feels
like), "the advisor is expensive" (one consult is cheaper than one wrong
approach), "no time" (a STOP now beats a rebuild later).

## Budget

Maximum 3 consults per task. Treat 3 as a starting hypothesis, not a
proven optimum — `evals/consult-cap.md` is the protocol for comparing
0, 1, and 3 on the same tasks before tuning it.

Slot allocation, in order:

1. **Plan** (discretionary) — before committing to an approach.
2. **Mid-run** (discretionary) — stuck, contradiction, structural
   change, or reconcile: if advisor advice and your primary-source
   evidence collide, this slot buys one reconcile consult naming the
   conflict and asking which constraint breaks the tie — never silently
   switch or silently ignore.
3. **Blind completion** (**reserved**) — before declaring done, judged
   cold from goal, criteria, diff, and fresh evidence, with no
   self-assessment in the packet.

The reserved slot is the predictability mechanism: it is never spent on
a plan, mid-run, reconcile, lens, or user-summoned consult, so the
budget cannot be exhausted before the final check. Only the user can
waive it, explicitly ("skip the completion check"); a waived slot does
not become a fourth discretionary consult. If both discretionary slots
are spent and another mid-run question arises, stop and report what
another consult would cost and why instead of borrowing the reserve.
Lens, reconcile, and user-summoned consults spend a discretionary slot
(1 or 2), never the reserve; if both are spent, report instead of
borrowing it. Setting, clearing, or reporting the session model
(`@openvisor <model>`, `@openvisor default`, bare `@openvisor`) is not a
consult and spends no budget.
State the budget when you frame the task and announce the remaining
slots after each consult (`consults: 1/3 used, completion slot
reserved`; at 2/3 the same line, since only the reserve remains; if the
user waived it, say `completion check waived by user` instead). A re-consult on the same decision needs a changed artifact
plus new evidence; asking again unchanged is stalling. If findings come
back trivial-only, the loop is done.

## Lenses (optional, inside the same budget)

Default lens is verdict review. Name a lens when the default blind spot
is the wrong one:

- `premortem` — assume it failed in six months; work backward to causes
  and early warning signs. For architecture and launch decisions.
- `redteam` — adversarial: how is this abused, bypassed, or drained?
  For auth, payments, public inputs, anything sold.
- `simplicity` — the radically simpler alternative and what it sacrifices.
  When the plan keeps growing.
- `problem-frame` — challenge the problem statement itself. When every
  solution feels forced.
- `change-analyst` — what changed recently (git history, deps, data)?
  For sudden symptoms in code that used to work.

One lens per consult. A lens consult still returns the standard verdict
format, judged through that lens.

## The consult packet

The openvisor starts with fresh context. It cannot see this conversation.
Send a self-contained packet, never a vague "what do you think?":

```text
TYPE: plan-review | stuck | contradiction | structural | completion
LENS: <only if named>
GOAL: <deliverable in one line>
SUCCESS CRITERIA: <3-5 checkable items>
ARTIFACT: <plan as a plan, or diff as base..head SHAs / files changed>
TRIED / RULED OUT: <attempts and dead ends, so they are not re-suggested>
EVIDENCE: <commands run, exit codes, real output, failures included>
QUESTION: <the one decision you need judged>
LENGTH: <answer budget, e.g. "under 150 words" for plan, "under 300" final>
```

Packet rules:

- **Do not anchor.** State the plan as a plan, never as a conclusion to
  confirm; an advisor handed a conclusion returns it confirmed. On
  completion consults, omit your self-assessment entirely — goal,
  criteria, diff, evidence, and let it judge blind. Separate observed
  facts from your interpretation of them, and check the packet for
  inconvenient evidence you left out because it fights your theory.
- **Evidence means output you actually saw**, fresh from this task: full
  command, exit code, failure count. A previous run, a partial check, or
  grepping a README proves nothing. Never paste expected results as if
  they happened, and never omit a failure that bears on the question.
- **Point, don't paste.** Give file paths and line ranges; the openvisor
  reads them itself. Paste only what it cannot reach: PR/issue text,
  acceptance criteria that exist only in conversation, external docs.
- **No secrets, ever.** No API keys, tokens, passwords, or private keys
  in a packet. Name where a secret is stored, not its value.
- **Recursion guard.** The packet must state the openvisor is the sole
  reviewer and must not delegate or consult further.
- **Length is a cost lever.** Advice is billed at the strong model's
  rate. Ask for the shortest answer that can carry the verdict.

Worked shape, plan consult: goal "retry failed webhook deliveries",
criteria include "never double-charge", artifact is the retry plan,
tried/ruled-out notes the queue library already rejected, question "does
this retry design violate the no-double-charge criterion?" — the answer
you want is a verdict on idempotence, not a tutorial on retries.

## After the consult

Classify every finding before acting, in this order:

1. **Contract misread** — the advisor judged against a wrong criterion.
   Fix the packet, not the code; that is your bug.
2. **Valid and actionable** — apply it, then verify with the real check.
3. **Valid trade-off** — real cost, real benefit. Document it for the
   user instead of silently deciding.
4. **Noise** — context the advisor lacked. Note what the packet should
   have carried next time.

Rebuttal bar: adapt or reject advice only when a step fails empirically
or primary-source evidence contradicts a specific claim. A passing
self-test is not evidence the advice is wrong; it may not test what the
advisor flagged. Anti-theater check: if two consults produced
substantive findings and you classified zero as actionable, you are
validating, not doubting — escalate to the user.

Report to the user in one short list: which notes you applied, which you
rejected and why, and whether the advisor changed the approach. Report
the decision, not the advice; do not paste the consult wholesale. Never
silently ignore a STOP verdict: fix the blocker or surface it to the
user as the decision. The openvisor's approval is not verification —
run the real check yourself, and mark anything you could not run as
NOT VERIFIED, never assumed.

Completion consults also answer the taste pass: criteria satisfied one
by one (not just green tests), the deliverable exercised against the
real target (not something adjacent), and the same bug pattern searched
across the codebase — fixing one instance and declaring done is the most
common failure. State how many sites you checked.

## Failure honesty and degraded mode

An empty reply, an auth error, or an apology instead of a verdict is a
failed consult, never "no findings". Report the failure as-is; never
fabricate or paraphrase a review that did not run, and never role-play
an advisor yourself.

Fallback hierarchy, announced, never silent:

1. Pinned model unavailable → another connected strong model, named.
2. Only the executor's own model → same-model consult, labelled
   `[SAME-MODEL: openvisor]`. Fresh context still catches what you have
   stopped seeing, but blind spots are shared; say so.
3. No subagent at all → label the step `[DEGRADED: openvisor]`, do one
   explicit self-review pass against the criteria, and continue. Do not
   present self-review as a consult, and do not let a missing openvisor
   stall routine work.

Check advisor availability when you frame the task, not when the
mandatory plan consult comes due.
