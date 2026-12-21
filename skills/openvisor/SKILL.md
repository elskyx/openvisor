---
name: openvisor
description: Escalate hard decisions to the read-only openvisor subagent, like Claude Code /advisor. Use on multi-step work before committing to an approach, after two failed fix attempts, when results contradict each other, when the plan must change structurally, or before declaring a task done. Not for single-file edits or tasks one pass handles.
license: LicenseRef-MITNC-1.0
compatibility: opencode
---

# OpenVisor escalation

You are the main agent. You own execution: plan, build, verify, ship.
The `openvisor` subagent owns judgment at decision points only. It is
read-only and never edits; you apply or rebut every note it gives.

## Calling OpenVisor by name and model

The user can summon a consult directly, optionally naming the model:

```text
@openvisor review this plan before I build it
@openvisor (provider/model-id) review this plan before I build it
@openvisor (provider/model-id#high) why does this test keep failing?
```

How you must handle each form:

- `@openvisor <question>` — dispatch the `openvisor` subagent with its
  configured (pinned) model.
- `@openvisor (<model>) <question>` — the parenthesised token is a model
  order, not part of the question. Dispatch the `openvisor` subagent with
  that exact model as the per-call override (`provider/model-id`, optional
  `#variant`), strip the token from the consult packet, and state in your
  report which model actually judged. A bare model name without a provider
  prefix is fine only if it matches exactly one connected model; if it is
  ambiguous, ask which provider instead of guessing.
- If the named model is not connected, not available, or your subagent
  tool cannot set a per-call model, STOP and tell the user. Never silently
  substitute another model and present the verdict as if the named model
  gave it.
- A user-summoned consult still uses the packet format and budget rules
  below. Build the packet from the current task context; do not forward
  the raw question alone when you hold the goal, criteria, and evidence.

## When to consult (any one trigger is enough)

1. **Plan review** — before committing to an approach on multi-step work
   (new feature, refactor, dashboard, anything with a PRD). Mandatory.
2. **Stuck** — the same error or failing check survives two fix attempts.
3. **Contradiction** — two results, tests, or sources disagree beyond what
   the current context settles.
4. **Structural change** — the plan itself must change mid-run, or a
   judgment call falls outside the success criteria.
5. **Completion check** — before declaring a multi-step task done.
   Mandatory. Send the diff summary and the verification evidence, not
   just "it works".

Skip the openvisor for single-file edits, copy tweaks, and anything you can
verify mechanically in one pass. Consulting on trivia burns the budget
that hard decisions need.

## Budget

Maximum 3 consults per task: plan, one mid-run escalation, completion.
State the budget when you frame the task. If it runs out, stop and report
to the user what another consult would cost and why, instead of silently
spending past it. Never re-ask the same question hoping for a different
answer; a new consult needs new evidence.

## The consult packet

The openvisor starts with fresh context. It cannot see this conversation.
Send a self-contained packet, never a vague "what do you think?":

```text
GOAL: <deliverable in one line>
SUCCESS CRITERIA: <3-5 checkable items>
PLAN / DIFF SUMMARY: <approach, files touched, key decisions>
EVIDENCE: <commands actually run and their real output, failures included>
QUESTION: <the one decision you need judged>
```

Rules for the packet:

- Evidence means output you actually saw. Never paste expected results as
  if they happened, and never omit a failure that bears on the question.
- No secrets, API keys, tokens, passwords, or private keys in a packet,
  ever. Name where a secret is stored, not its value.
- Point at files by path; the openvisor can read them itself. Do not paste
  whole files when a path and line range will do.

## After the consult

- Apply each finding, or rebut it with evidence the openvisor did not have
  (a file it misread, a test result, a constraint from the PRD). "I
  disagree" without evidence is not a rebuttal.
- Report to the user which openvisor notes you applied and which you
  rejected, in one short list. Never silently ignore a STOP verdict:
  either fix the blocker or surface it to the user as the decision.
- Verify the fix yourself by running the real check. The openvisor's
  approval is not verification.

## Degraded mode

If the openvisor subagent is unavailable or errors, say so, label the step
`[DEGRADED: openvisor]`, and do one explicit self-review pass against the
success criteria before continuing. Do not present self-review as an
openvisor consult, and do not let a missing openvisor stall routine work.
