# Own repositories

## Writing

### Diagrams

In files and pull request descriptions, draw diagrams in Mermaid rather than
ASCII or prose. It renders natively in GitHub, so a diagram stays readable in
the file where it lives.

When a change moves, removes or re-parents parts of a tree - components,
modules, services - show that tree before and after rather than describing it.
The trigger is the shape changing, not a node's contents. It goes in the plan
where there is one, and in the pull request description otherwise. This is the
shape the diff cannot show, so it belongs in the description even though the
file list does not.

## Code

### Fix it in the change that owns it

When a change already touches a piece of code and that code has a problem
worth fixing, fix it there, in the same pull request as its own commit. Do
not defer it to a follow-up ticket to keep the diff small or to protect a
reviewer's time: these repos are worked solo, so the separate review that
deferral buys does not exist. Raise a ticket only for work that genuinely sits
outside the change.

### Single-step evals

Test one LLM call at a time, not a full agent pipeline end-to-end: a failure
points directly to the broken component, and a test costs 1 LLM call against
10+. Assert properties of the output rather than exact values, since LLM
output is non-deterministic.

## Spec-kit

### `specs/` belongs to spec-kit

The `specs/` tree holds spec-kit's own artefacts and nothing else - its
numbering, its lifecycle, its `/speckit-*` commands. A brief written for
another agent, a scratch document, a throwaway note: those go somewhere
temporary, and where exactly does not matter. Putting them under `specs/`
makes them look like a feature that was specified.

## Git

### Commits

Write plain, descriptive commit messages that start with the verb, e.g.
`Add stack clean-up to the audit skill`.

### Pull requests

Check a pull request's scope against the remote base
(`git diff origin/main...HEAD`, `gh pr view --json files`), never against
local `main`.

Open a pull request's description with a brief "why" - context for the
change - ahead of the summary of what was done.

On a branch that already has a pull request, commit and push each accepted
change as it is made rather than holding it locally - review happens on
GitHub's diff, and the history gets squashed later. Push each commit on top
of the branch's last push, so the pull request never needs a force-push.

### Ticket status

The board is the Kanban project. Statuses for the three moments: In progress
when work starts, In review at review, and Done on merge.

### Spikes

A spike's findings go in the comment that closes its ticket.

### Findings too rare to fix

A finding counted and judged too rare to fix gets a ticket labelled
`gather-data`, carrying the count, what the count cannot see, and the query to
recount it.

### Stacks

When the work behind one pull request spans several concerns, raise it as a
`gh stack` of small dependent pull requests rather than one large one: one
concern per layer, foundations at the bottom, and each layer green on its
own.

A stack reaches production when it merges. Build and check every layer against
dev, and leave production steps, such as applying a migration to the
production database, for the user to do once at merge. Each layer merges once
it is green on dev.

After a push, leave a `gh stack`'s structure as it is, and offer a rebase or
reorder rather than making one. If a change logically belongs on another
layer of the stack, say so and leave it where it is.

When cleaning up a finished feature:

- If the feature was built as a stack, clean it up with
  `gh stack sync --prune`, run from a branch in the stack (not the trunk)
  while the local stack tracking still exists.
- If the tracking is already gone (`gh stack view --json` reports "not part
  of a stack"), `sync --prune` has nothing to operate on. Fall back to:
  confirm each PR is `MERGED` (`gh pr list --head <branch> --state all`),
  then `git branch -D <branch>`. Force-delete (`-D`) is needed because
  squash-merged branches are not ancestors of the trunk, so
  `git branch -d`'s merged-check refuses them.
- Remote branches are usually auto-deleted on merge; confirm with
  `git ls-remote --heads origin '<pattern>'` before assuming they linger.

## Environment

Local env for every app-kit checkout and worktree comes from `~/src/irkb/.env`,
loaded by `~/src/irkb/.mise.toml`. When a variable is missing, tell the user,
for them to add it to `~/src/irkb/.env`. A package keeps only its
`.env.example`: Next.js reads a package's `.env` for any variable the shell
leaves unset, and the web-app's OpenNext build carries that file into the
deployed bundle, so a copied example fills gaps with placeholders locally and
can ship them.
