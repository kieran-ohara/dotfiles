# Arden

## Team

The middleware team is Kieran, Daniel Hadland, Kamil Zuzewicz and James
Mackenzie.

## Jira

Keep your own Jira tickets in step with the work so the team sees progress,
without asking: assign yourself and move to Work Started when work begins,
"PR raised/updated" when the pull request is ready for review, and "Ready
for End to End testing" when it merges. Field edits still need an explicit
ask. Move only your own tickets.

MW tickets move one status at a time; Jira refuses a jump. In order:

1. New Request
2. Ready for BA to gather requirements
3. Ready for Dev to pick it up
4. Work Started
5. PR raised/updated
6. Ready for End to End testing

A ticket raised at New Request has to be stepped through each status to
reach the one the work is at. "Cancelled", "Not a priority", "Additional
Information required" and "Additional Work required" sit off the path.

When a ticket reaches PR raised/updated, offer to add the pull request's
link to it as a comment.

## Starting work

### Before taking a ticket

- Before taking a ticket, check Jira, the branches on origin, `bkt pr list`
  and the team chats for an owner. Skip a ticket someone else has a branch
  or pull request for.
- A change with no ticket is made only on the user's say-so, and its pull
  request is opened as they direct.
- A Jira ticket can be stale against the code. Compare it with the current
  repo and the sibling package on `origin/develop` before planning.

### Setting up

Update local `develop` with `git fetch origin develop:develop`, which leaves
the main checkout's branch alone. Check the fetch succeeded, then cut the
worktree from `origin/develop`.

### Spikes

A spike builds nothing, so it needs no worktree. Assign the ticket, read, and
write the findings as a draft note under `Work/Arden/Spikes/` in the user's
vault.

### Building a package from a sibling

When a ticket is mostly a copy of a sibling package: copy the files from the
sibling branch one per command, generate the schema and add a minor
changeset. Check the copies are byte-identical against an archive of the
sibling branch, and again after committing, because the commit hooks
reformat. Make two commits: the package, then the changeset.

## Commits and pull requests

### Commits

Commits follow the team's style: the ticket number at the front of the
subject, e.g. `MW-124: Add structured logging foundation`.

Commit and push each on its own ask.

### Opening a pull request

- One pull request per ticket, targeting `develop`.
- The ticket number always goes at the front of the title, e.g.
  `MW-124: Add structured logging foundation`.
- Say what the change does technically and, where it follows an existing
  package or pattern, only where it differs and a short why.

### Marking ready

Add the reviewers with `bkt pr edit --reviewer`, then `bkt pr publish`, then
confirm with `bkt pr view --json`. The usual reviewers for schema pull
requests are Daniel Hadland (`{082003c8-1556-439e-8b67-70753da031f8}`),
Kamil Zuzewicz (`{f2cae495-d9dc-4b71-92ad-71f24048b82c}`) and James
Mackenzie (`{6ee85a09-dd4e-45ec-88ed-17e16ffea2ab}`). One approval is
enough for a schema pull request.

### Status

`bkt pr list --mine --json` ignores `--state`, so read `.state` from the
JSON. Use `bkt pr checks` and the deployments API for pipelines, and
`bkt pr view <id>` where the number is known. An empty listing can be a
failed call; check before reporting that there are none.

### Review comments

Read them with `bkt pr comments --json`. "Changes requested" carries no
text, so read the reviewer's comments and the chat thread to see what was
asked. Check a reviewer's claim against the repo first and cite the source.
A design argument gets a short reply; a real gap gets a fix. Post an
approved reply as a child of the comment and check it landed in the right
thread. After a fix, update the description so it does not go stale. Answer
a reviewer's request for follow-up work with a ticket, not a `TODO` comment.

### Rebasing

Fast-forward local `develop` as under "Starting work", then rebase as usual
and confirm the lockfile with a frozen install and validate.

### Merging

Only when asked: `bkt pr merge`. Merge past a reviewer's change request only
when the user says so.

After a merge, confirm the branch is gone from origin.

## Canonical model releases

In `arden-canonical-model`, merging to `develop` only validates. The
`.changeset/*.md` files on a branch are pending bump intents; nothing
versions or publishes until the release step runs.

The release step runs in two ways:

- **Merge to `main`**, the usual route: a `develop` → `main` pull request.
- **`StageRelease`**, a custom pipeline started by hand against any branch.
  It cuts a release without going through `main`; the release commit lands
  on that branch and reaches `main` at the next merge.

Because the publish is staged, check the registry before treating a release
as live. Starting a release publishes for every consumer, so it waits for the
user's say-so.

A pull request that depends on a package still staged on npm fails its
pipeline at validate. That is expected and needs no code change.
