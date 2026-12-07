# Arden

This folder holds the Arden University repositories (middleware, integration
platform, canonical model, SDK, SITS/Salesforce middleware) and their docs.
Where the conventions here conflict with the global guidance, these win.

The repositories are Bitbucket-hosted, so pull requests go through `bkt`.

## Commits and pull requests

Commits follow the team's style: the ticket number at the front of the
subject, e.g. `MW-124: Add structured logging foundation`.

Pull requests:

- Open a pull request only when asked, and always as a draft.
- One pull request per ticket, targeting `develop`. Arden work is not built as
  a `gh stack`.
- The ticket number always goes at the front of the title, e.g.
  `MW-124: Add structured logging foundation`.
- Never leave the description empty. There is no required format beyond that,
  so the global pull request guidance applies.
- Descriptions skip the context paragraph; the readers wrote the tickets. Say
  what the change does technically and, where it follows an existing package
  or pattern, only where it differs and a short why.
- Use event names over contract codes.

The team is publishing further PR guides and conventions to their channels;
update this file as they land.

## Canonical model releases

In `arden-canonical-model`, merging to `develop` only validates. The
`.changeset/*.md` files on a branch are pending bump intents; nothing
versions or publishes until the release step runs. That step bumps each
package by its pending intents, writes the changelogs, stages the publish to
npm with `pnpm stage publish`, and commits "Release [skip ci]" back to the
branch it ran on.

The release step runs in two ways:

- **Merge to `main`**, the usual route: a `develop` → `main` pull request.
- **`StageRelease`**, a custom pipeline started by hand against any branch
  (Bitbucket → Pipelines → Run pipeline, or `bkt`). It cuts a release
  without going through `main`; the release commit lands on that branch and
  reaches `main` at the next merge.

Because the publish is staged, check the registry before treating a release
as live. Starting a release publishes for every consumer, so it waits for the
user's say-so.

To run `StageRelease` with `bkt`: check which changesets are still pending,
start it with `bkt pipeline run --ref develop --selector-type custom
--selector-pattern StageRelease`, poll the run until it finishes, then check
npm. A person has to approve the staged publishes on npm.

A pull request that depends on a package still staged on npm fails its
pipeline at validate. That is expected and needs no code change. To verify
such a branch before the publish: build the package in its own checkout and
pack it as a tarball, install the tarball into the branch's worktree, run
the full `pnpm validate`, then restore `package.json` and `pnpm-lock.yaml`.
To wait for the publish, check npm every two minutes for up to an hour; when
the package is live, add the dependency, validate and push.

## Jira workflow

Keep your own Jira tickets in step with the work so the team sees progress,
without asking: assign yourself and move to Work Started when work begins,
"PR raised/updated" when the pull request is ready for review, and "Ready
for End to End testing" when it merges. Comments and field edits still need
an explicit ask. Never move a teammate's ticket.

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

- Before taking a ticket, check Jira, the branches on origin, `bkt pr list`
  and the team chats for an owner. Skip a ticket someone else has a branch
  or pull request for.
- A change with no ticket is made only on the user's say-so, and its pull
  request is opened as they direct.
- A Jira ticket can be stale against the code. Compare it with the current
  repo and the sibling package on `origin/develop` before planning.
- Update local `develop` with `git fetch origin develop:develop`, which
  leaves the main checkout's branch alone. Check the fetch succeeded, then
  cut the worktree from `origin/develop` with `--no-track`.
- Commit, push and open a pull request each on its own ask.
- Never push `develop`. Push with an explicit refspec.
- Never print secrets. Never run `j --debug`; it prints the auth header.

## Building a package from a sibling

When a ticket is mostly a copy of a sibling package: copy the files from the
sibling branch one per command, write the package files from the ticket,
install, generate the schema, add a minor changeset and validate. Check the
copies are byte-identical against an archive of the sibling branch, and
again after committing, because the commit hooks reformat. Make two commits:
the package, then the changeset.

## Spikes and epic reviews

- A spike builds nothing, so it needs no worktree. Assign the ticket, read,
  and write the findings as a draft note under `Work/Arden/Spikes/` in the
  user's vault. Nothing goes to Jira without their go-ahead.
- An epic review uses one agent per epic reading Jira, then a synthesis:
  overview, stages, dependency diagram and ranked concerns. The user wants
  the result as an artifact, not a markdown file.

## Working a pull request

- **Status.** `bkt pr list --mine --json` ignores `--state`, so read
  `.state` from the JSON. Use `bkt pr checks` and the deployments API for
  pipelines, and `bkt pr view <id>` where the number is known. An empty
  listing can be a failed call; check before reporting that there are none.
- **Marking ready.** `bkt pr edit --reviewer` once per reviewer, then
  `bkt pr publish`, then confirm with `bkt pr view --json`. The usual
  reviewers for schema pull requests are Daniel Hadland
  (`{082003c8-1556-439e-8b67-70753da031f8}`), Kamil Zuzewicz
  (`{f2cae495-d9dc-4b71-92ad-71f24048b82c}`) and James Mackenzie
  (`{6ee85a09-dd4e-45ec-88ed-17e16ffea2ab}`). One approval is enough for a
  schema pull request.
- **Review comments.** Read them with `bkt pr comments --json`. "Changes
  requested" carries no text, so read the reviewer's comments and the chat
  thread to see what was asked. Check a reviewer's claim against the repo
  first and cite the source. A design argument gets a short reply; a real
  gap gets a fix. Post an approved reply as a child of the comment and check
  it landed in the right thread. After a fix, update the description so it
  does not go stale. Never add a `TODO` comment to placate a reviewer; a
  ticket is the route.
- **Rebasing.** Fast-forward local `develop` as under "Starting work". In
  the branch's worktree, rebase onto `origin/develop`, confirm the lockfile
  with a frozen install and validate.
- **Merging.** Only when asked: `bkt pr merge`, which uses the repo's
  default strategy and deletes the source branch. Merge past a reviewer's
  change request only when the user says so. Approving or merging a
  teammate's pull request needs an explicit ask each time.
- **After a merge.** Before removing the worktree, check it is clean and
  that nothing on the branch is missing from `origin/develop`. Afterwards
  confirm the branch is gone from origin.
- **Watching.** On "put a monitor on my PRs", run a background script that
  polls each pull request every 60 seconds and prints a line when state,
  draft, approvers, change requests or checks change, and one per new
  comment. Seed it with the existing comment ids so old comments are not
  reported, re-arm it when it expires, and drop a pull request once it
  merges. On "watch the pr", poll one pull request every five minutes for
  state, approvals, comments, pipeline and conflicts with `develop`. Check
  the script still exists before arming it. "stop the watch" ends it.
- The `babysit-pr` and `triage-prs` skills work here through `bkt`.
