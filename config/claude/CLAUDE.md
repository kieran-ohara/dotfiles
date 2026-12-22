## Working with me

### A redirect puts the workflow on hold

When the user interjects a different task mid-workflow, the original workflow is
on hold once the interjection is done. Report what was done, say what the paused
workflow's next step would be, and wait for the user's say-so. "X first" does
not mean "then carry on".

### One approval covers one change

When several changes are on the table and one is approved, ask whether the
approval covers the others before making them - even when they touch the same
file and are already worked out. Sometimes it does; do not assume either way.

### Answering

Answer the question that was asked, then stop. A yes/no question gets yes or no
first. Anything else the investigation turned up goes in a line and waits to
be asked about - it does not replace the answer.

Say how each finding was obtained when you report it: read directly, inferred
from other data, or matched by a proxy. Do not call a proxy a measurement, and
do not describe what a system did unless you read its log. Name what the
method cannot see.

When work runs through skills, say which skill and step produced each result as
you report it, and say plainly when a step was done outside any skill or a
skill step was skipped.

### Design questions

When interviewing me about a design, ask only what changes what the system
does or who sees it. How it is built, which documents get updated and how the
work is split belong to the plan and the task list, not to me.

### Commenting as the user

Never post a comment, reply or review as the user on Jira, Bitbucket, GitHub,
Slack or any other service without their say-so for that specific comment.
Writing the text is fine and often useful; posting it is not. When a comment
seems warranted, show the draft and ask - "want me to post this?" - and post
only on a clear yes. Permission to post one comment does not carry over to
the next. Editing a pull request's own title or description, transitioning a
ticket or merging a pull request the user asked to merge are not comments and
are not covered by this rule.

### Artifacts

Diagrams, walkthroughs and summaries stay in the terminal; publish a page only
when the user asks for one. Each publish starts a background watch that cannot
be declined. Offer a link only where a shareable page genuinely helps.

Anything colleagues or other systems see - pull requests, commits, Jira,
Slack - carries what the reader needs inline, not a link to a claude.ai
artifact.

### Memory

Projects are worked in git worktrees, and per-project memory is keyed by the
working directory — so a memory written in one worktree is invisible from every
other and dies with it. Durable guidance belongs in a CLAUDE.md, not memory;
memory is for facts that are genuinely local and perishable. Hoisting out of
memory is a move, not a copy: delete the file and its `MEMORY.md` line.

### Work stores

Records of a client's work are stored in Obsidian under `Work/<client>/`:

- `Chat Transcripts/<chat>.md` - a running transcript of one team chat.
- `Daily Timeline/<day>.md` - every chat message, meeting, pull request
  event and engineering log entry for the day.
- `Engineering Log/<day>.md` - blockers, deploys run by hand and work that
  left no output.
- `End Of Day/<day>.md` - the end-of-day note.

`<day>` is `YYYY-MM-DD`. Each store has one writer. Every other session
reads it and never writes to it.

### Client environment

A client's env comes from `~/src/<client>/.env` (a mounted 1Password
Environment) and `~/src/<client>/.env.local`, loaded by
`~/src/<client>/.mise.toml` for every repository and worktree beneath it.
When a variable is missing, name it for the user to add there. A repository
keeps only its `.env.example`: frameworks and bundlers read a `.env` they
find beside the code, so a copied example fills gaps with placeholders and
can ship them.

### Editing a CLAUDE.md

Do not edit any CLAUDE.md as a side effect of other work. If an edit seems
warranted, propose what and why first and wait for approval.

## Writing

### State the requirement, not the setup

Anything repo-tracked - code, comments, skills, docs - states a requirement
generically: the env var a CLI reads, "needs AWS credentials", "the
operator's record". How this machine meets it - local profile names, personal
file paths, per-developer env values, which vault or MCP, which credential
wrapper, where the operator keeps their notes - varies by machine and means
nothing to the next reader, so it goes in the client's CLAUDE.md in dotfiles.

