# Own repositories

Conventions for the repositories the user owns and works solo: hosted on
GitHub, specified with spec-kit and landed as a `gh stack`.

## Fix it in the change that owns it

When a change already touches a piece of code and that code has a problem
worth fixing, fix it there. Do not defer it to a follow-up ticket to keep the
diff small or to protect a reviewer's time: these repos are worked solo, so
the separate review that deferral buys does not exist. Raise a ticket only
for work that genuinely sits outside the change.

## Spec-kit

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

More generally: a spec carries behaviour - order, presence, copy, placement
by device. Shape, colour, spacing, component boundaries
and token names are the plan's, read from the frames. And a spec describes
its own slice only - it does not name, hand off to, or caveat around the work
that follows it.

A spec's Input never mentions the design, even when the request did ("per the
Figma designs"). The implementation always covers the design, so the spec's
opening does not point at it.

Copy is the spec's only where the request or a design supplies it. Where
designs are still to come, the spec says what a message tells the reader, not
its words.

A spec states each behaviour once, in the acceptance scenario that tests it.
A story's narrative says who wants what and why; a functional requirement
carries only what no scenario does - a rule across scenarios, or a case none
of them covers. No scenario asserts an absence - what does not appear, or
what stays unchanged.

Nor does it describe the system as it stands today - the dialog as it is now,
"exactly as it does today". Existing behaviour carries on unless the request
says otherwise, so a spec does not restate it, either as a comparison or as a
requirement that it stay unchanged. Where the request changes something, the
spec states the new behaviour. The evidence that prompted the work, such as
production figures, may stay.

A user story is something the product's user experiences. Maintaining the
product by a reviewed code change - adding an entry to a list, tuning a
threshold - is how a requirement is met, not a story of its own.

### `specs/` belongs to spec-kit

The `specs/` tree holds spec-kit's own artefacts and nothing else - its
numbering, its lifecycle, its `/speckit-*` commands. A brief written for
another agent, a scratch document, a throwaway note: those go somewhere
temporary, and where exactly does not matter. Putting them under `specs/`
makes them look like a feature that was specified.

When work goes through spec-kit, what goes in is the behaviour settled in
conversation. Technical design belongs to `/speckit-plan`; do not draft one
ahead of the spec.

### A task list's phases are the stack

The plan describes the design and the constraints on order, never slices,
pull requests or stacks; splitting the work is the task list's job. Each
phase of `tasks.md` becomes one pull request in a `gh stack`: phase 1 is the
bottom, the last phase is the top, and the stack lands back-to-back. There is
exactly one
ordering — build order, stack position and merge order are the same number.
Never present "build order" and "merge order" as two sequences to reconcile,
and do not infer an ordering rule from a past stack's merge timestamps.

GitHub refuses auto-merge on a stacked pull request. Asked to auto-merge a
stack, wait for its checks to pass, then land it with `gh stack merge --yes`
and the requested method.

A plan carries no Technical Context section: language, dependencies, storage
and test setup are in the repo's CLAUDE.md and the code. A constraint that
shapes a decision goes in that decision's research entry.

A quickstart carries no test commands and no steps. Write one only when
seeing a slice work needs something the acceptance scenarios do not say;
otherwise there is none.

### Reviewing spec-driven work

When reviewing a change that came out of a spec-kit workflow (a `specs/<n>/`
directory with `spec.md` / `plan.md` / `tasks.md`), also check the spec
against what actually ships:

- If a functional requirement or success criterion mandates a capability the
  delivered slice has no consumer for, it should be descoped or deferred in the
  spec - not built speculatively to satisfy the letter of the spec.
- Requirements describing a deferred consumer (a future read, endpoint, or UI)
  do not justify building that surface now.
- Prefer amending the spec to match the delivered scope over adding unused code.
- A delivered `specs/<feature>/` directory is a historical record. Follow-on
  work that reverses or extends it carries the new behaviour itself - code,
  commits, its own spec - and never amends the old one. Amending to match
  delivered scope applies only while that feature is in flight.

When relaying review feedback on a document - a spec requirement, a scenario,
a success criterion - quote the wording in question in the chat (before and
after, if it changed), not just its identifier. "FR-018 tightened" forces a
trip to the diff; the two lines it refers to do not.

### Planning codes stay in the plan

Local planning codes - spec-kit task numbers (`T012`), story and requirement
codes (`US-04`, `FR-12`), spec or plan sections (`per spec.md §4`) - stay in
the plan. They never appear in code, comments or commits; the code and its
history describe the behaviour on their own terms.

## Git

### Commit Style

Write plain, descriptive commit messages. Never use Conventional Commits or
any other prefix convention (`feat:`, `fix:`, `chore:`, `refactor:`).

### Pull requests

Check a pull request's scope against the remote base
(`git diff origin/main...HEAD`, `gh pr view --json files`), never against
local `main`.

Open a pull request's description with a brief "why" - context for the
change - ahead of the summary of what was done.

On a branch that already has a pull request, commit and push each accepted
change as it is made rather than holding it locally - review happens on
GitHub's diff, and the history gets squashed later. Push fast-forward; a
pull request's branch is force-pushed only to rebase it onto its trunk, and
only after asking.

### Stacks

After a push, do not rebase, reorder or otherwise restructure a `gh stack`
unless asked - offer, do not act. If a change logically belongs on another
layer of the stack, say so and leave it where it is.

When cleaning up a finished feature:

- If the feature was built as a stack, clean it up with `gh stack sync --prune`,
  run from a branch **in** the stack (not the trunk) while the local stack
  tracking still exists. It fetches, fast-forwards the trunk, cascade-rebases any
  still-open branches, and then prunes — deletes the **local** branches whose PRs
  are merged. Do this *before* the local tracking is lost.
- If the tracking is already gone (`gh stack view --json` reports "not part of a
  stack"), `sync --prune` has nothing to operate on. Fall back to: confirm each
  PR is `MERGED` (`gh pr list --head <branch> --state all`), then
  `git branch -D <branch>`. Force-delete (`-D`) is needed because squash-merged
  branches are not ancestors of the trunk, so `git branch -d`'s merged-check
  refuses them.
- Remote branches are usually auto-deleted on merge; confirm with
  `git ls-remote --heads origin '<pattern>'` before assuming they linger.

## Diagrams

Draw diagrams in Mermaid rather than ASCII or prose. It renders natively in
GitHub, so a diagram stays readable in the file where it lives.

When a change moves, removes or re-parents parts of a tree - components,
modules, services - show that tree before and after rather than describing it.
The trigger is the shape changing, not a node's contents. It goes in the plan
where there is one, and in the pull request description otherwise. This is the
shape the diff cannot show, so it is not the file summary reviewers are told to
read for themselves.

## AI Applications

### Testing & Evaluation

#### Single-Step Evals

Test one LLM call at a time, not a full agent pipeline end-to-end: a failure
points directly to the broken component, and a test costs 1 LLM call against
10+. This is unit testing applied to agents.

- Test properties, not exact values - LLM outputs are non-deterministic
  ```python
  # Bad: brittle, will break across runs
  assert result["tech_stack"] == ["Python", "Django", "PostgreSQL"]

  # Good: tests the properties that matter
  assert "Python" in result["tech_stack"]
  assert len(result["tech_stack"]) >= 2
  ```
