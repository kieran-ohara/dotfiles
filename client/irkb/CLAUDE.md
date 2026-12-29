# Own repositories

## AWS

Each environment's AWS profile:

- **development**: `development`
- **production**: `production`
- **deployments** (the pipeline account): `deployments`

### Agents' access

An agent with its own role uses its own profile for an environment in place
of the one above:

- **futt-booker**: development `agent-futt-booker-development`, production
  `agent-futt-booker-production`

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

Open a pull request's description with a brief "why" - context for the
change - ahead of the summary of what was done.

On a branch that already has a pull request, commit and push each accepted
change as it is made rather than holding it locally - review happens on
GitHub's diff, and the history gets squashed later. Push each commit on top
of the branch's last push, so the pull request never needs a force-push.

### Kanban board

The board is the Kanban project. All design work is done by Claude, in the
Lead Detail Explorations artifact.

| Column | Enters when | Work done there | Skills | Leaves when |
|---|---|---|---|---|
| Backlog | The ticket is to be prioritised | None; waiting to be prioritised | - | It is prioritised |
| Gathering Context | The ticket needs more product info | Gathering the product info | - | The ticket has the product info it needs |
| Ready for Design | Building some UI needs a design | None; waiting for Claude | - | Claude picks it up |
| In Design | Claude picks it up | Claude explores in Lead Detail Explorations and iterates with a human | `/design:gauntlet-research`, then `/design:gauntlet-loop` | The human is happy for it to be translated into Figma, and the agreed design is on the artifact's Inbox page |
| Ready for Figma | The design is agreed | Claude builds it in Figma from the Inbox page, on request | - | The human is happy with the Figma version |
| Ready for Dev | The Figma version is done | None; waiting for development | - | Work on it starts |
| In progress | Work on it starts | It is being worked on | - | Its pull request goes into review |
| In review | Its pull request is in review | Review of the pull request | - | The pull request merges |
| Done | The pull request merges | None | - | - |

Claude moves a card into In Design. The human moves it into Ready for Figma
and into Ready for Dev.

A card describes what someone sees on screen. Invisible behaviour - keyboard
shortcuts, key presses, anything with no visual result - stays out of it.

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

## Star ratification

The ratify skills (`ratify-candidate-terms`, `ratify-candidate-roles`,
`ratify-candidate-sectors`) need a connection string, AWS credentials for the
same environment, and the operator's ratification record. On this machine:

- **Ratification record**: Obsidian notes, read and written through the
  Obsidian MCP.
  - Roles: `Work/irkb.me/app-kit/Star/Ratify/Roles/Role Taxonomy - Ratification Round N.md`
  - Technologies: `Work/irkb.me/app-kit/Star/Ratify/Terms/Technology Taxonomy - Ratification Round N.md`
  - Sectors: `Work/irkb.me/app-kit/Star/Ratify/Sectors/Sector Taxonomy - Ratification Round N.md`
- **Connection string**: from 1Password Environments through the 1Password
  MCP: `authenticate`, `list_environments` ("Star Dev", "Star Production"),
  then `create_local_env_file` into the scratchpad. An empty
  `list_environments` means the MCP is bound to the wrong 1Password account:
  restart the 1mcp daemon and re-authenticate rather than fall back to raw
  secrets. Delete the file and its registration at session end. Dev is also
  reachable through the CLIs' own SSM lookup under the `development` profile.
- **Run the CLIs as `env -u TECH_EXTRACTOR_DB_CONNECTION_STRING … npx tsx
  --env-file=<file>`.** The shell already exports the dev connection string,
  and `--env-file` only fills variables that are unset, so without `env -u` a
  production file is ignored and the CLI writes to dev.
- **Production sightings**: wrap the CLI in `aws-vault exec production -- …`;
  the Node SDK cannot resolve a production SSO session itself and otherwise
  reads dev's content bodies. An expired session opens an SSO page in the
  browser, or fails with `InvalidGrantException`; refresh it with
  `aws-vault clear production && aws-vault exec production -- true`.