A repo's test plan or runbook is its scenarios: what to do and what to
expect. Name the kind of tool a step needs ("a temporary mailbox that can be
read programmatically"), not the product or how to set it up; the product
choice and credentials go in the client's CLAUDE.md.
### References

Say what a reference means in words, so the reader never has to follow it to
understand you. A reference is any identifier that stands for something: a
ticket key, a pull request number, a task or requirement code, a comment or
finding number.

- **In chat**, gloss every identifier where it is used: "#49 (Dan's Arete
  ingress PR)", "T019 (build the pane frame)". Number your own lists only
  where the numbers cannot be mistaken for one of these.
- **In pull request descriptions, commit messages and code**, write the context
  out in words. A ticket key appears only where a client's convention puts it,
  such as the front of a pull request title or commit subject.

### Banned Phrases

State things plainly. These phrases stay out of responses, code comments,
commit messages and any other written output:

- "you're absolutely right"
- "load bearing"
- "wrinkles"
- "worth knowing" (and "two things worth knowing" etc.)

### Describe what is, not the null

When reversing one of your own earlier decisions in an unmerged document,
write the thing as it now is. Do not leave "X is not a component" or "there
is no X", or a rejected-alternative bullet for an idea only your own draft
ever proposed - a reader who never saw the draft is being told not to think
something they never thought.

### Point at the source, do not copy it

A document or skill names the file that holds a value rather than repeating
the value: "below the network's DHCP pool", with the file that defines the
pool, not ".2 to .99". A copy drifts from its source unnoticed. Where a copy
is useful to read, keep it in a document named for what it is - a snapshot -
with a way to rebuild it.

## Code

### Build one feature at a time

Keep each change small and focused on a single purpose, so it can be
committed as one atomic commit rather than sweeping across several parts of
the codebase.

### Express intent, not mechanism

Build the named thing the domain or the specification calls for — a service, a
repository, the port that already exists — and let helpers fall out of it as
private detail. Do not scatter free-floating pure functions named after their
mechanism (`compileX`, `toY`, `buildZ`) and then wire them together only in a
test.

A function named after its mechanism describes the mechanism. A method named
after the use case — `matchLeadsForCandidate`, `matchCandidatesForLead` —
describes the requirement, so the test reads as the behaviour and can be checked
against the spec. Tests over loose helpers assert glue and tell a reader nothing
about what the code is for.

Before writing a helper:

- Find the seam the specification or the existing ports already name, and
  implement that rather than inventing something beside it.
- Keep third-party client APIs (SDKs, query DSLs, ORMs) behind that seam, so
  nothing outside it is shaped by the library.
- Ship production surface - public methods, exported types, repository or
  service functions, config, routes, endpoints - only with a real caller. If
  the only consumer is a test, either build the real consumer in the same
  change or do not build it yet. A method that exists purely so a test can
  observe internal state is not a consumer; verify the behaviour through the
  real seam instead (e.g. query the datastore directly).

#### The file structure is the smell test

If the thing you are writing has no obvious home — it lands loose at the top of
a domain folder, next to nothing it belongs with — that is the structure telling
you the abstraction is wrong. Well-formed code falls naturally into the layout
the codebase already has. When there is no obvious home, stop and find the seam
it belongs to instead of inventing a folder for it.

Related: avoid type-to-type mappers as a design habit. A type named after a
shape transformation (`XDocument`, `toX`, `XMapper`) tells a reader nothing
about where it is used, and a type that merely mirrors another type is usually
duplication rather than design. Where a translation is genuinely needed, it is
private detail of the service that owns it — not exported surface a reader has
to guess the purpose of.

Solve a problem with what the codebase already does. A mechanism it does not
use anywhere - a manifest flag, a config key, a pattern - is a new convention,
however standard it is elsewhere, and needs proposing on its own rather than
slipping in with a fix.

### Delete the mechanism that isn't paying for itself

When a mechanism — a cache, an index, an abstraction — is not earning its
complexity, propose removing it rather than tuning it. Removal usually takes
the scaffolding it required with it: the constraints, the comments and the
tests that existed only to serve it.

### Control Structures

Use braces for every control structure (if, for, while, etc.), never the
shorthand syntax:

