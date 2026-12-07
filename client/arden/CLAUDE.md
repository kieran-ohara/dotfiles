# Arden

This folder holds the Arden University repositories (middleware, integration
platform, canonical model, SDK, SITS/Salesforce middleware) and their docs.
Where the conventions here conflict with the global guidance, these win.

The repositories are Bitbucket-hosted, so pull requests go through `bkt`.

## Commits and pull requests

Commits follow the team's style: the ticket number at the front of the
subject, e.g. `MW-124: Add structured logging foundation`.

Pull requests:

- One pull request per ticket, targeting `develop`. Arden work is not built as
  a `gh stack`.
- The ticket number always goes at the front of the title, e.g.
  `MW-124: Add structured logging foundation`.
- Never leave the description empty. There is no required format beyond that,
  so the global pull request guidance applies.
- Descriptions skip the context paragraph; the readers wrote the tickets. Say
  what the change does technically and, where it follows an existing package
  or pattern, only where it differs and a short why.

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

## Pull requests

Open a pull request only when asked, and always as a draft.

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

When a ticket reaches PR raised/updated, add the pull request's link to it
as a comment.
