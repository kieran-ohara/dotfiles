---
paths:
  - "specs/**"
---

# Spec Kit

### Check for designs before the spec

When a feature has any frontend work, settle "do we have designs for this?"
before the spec is written, not after implementing. List Claude Artifacts
(scope "all") for a Design canvas, and ask if nothing turns up. Treat a design
as an input to the spec alongside clarification; where design and spec
disagree, surface it at spec time rather than discovering it in review.

Specs name widths by device - phone, tablet, desktop - never in pixels. A
pixel value in a spec is a guess lifted from a frame, and frames do not always
marry up with each other or with the app's breakpoints; a spec is followed, so
the guess becomes a requirement. Where the boundary matters, define it once by
behaviour (e.g. "the breakpoint at which the pane stops replacing the list")
and say which side a tablet falls on. Pixels are decided in the plan against
the stylesheet's existing breakpoints.

### What a spec carries

When work goes through spec-kit, what goes in is the behaviour settled in
conversation. Technical design belongs to `/speckit-plan`; do not draft one
ahead of the spec.

A spec carries behaviour - order, presence, copy, placement by device. Shape,
colour, spacing, component boundaries and token names are the plan's, read
from the frames. A spec does not caveat around the work that follows it.

A spec's Input never mentions the design, even when the request did ("per the
Figma designs"). The implementation always covers the design, so the spec's
opening does not point at it.

Copy is the spec's only where the request or a design supplies it. Where
designs are still to come, the spec says what a message tells the reader, not
its words.

A spec states each behaviour once, in the acceptance scenario or table row
that tests it. A story's narrative says who wants what and why; a functional
requirement carries only what no scenario does - a rule across scenarios, or
a case none of them covers. No scenario asserts an absence - what does not
appear.

Where several scenarios vary the same few conditions, write them as a
decision table: a column per condition, a row per case, the outcome in the
last column, and a dash where a condition does not matter. Each story's
Acceptance Scenarios then names its rows rather than restating them. Where
the outcome depends on an order, such as rules weighed in turn, the rows run
in that order and one table can span stories. Copy goes in its own table,
once per outcome. A functional requirement carries only what no row can show.

A spec does not describe the system as it stands today - the dialog as it is now,
"exactly as it does today". Existing behaviour carries on unless the request
says otherwise, so a spec does not restate it, either as a comparison or as a
scenario or requirement that it stay unchanged. Where the request changes
something, the spec states the new behaviour. A figure that prompted the work
may stay, in the sentence it supports. A list of evidence, or how a figure was
obtained, goes in `research.md`.

A user story is something the product's user experiences. Maintaining the
product by a reviewed code change - adding an entry to a list, tuning a
threshold - is how a requirement is met, not a story of its own.

### What a plan carries

The plan describes the design and the constraints on order, never slices,
pull requests or stacks; splitting the work is the task list's job.

A plan carries no Technical Context section: language, dependencies, storage
and test setup are in the repo's CLAUDE.md and the code. A constraint that
shapes a decision goes in that decision's research entry.

A quickstart carries no test commands and no steps. Write one only when
seeing a slice work needs something the acceptance scenarios do not say;
otherwise there is none.

### A task list's phases are the stack

Each phase of `tasks.md` becomes one pull request in a `gh stack`: phase 1 is
the bottom, the last phase is the top, and the stack lands back-to-back. Build
order, stack position and merge order are one number, not two sequences to
reconcile. Do not infer an ordering rule from a past stack's merge
timestamps.

### Commit a spec before revising it

Commit a spec-kit document before changing it again: after
`/speckit-specify`, after each clarify session, after `/speckit-plan`, and
before any revision asked for in review. The next change then shows as a diff
in the working tree, so the reader reviews the change and not the whole file.
One commit per iteration, with a subject that says what the iteration decided.

### Reviewing spec-driven work

When reviewing a change that came out of a spec-kit workflow (a `specs/<n>/`
directory with `spec.md` / `plan.md` / `tasks.md`), also check the spec
against what actually ships:

- A requirement or success criterion with no consumer in the delivered
  slice is descoped or deferred in the spec, not built to satisfy its letter.
- A delivered `specs/<feature>/` directory is a historical record. Follow-on
  work that reverses or extends it carries the new behaviour itself - code,
  commits, its own spec - and never amends the old one. Amending to match
  delivered scope applies only while that feature is in flight.

When relaying review feedback on a document - a spec requirement, a scenario,
a success criterion - quote the wording in question in the chat (before and
after, if it changed), not just its identifier. "FR-018 tightened" forces a
trip to the diff; the two lines it refers to do not.
