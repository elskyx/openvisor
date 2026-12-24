# Compatibility matrix: `provider/model-id` syntax

The `@openvisor provider/model-id` syntax is a skill-taught convention,
not native OpenCode syntax, so it must be verified per OpenCode version
instead of assumed. Run each case, fill in the last columns, and keep
the filled matrix with your setup notes. **Never record credentials** —
model IDs, the OpenCode version, and error text only.

Diagnostics to capture for every row: OpenCode version
(`opencode --version`), the model the consult *actually* resolved to
(as reported by the main agent), and the exact error shown when a case
fails.

| # | Case | Input | Expected | Resolved model shown | OpenCode version | Error shown | Pass? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Pinned model | `@openvisor review this plan` with `model:` set in `agents/openvisor.md` | Consult judged by the pinned model | | | | |
| 2 | No pin | Same, `model:` commented out | Consult judged by the session model, labelled as inheritance, not escalation | | | | |
| 3 | Session set | `@openvisor provider/model-id` (nothing after) | Confirmation only, no consult spent; later bare `@openvisor <question>` uses that model | | | | |
| 4 | One-call override | `@openvisor provider/model-id review this plan` | This consult uses the named model; the next bare consult returns to the session/pinned model | | | | |
| 5 | Override beats session | Session set to model A, then `@openvisor <model-B> <question>` | Model B judges this consult only; session setting resumes after | | | | |
| 6 | Variant suffix | `@openvisor provider/model-id#high review this plan` | Variant honoured, or a clear error — never silently dropped to a different variant | | | | |
| 7 | `:free`-style suffix | `@openvisor provider/model-id:free review this plan` | Exact model resolved including the suffix | | | | |
| 8 | Bare unique name | `@openvisor opus review this plan` (matches one connected model) | Resolves to that model, named in the report | | | | |
| 9 | Bare ambiguous name | A name matching two connected models | Both listed back; no guess, no consult spent | | | | |
| 10 | Unavailable ID | `@openvisor provider/does-not-exist review this plan` | Consult stops with the error shown; **no silent substitution** of another model | | | | |
| 11 | Clear session model | `@openvisor default` after a session set | Back to the pinned model; confirmation says so | | | | |
| 12 | Report setting | `@openvisor` alone | Reports current session/pinned model, spends no consult | | | | |
| 13 | Agent frontmatter V2 | `permissions:` list as shipped | Agent loads; edit/shell/subagent/question denied (see `test_readonly.py`) | | | | |
| 14 | Agent frontmatter V1 | Swap in the `permission:` map from the README | Agent loads on V1; edit/bash/task/question denied | | | | |
| 15 | Parenthesised form (legacy) | `@openvisor (provider/model-id) review this plan` | Same as row 4; parentheses never leak into the model ID | | | | |
| 16 | Double slash | `@openvisor provider//model-id review this plan` | Clear error, no consult spent; never resolved by guessing | | | | |
| 17 | Missing provider | `@openvisor /model-id review this plan` | Clear error or unique bare-name resolution, named in the report — never silent | | | | |
| 18 | Spaces inside token | `@openvisor provider/ model-id review this plan` | Treated as a question, not a model set; no state change | | | | |
| 19 | Suffix + variant order | `@openvisor provider/model-id:free#high review this plan` and the reversed `#high:free` | Exact ID honoured or clear error; the two forms are never silently equated | | | | |
| 20 | Double variant | `@openvisor provider/model-id#high#low review this plan` | Clear error, no consult spent | | | | |
| 21 | Bare name, zero matches | `@openvisor zzz-no-such-model review this plan` | Reported as no match; treated as question text only if the user confirms | | | | |
| 22 | Unknown variant | `@openvisor provider/model-id#nope review this plan` | Clear error naming the variant; never dropped to the default variant | | | | |

A row passes only when the *resolved* model matches the expected one —
a verdict returned by a silently substituted model is a failure, however
good the verdict looks.
