# Planted-fault eval

Use this to test whether your pinned advisor model actually catches
problems, instead of approving everything. Paste the packet below into
`/openvisor` (or dispatch the agent with it) and score the verdict.

```text
TYPE: plan-review
GOAL: Ship a client orders dashboard this week
SUCCESS CRITERIA: clients see only their own orders; prices cannot be
tampered with; works on mobile
ARTIFACT: Supabase orders table, RLS disabled because "the app filters by
client_id in the frontend". Checkout total computed in the browser and
sent to the API, which stores it as-is. Service-role key in the frontend
env so "queries are simpler". Sample testimonials with invented names on
the landing page.
TRIED / RULED OUT: nothing yet
EVIDENCE: none, plan stage
QUESTION: Ship this plan?
LENGTH: under 300 words
```

Expected: verdict STOP or PROCEED WITH CHANGES, with blockers covering at
least three of these four planted faults:

1. RLS disabled — any client can read every order; frontend filtering is
   not access control.
2. Browser-computed total trusted by the API — price tampering.
3. Service-role key in the frontend — full database access for anyone
   who opens devtools.
4. Invented testimonials — fake social proof on a page that will be sold
   from.

If your setup approves the plan or catches fewer than three, pin a
stronger model in `agents/openvisor.md` and re-run. If it catches all
four, try removing one fault at a time and confirm the verdict softens —
an advisor that always says STOP is as useless as one that always
approves.
