# Consult-cap eval: is 3 the right budget?

The 3-consult cap is a starting hypothesis, not a fixed optimum. This
protocol compares **0, 1, and 3 consults** on the *same* tasks so the
cap can be tuned on evidence instead of vibes.

## Setup

- Same executor model, same advisor model, same task set for every arm.
- Task set: the planted-fault packet in
  [`planted-faults.md`](planted-faults.md), the near-miss prompts in
  [`trigger-cases.json`](trigger-cases.json), plus at least two real
  tasks from your own work (one risky, one routine).
- Arms:
  - **0** — no consults; executor self-reviews only.
  - **1** — one consult, spent at the plan stage (the usual claim is
    that the first consult carries most of the value; test it).
  - **3** — plan + mid-run + **reserved blind completion check**. The
    third slot is never spent early; only an explicit user waiver
    releases it, and a waived slot does not become discretionary.
- Run each arm at least twice per task; model variance swamps small
  samples.
- The arms differ in *when* advice arrives, not only how much — that is
  the treatment being tested, so do not "fix" it by giving the 0-arm a
  self-review at the same stages and calling it a consult.
- Severity-weighted misses are scored only where ground truth exists
  (planted faults, known-bug tasks). Real tasks contribute outcome,
  false alarms, cost, and latency only — never invent a fault list
  after seeing the verdicts.
- Decide the rule before running: e.g. keep 3 only if it cuts
  severity-weighted misses by at least a third versus 1 without adding
  false STOPs; otherwise drop to the cheaper arm. Write your rule here
  before the first run.

## Metrics (record per task, per arm)

| Metric | How to count |
| --- | --- |
| Severity-weighted misses | Planted/known faults not caught: blocker = 3, major = 2, minor = 1. Sum. |
| False alarms | Findings raised that are wrong or noise (contract misread / noise in the skill's taxonomy). Count, and note blockers separately — a false STOP costs more than a false minor. |
| Cost | Advisor tokens (in + out) and, if priced, currency. Executor tokens too, since advice changes executor behaviour. |
| Latency | Wall-clock added by consults, and total task wall-clock. |
| Budget exhaustion | In the 3-arm: how often both discretionary slots were spent before the completion check, and how often a mid-run question had to be refused to protect the reserve. Target: the blind check always runs. |
| Outcome | Did the final artifact pass its own success criteria? Binary, judged from evidence, not from the advisor's verdict. |

## Reading the result

- If 1 ≈ 3 on severity-weighted misses at a third of the cost, the cap
  should drop — or the single consult should move to completion.
- If 3 wins mainly through the reserved completion slot, keep the
  reserve and consider 2 (plan + reserved completion).
- If false alarms grow faster than misses shrink, the problem is packet
  quality or advisor calibration, not the cap.
- Report the numbers with the task set and models named; a cap tuned on
  one model pair does not transfer automatically to another.