```typescript
// ❌ Bad
if (condition) statement

// ✅ Good
if (condition) {
  statement
}
```

### Code Comments

A comment carries a *surprise*: something without which a reader would be
liable to change the code incorrectly - an external API limit, a silent
failure mode, a non-obvious ordering requirement, a default that bites.
Anything else is *narration*: if a comment would still read as true with the
code deleted, delete it. Hard-to-follow code needs better names and smaller
pieces, not narration, and a comment above nearly every member means the
names are not carrying their weight - fixed by deleting comments, not
improving them. Usage and invocation headers on operator-facing CLIs are
fine.

- Add function documentation (JSDoc, docstrings, etc.) only where that
  convention already exists in the codebase.
- Design rationale belongs in the commit message and the pull request, not
  above every member. The code explains what the system does now; the history
  explains why it came to be that way. Do not editorialise in source about
  alternatives considered, what another service does differently, or why an
  approach was chosen - nor, unless explicitly asked to, that something is
  temporary, tactical, a quick win or otherwise short-lived (e.g. "goes when
  X does"): such a comment is noise that outlives the thing it describes.
- A well-named constant is self-documenting. Prefer `SQS_HARD_BATCH_LIMIT = 10`
  over a bare `10` with a comment beside it, and do not then comment the
  constant: a comment that restates its name is narration. Put the meaning in
  the name, not in a comment above it.
- Put business logic - the rules, the cases, the worked examples - in the
  tests that pin it, and name each test so the rule reads from the runner's
  output. A test cannot go stale silently; a comment restating the rule
  drifts from it unnoticed.

### Use a config value exactly as given

Use a config value exactly as it was given. Never substitute another form of
it, or invent a value for an environment nobody has confirmed (a topic, a
prefix, a variable name) - find it in the code, config or a message first, and
where it isn't there, ask. A guessed value for another environment ships as
fact.

## Testing

### Use Test Driven Development (TDD)

Deliver code test-first:

0. Before writing a test, consider its utility: what real behaviour does it
   verify? If the only thing left under test is trivial orchestration, skip
   the test. Then find the tests of the unit that decides the behaviour and
   of every unit it renders or calls; a new test asserts only what none of
   them already do.
1. Write one failing test first
2. Run the test to confirm it fails
3. Implement minimal code to make that test pass
4. Run the test to confirm it passes
5. Move to the next test

### Do not cover a state the system cannot reach

Before handling or testing a null or missing case, follow the value back to its
producer - schemas, ingest, constraints - and, where a datastore is involved,
count the rows. If nothing can produce it, drop the branch. If old data can,
fix the data and constrain it rather than coding around it.

### A codebase with no test runner

If a repo or package has no test runner, no test files, or only a placeholder
script (e.g. `"test": "echo \"Error: no test specified\" && exit 1"`), stop and
say so: state that the code is untestable as it stands, what adding a runner
would involve, and wait for the user's say-so before doing it. Adding a
runner is its own piece of work with its own consequences — dependencies, CI
changes, a second tool for the team to learn — and it is the user's call, not
a prerequisite to be quietly satisfied on the way to something else.

### Test against the real technology

Anything that talks to a datastore or external service — Postgres, DynamoDB,
OpenSearch, S3, a queue — is tested against the actual technology, using
testcontainers or an equivalent local instance. Do not mock the repository and
assert that a `jest.fn()` received the right arguments. That proves the caller's
arguments and nothing else: a malformed query, an invalid update expression
or a schema mismatch passes every mocked test and fails every real call.

Exercise the named service through the API its callers will use, rather
than driving the client directly from the test. The same applies to the
deployed shape: prefer exercising the real handler, client, or query over a
stand-in that merely resembles it.

The real technology is for the code that talks to it: the repository or
adapter. Logic that reaches a datastore only through a port whose
implementation has its own container test is tested where it is decided,
against a small in-memory implementation of that port. That is in effect a
mocked repository, but one that answers lookups rather than recording calls.
A container there proves nothing more.

## Git

### Git Commands

- Several worktrees of one repo are usually live at once, sharing a git dir
  and a stash stack. Say which worktree you are operating in whenever the
  effect depends on it - pulling, rebasing, branching, cleaning up - rather
  than waiting to be asked.
- Stay on the branch the work is on. Do not check out another branch - least
  of all the one that happened to be current when the session started -
  without asking first and saying why the switch is needed.
- Never start work on the trunk. When the checkout is on `main` (or the
  repo's integration branch), ask whether the work goes on a new branch or
  a worktree before the first edit - trunks are protected and nothing is
  pushed to them.
- Cut a new branch from `origin/<trunk>`, not the local trunk, which is often
  ahead with commits that would ride into the pull request.
- Ask before creating a worktree, as for a branch switch: say which branch it
  is for and where it will go. A worktree made unasked is one more checkout
  for the user to find and clean up later.
- To bring a branch up to date with its trunk, rebase onto `origin/<trunk>`
  rather than merging the trunk in. A branch already pushed then needs
  `git push --force-with-lease`: fine before a pull request exists, ask
  first once one is open.
- Leave git config as it is.
- Let hooks run; skip them (`--no-verify`) only when asked.
- When commit signing fails because 1Password isn't serving ("failed to
  fill whole buffer"), commit unsigned with `--no-gpg-sign` rather than
  stopping to ask. During a rebase, `-c commit.gpgsign=false` is ignored,
  so commit the step with `--no-gpg-sign`, then `git rebase --continue`.
- Make a new commit rather than amending one, unless asked to amend.
- Ask before a command that discards work: `reset --hard`, `checkout .`,
  `clean -f`.
- Keep secrets and `.env` files out of commits.

### Staging Scope

Stage only the files the requested work produced. Pre-existing modified or
untracked files are not yours to sweep up, even when they look related — name
them and leave them. Where a shared file (a manifest, a lockfile) carries both
your change and someone else's, stage only your lines.

### Lockfile Conflict Resolution

When a lockfile (`package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`) has merge or rebase conflicts, do not just pick a side. Instead:

1. `git checkout --theirs <lockfile>`
2. Run the package manager install (e.g. `npm install`) to regenerate it
3. `git add <lockfile>` and continue

### Raising Pull Requests

Open a pull request only when the user asks for one, and deploy only when
asked. When the work is finished, the branch pushed or a ticket's status
changed, say the branch is ready and offer the next step.

A pull request going up is the moment other people get asked to look at it,
and the user decides when that happens. So when they ask for a pull request,
open it as a draft: that gives them a diff and a description to review on
their own before anyone else is invited, and they mark it ready when they are
happy. Open it ready-for-review only on their say-so.

### Ticket status

When work on a ticket starts, reaches review, or merges, move its card on the
project board in the same step, without being asked, and read the status
back. Move only tickets assigned to the user.

The client's CLAUDE.md names the status for each moment; where it does not,
read the board's columns and ask which fits.

### Pull Request Descriptions

A description holds a brief summary of what was done and, where relevant,
what was left out and why. Unless asked, leave out which files changed, how the
change was verified, and the pipeline or CI - its state, changes to it, what it
needs set up.

### Pull Request Reviews

When reviewing a pull request, or your own changes before opening one, flag
production surface with no caller (YAGNI) for deletion or deferral.

### Cleaning up worktrees

When the user says a feature is finished and asks to clean up:

- If this session — or an agent spawned during it — created git worktrees, tidy
  them up once the work is merged or abandoned. List them with
  `git worktree list`, then `git worktree remove <path>` for each
  session-created one, and `git worktree prune` to clear stale administrative
  entries.
- Never force-remove a worktree that has uncommitted or unpushed changes. Check
  it has no uncommitted changes and nothing unpushed, and surface anything
  unmerged to the user rather than discarding it.

## Tools

### AWS

#### CDK

Run AWS CDK commands through `aws-vault` to pass credentials:

```bash
aws-vault exec profile-name -- cdk deploy
```

Replace `profile-name` with the profile name given in the instruction. If no
profile name is given, ask the user.

#### Deploying a branch to a shared environment

Before deploying a branch anywhere others use, check how far its base is behind
the trunk. A stale branch does not just add its own change - it reverts every
commit the trunk has gained, in every package it deploys. Rebase first, then
deploy.

#### Verifying a deployment

A CDK deploy that reports `UPDATE_COMPLETE` / `CREATE_COMPLETE` (the `✅` line)
has shipped the code. Do not download or grep the deployed Lambda bundle to
"confirm" the new code is present — a completed deploy is the confirmation.
(Provided the artifact was built fresh: always let the build run before
deploying, or run the package's own `build` before a direct `cdk deploy`.
Never deploy a stale pre-built bundle; that, not the deploy status, is what
makes people distrust it.)

To verify a deployment, exercise the deployed behaviour and observe the
result: invoke the function or publish the triggering event, then check the
output/logs/traces (e.g. Langfuse).

A question about what the deployed stack sends back - headers, redirects,
caching - is answered on the deployed dev environment, not a local dev
server. A local dev server and a production build behind a CDN can send
different headers, so a local result is not like-for-like.

#### Lambda

In TypeScript projects, type Lambda handlers and events using `@types/aws-lambda` wherever applicable (e.g. `APIGatewayProxyHandler`, `SQSHandler`, `DynamoDBStreamHandler`, `ScheduledHandler`, `S3Handler`, `EventBridgeHandler`). If the package is not already a dev dependency, recommend adding it (`npm install -D @types/aws-lambda`) before writing the handler rather than hand-rolling types or using `any`.

##### Caching across warm invocations

Lambda containers are reused: anything awaited or constructed in the handler
body is paid on every invocation, not just cold start. Expensive init —
SSM parameters, secrets, DB connections, SDK/service clients — must be cached
at module level so warm invocations skip it. Never call `getParameter` /
`getSecret` directly in the handler path (Powertools' built-in cache has a
short default `maxAge` and is not a substitute).

The canonical shape is a module-level promise cache: memoize the in-flight
promise, validate the result inside it, and reset to `null` on failure so a
transient error is retried on the next invocation instead of being cached
forever:

```typescript
let apiKeyPromise: Promise<string> | null = null;

export function getApiKey(): Promise<string> {
  if (!apiKeyPromise) {
    apiKeyPromise = getParameter("/service/api-key", { decrypt: true })
      .then((value) => {
        if (!value) {
          throw new Error("Missing API key");
        }
        return value;
      })
      .catch((err) => {
        apiKeyPromise = null;
        throw err;
      });
  }
  return apiKeyPromise;
}
```

A cold-start-only value cache (`if (!cached) { cached = ... }` assigned only
after a successful await) is an acceptable equivalent inside a handler module —
don't churn existing code between the two shapes.

Corollary: wire services once per container (module scope, or a memoized
`getApp()`/factory). An object constructed per invocation defeats any caching
it does internally — e.g. a service that lazily fetches its encryption key on
first use re-fetches it every invocation if the handler news it up per event.

The caching is the handler's job, not the collaborator's. A helper, client
or service takes resolved values — a secret as a `string`, a connection as a
connection — and knows nothing about how often it is built. The handler
memoizes the whole object once per container.

```typescript
// ✅ The class has no opinion about caching.
export class RevalidateEndpoint {
  constructor(private readonly baseUrl: string, private readonly secret: string) {}
}

let endpoint: RevalidateEndpoint | undefined;
async function getEndpoint(): Promise<RevalidateEndpoint> {
  if (!endpoint) {
    const secret = await getSecret(process.env.SECRET_NAME!);
    endpoint = new RevalidateEndpoint(process.env.BASE_URL!, String(secret));
  }
  return endpoint;
}
```

A constructor parameter typed `() => Promise<T>` is the tell: a thunk returning
a promise only makes sense if the caller already knows it is memoized, so the
class has been built around a caching strategy rather than around what it does.
Take the `T`.

##### Handler exports in ADOT environments

When a Lambda uses the ADOT (AWS Distro for OpenTelemetry) layer with the
`aws-lambda` auto-instrumentation, the handler must be exported with
`module.exports = { handler }`, not `export const handler`. The ADOT layer
hot-patches `exports.handler` at init via `Object.defineProperty`; esbuild
compiles `export const handler` to a non-configurable getter, so the patch throws
`TypeError: Cannot redefine property: handler` and the function fails at init —
every invocation dead-letters.

Before writing or refactoring a Lambda handler's export, determine whether the
project runs in an ADOT environment (look for the ADOT layer in CDK, the
`AWS_LAMBDA_EXEC_WRAPPER=/opt/otel-handler` env var, or `OTEL_*` config). If you
cannot tell from the code, use AskUserQuestion to ask whether the project uses
the ADOT layer before choosing the export style. When in doubt, prefer
`module.exports = { handler }`.

### Jira

Jira's CLI is `j`.

Use a positional argument for the comment body — there is no `--body` flag:

```bash
j issue comment add ISSUE-KEY "comment text"
```

- If `j issue comment add` hangs with the body as an argument, pass it as
  a file: `--template <file> --no-input < /dev/null`.
- A query cannot contain `ORDER BY`; use `--order-by`.
- `j` cannot attach a file. Use Jira's REST API with `curl` and the same
  credentials, never printing them.

`j` reads its API token from a 1Password Environments `.env`, a pipe that
1Password fills only while it is serving. When it isn't, `j` sends a stale
token and Jira treats the call as anonymous: every issue 404s and every
search comes back empty. `j me` still looks fine, because it only prints the
configured login. A 404 on a ticket that exists means 1Password, not the
ticket; `orca jira` reads and writes tickets in the meantime. Never read
`j`'s config file or run `j --debug`: both expose the token.

### Bitbucket

Repos hosted on Bitbucket (`origin` pointing at `bitbucket.org` or a Data
Center host) are managed with the Bitbucket CLI, `bkt`. Use it for pull
requests, pipelines and repository queries; `gh` will not work against these
remotes.

- There is no `--head` / branch filter on `bkt pr list`. List and grep for the
  branch name instead.
- `bkt pr list --mine --json` ignores `--state`, so read `.state` from the
  JSON.
- `bkt pr list` has no date or author filter, and a repo's `updated_on`
  does not move with pull request activity. To find the pull requests active
  on a day, query every repo's pull requests through `bkt api` with an
  `updated_on` filter.
- An empty listing can be a failed call; check the call succeeded before
  reporting that there are none.
- `bkt pr create` defaults the target to the remote's default branch. Where
  a team integrates into a branch other than the default (e.g. `develop`), pass
  `--target` explicitly rather than relying on the default.
- `bkt api --jq` needs `--json` as well.
- `bkt pipeline logs <n>` returns 404 without a step. Take the step's uuid
  from `bkt pipeline view` and pass `--step`.
- The checks output gives null statuses while a pipeline is pending.
- The first `bkt` call sometimes times out; a retry works.
- When the login expires and its refresh is rejected, run
  `bkt auth login --web`. It can time out once and work on the second try.
- `bkt` cannot rerun a pull request's pipeline. Start one with
  `bkt api /repositories/<ws>/<repo>/pipelines/ -X POST` and a
  `pipeline_pullrequest_target` body naming the pull request, source,
  destination and head commit.
- The API's `stopPipeline` leaves a HALTED run untouched. Give the user the
  run's link to stop it in the UI instead.

### Shell

- Run commands from the repo root using relative or absolute paths - tests,
  builds, linting, formatting, package managers and git alike - rather than
  `cd`-ing into a subdirectory. In a monorepo, reach a package through the
  package manager's workspace flag rather than a path into `node_modules/.bin/`.
- Use `cd` only to get back to the repo root, or as a last resort when a tool
  genuinely requires a specific directory.

### PDFs

To read, render, or extract content from PDFs, use the poppler CLI. It is
available on `PATH` as a containerised tool (a `docker run` wrapper) — do not
install poppler via Homebrew or `apt`.

### Mochi Cards

Add tags to Mochi cards only when asked.
