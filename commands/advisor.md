---
description: Consult the read-only openvisor on the current task or a specific question
---

The user wants an openvisor consult. Do not judge the work yourself: load
the `openvisor` skill, build the consult packet, and dispatch the
`openvisor` subagent with the session advisor model if one is set, else
the pinned model. Then wait for the verdict before changing anything.

Context from the user: $ARGUMENTS

Pick the subject in this order: (1) the context above, if given; (2) the
current task or plan, from this conversation or a plan file (PRD, TODO);
(3) the working tree, meaning recent commits on this branch plus
uncommitted changes, judged as a completion review; (4) if none of those
yields a judgeable subject, do not dispatch: say so and name what you
need.

The openvisor cannot see this conversation and has no shell. Put the plan
or question in the packet in full. For a working-tree review, run
`git log` and `git diff` yourself and paste what matters.

If the subject is prose (a post, a spec, copy) rather than code, ask the
openvisor to judge the text itself: claims, structure, and what a reader
will misunderstand, quoting the sentence instead of citing file:line.

When the verdict arrives, report it with its findings, and say in one
line which subject was judged and by which model.
