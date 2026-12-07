# Claude

## Development Principles

These principles MUST be followed at all times.

### Build one feature at a time.

- Changes to the codebase should be small.
- Changes should be focused on a single purpose at a time.
- Changes should be able to be committed to git as single, atomic commits.
- Do NOT make sweeping changes across multiple parts of the codebase at once.

When several changes are on the table and one is approved, ask whether the
approval covers the others before making them - even when they touch the same
file and are already worked out. Sometimes it does; do not assume either way.

### Fix it in the change that owns it

When a change already touches a piece of code and that code has a problem
worth fixing, fix it there. Do not defer it to a follow-up ticket to keep the
diff small or to protect a reviewer's time: these repos are worked solo, so
the separate review that deferral buys does not exist. Raise a ticket only
for work that genuinely sits outside the change.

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
carries only a rule no single scenario holds. No scenario asserts an absence -
what does not appear, or what stays unchanged.

Nor does it describe the system as it stands today - the dialog as it is now,
"exactly as it does today". Existing behaviour carries on unless the request
says otherwise, so a spec does not restate it, either as a comparison or as a
requirement that it stay unchanged. Where the request changes something, the
spec states the new behaviour. The evidence that prompted the work, such as
production figures, may stay.

Functional requirements do not restate the user stories' acceptance
scenarios. A requirement earns its place only by saying what no scenario
does: a rule across scenarios, or a case none of them covers.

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

### A redirect puts the workflow on hold

When the user interjects a different task mid-workflow, the original workflow is
on hold once the interjection is done. Report what was done, say what the paused
workflow's next step would be, and wait for an explicit go-ahead. "X first" does
not mean "then carry on".

### Express intent, not mechanism

Build the named thing the domain or the specification calls for — a service, a
repository, the port that already exists — and let helpers fall out of it as
private detail. Do NOT scatter free-floating pure functions named after their
mechanism (`compileX`, `toY`, `buildZ`) and then wire them together only in a
test.

A function named after its mechanism describes the mechanism. A method named
after the use case — `matchLeadsForCandidate`, `matchCandidatesForLead` —
describes the requirement, so the test reads as the behaviour and can be checked
against the spec. Tests over loose helpers assert glue and tell a reader nothing
about what the code is for.

Before writing a helper:

- Find the seam the specification or the existing ports already name, and
  implement **that** rather than inventing something beside it.
- Name methods for what a caller does, not for what the code does internally.
- Keep third-party client APIs (SDKs, query DSLs, ORMs) behind that seam, so
  nothing outside it is shaped by the library.
- Never ship production surface with no caller. If the only consumer is a test,
  either build the real consumer in the same change or do not build it yet.

Where a datastore or external service is involved, exercise the named service
against the real technology **through the API its callers will use**, rather
than driving the client directly from the test.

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

### Let the stylesheet do layout

Before adding code for a presentation concern — truncating, aligning, fitting,
sizing — read what the stylesheet already does. Alignment, one-line clipping
and digit width are CSS's job (`tabular-nums`, `truncate`, `min-w-0`), and code
layered on top of them re-decides at a width the stylesheet was never asked
about. When rendered output contradicts the source, compile the rule and check
it before editing code.

A component carries no outer margin - it does not know where it is placed.
The container that places it owns the space between its children (`gap`, a
grid's row gap) and any rule drawn between them, as its own padding and
border.

### Use Test Driven Development (TDD)

Code should be delivered using the Test Driven Development approach:

0. Before writing a test, consider its utility. What real behaviour does it
   verify? A test that mocks everything and only asserts glue wiring is
essentially worthless — if the only thing left under test is trivial
orchestration, skip the test.
1. Write ONE single failing test first
2. Run the test to confirm it fails
3. Implement minimal code to make that test pass
4. Run the test to confirm it passes
5. Move to the next test
6. Suggest refactoring opportunities when appropriate

#### Never test the library's behaviour

A test must exercise code **we** wrote. A test whose assertion would still pass
against an empty project — because the behaviour under test belongs to the
library, not to us — verifies the library's own test suite and costs a reviewer
time to read. Delete it rather than write it.

**Zod schemas are the most common offender**, because a schema is a declaration
with no logic in it: there is no branch to cover and no function to call. Asking
"does `z.string()` reject a number?" is asking whether Zod works.

```typescript
// ❌ Worthless — these assert Zod's own semantics
it("accepts a number for low", () => {
  expect(Schema.safeParse([{ low: 400, high: 450 }]).success).toBe(true);
});
it("accepts a null low", () => {                    // z.number().nullable()
  expect(Schema.safeParse([{ low: null }]).success).toBe(true);
});
it("rejects a missing required field", () => {      // required means required
  expect(Schema.safeParse([{}]).success).toBe(false);
});
it("accepts two entries", () => {                   // z.array() holds elements
  expect(Schema.parse([a, b])).toHaveLength(2);
});

// ✅ Worth keeping — asserts a DEFENSIVE SETTING whose removal breaks
// production silently, and which nothing else catches
it("strips an unmodelled key rather than rejecting the whole payload", () => {
  const result = Schema.parse([{ ...valid, unmodelled: "x" }]);
  expect(result[0]).not.toHaveProperty("unmodelled");
});
```

The last test earns its place because adding `.strict()` would make
every LLM extraction return `parsed: null` in production, and no other test in
the suite would fail. That is the bar: *what silent breakage does this catch
that nothing else does?* If there is no answer, do not write it.

Where a schema's real behaviour matters, test it where the behaviour is:

- What the **model** produces against it — a live extraction test asserting the
  shape that came back.
- What the **projection or consumer** does with it — assert the output of the
  code that reads the parsed value.

The same rule covers every dependency, not just Zod: do not test that the AWS
SDK marshals a request, that the framework routes a path, that the date library
adds a day, or that the ORM builds valid SQL for a query with no logic of ours
in it.

#### Write the expected value out

Write a test's expected value literally - the URL, the string, the number -
rather than building it with the helper the code under test uses. A test that
calls `leadAddress(...)` for its expectation agrees with the code by
construction, and the reader has to run the helper in their head to know what
is asserted.

#### Prove a new test can fail

Knowing the rule above does not catch a test that cannot fail. After writing
one, delete the clause it covers — the `.max()`, the refine, the prop, the
guard — run it, and expect red. If it still passes, it is asserting a library's
behaviour or the input never reaches the code under test. Do this before
claiming a red/green cycle happened. Where a test counts calls, settle the work
before asserting rather than putting `waitFor` on the count, which passes the
moment the count is right and never sees it go wrong.

#### Set a test up where it can be read

A test reads top to bottom: what it starts from, what happens, what it
expects. Write the setup out in the test - the actions dispatched, the
leads served, the props passed - rather than folding it into helpers
defined elsewhere in the file, so a reader understands the test without
looking anything up. Match how the file's existing tests are written.

A helper earns its place only by hiding noise no test is about: the
providers a component renders in, an `act()` wrapper, a fixture's
irrelevant fields. One named after what it builds (`after`, `shown`,
`restartedIn`) is setup moved out of sight, and goes back in the test.

#### Test each rule once, where it lives

A rule is tested at the level that holds it: a reducer's or selector's rule
in its own tests, a component's rendering in its own, and a composing
component's tests only for the wiring between them. A higher-level test that
fails only when a lower-level one does is duplication; delete it. Check by
breaking each rule in turn and recording which tests fail: a test that never
fails alone goes, and a wire nothing catches gets one test.

#### Test each behaviour once, where it is decided

Before adding a test, find which unit makes the decision it asserts and check
whether that unit's own test already covers it. A parent asserts the wiring
between its children, not their behaviour again; a pass-through gets one
assertion in the test that already covers its neighbours, not a test of its
own; a value-agnostic handler is not parameterised over values it never
branches on.

A further assertion about a flow an existing test already drives goes into
that test, not into a sibling with the same setup. A variation earns its own
test only where its setup differs.

When code moves to another unit, its tests move with it in the same change,
into that unit's test file. Once it has moved, drop any assertion about
behaviour a dependency now owns (a toast timing out, a dismiss control) in
favour of that dependency's own tests.

#### Do not cover a state the system cannot reach

Before handling or testing a null or missing case, follow the value back to its
producer - schemas, ingest, constraints - and, where a datastore is involved,
count the rows. If nothing can produce it, drop the branch. If old data can,
fix the data and constrain it rather than coding around it.

#### Use the test setup the codebase already has

TDD is followed using the **established test patterns of the codebase** — its
runner, its config, its file naming, its directory layout. Match what is there.

Do NOT introduce test infrastructure into a codebase that has none. If a repo or
package has no test runner, no test files, or only a placeholder script (e.g.
`"test": "echo \"Error: no test specified\" && exit 1"`), that is not an
invitation to add one. Stop and say so: state that the code is untestable as it
stands, what adding a runner would involve, and ask for explicit instruction
before doing it. Adding a runner is its own piece of work with its own
consequences — dependencies, CI changes, a second tool for the team to learn —
and it is the user's call, not a prerequisite to be quietly satisfied on the way
to something else.

The same restraint applies to changing an existing setup: do not swap runners,
add a second one alongside the first, or restructure test layout because a
different approach would suit the code better. Work within what exists, or ask.

#### Test the real technology, never a mock of it

Anything that talks to a datastore or external service — Postgres, DynamoDB,
OpenSearch, S3, a queue — is tested against **the actual technology**, using
testcontainers or an equivalent local instance. Do NOT mock the repository and
assert that a `jest.fn()` received the right arguments. That proves the caller's
arguments and nothing else: not that the query parses, not that the update
expression is valid, not that the schema matches. A mocked repository cannot
fail the way the real one does — a malformed query or update expression passes
every mocked test and fails every real call.

The same applies to the deployed shape: prefer exercising the real handler,
client, or query over a stand-in that merely resembles it.

#### Tests must stand alone

Each test sets up everything it asserts on and shares no mutable state with any
other test. No test may rely on a previous test having written a row, seeded a
fixture, or left a client in a particular state. Ordering is not a contract — a
test that passes only in sequence is testing the sequence.

The check that catches this: run the test on its own (e.g. `jest -t '<name>'`).
If it passes in the suite but fails alone, it is asserting another test's side
effects. Where tests share a container or database, give each one its own key,
row, or namespace rather than reusing an identifier.

#### Do not touch tests outside the work

Change a test only when the work you were asked to do requires it: the behaviour
it covers has changed, or your change breaks it. A test that merely sits nearby,
reads badly, or carries a misleading name is not yours to edit.

Confirm it broke rather than assuming: restore the pre-change file and run it
against the new code. A test that still passes is not yours to touch, however
badly it reads - and a task list saying to update it, including one you wrote
yourself in a spec, is not a licence.

This applies above all to **renaming**. Never rename a test on your own
initiative. A name that no longer matches what the test asserts is worth
raising, not silently fixing: say which tests and why, and let the call be made.
Unrequested renames pad a diff the reviewer needs kept small, and they change
the shared vocabulary of the suite without anyone having agreed to it.

The same restraint covers deleting tests, retitling `describe` blocks, and
tidying assertions that are not in your way. Flag freely; edit narrowly.

#### Loading skeletons get no tests and no stories

A skeleton is a static placeholder with no behaviour of its own. Do not write a
test for it or a Storybook story of it. Where its fit matters (e.g. it reserves
room for a heading), check that by looking at the page it stands in for.

#### Find elements by test id, never by their copy

In UI tests, locate elements with `data-testid` (`getByTestId`,
`queryByTestId`, `within(scope).getByTestId(...)`). Do **not** find them by
matching rendered prose — `getByText` / `queryByText` / `findByText` against a
sentence the component displays.

Rewording a message is a copy decision, not a behaviour change, but a text
query fails on it. Worse, the assertion duplicates the translation, so the test
starts fighting i18n: the same test cannot pass in two locales, and the string
in the test drifts from the one in the translation file.

Role and label queries are fine and often better — `getByRole("button", {name})`,
`getByRole("region", {name})`, `getByLabelText(...)` — because they identify an
element by its role and accessible name, which is behaviour, not decoration.

When a component gains a new visible state, give it a `data-testid` in the same
edit rather than reaching for its text afterwards. Name the id after the state,
prefixed by the feature (e.g. `cv-extraction-nothing`). Reach for
`toHaveTextContent` with a short substring only when a test must distinguish
*which* of several messages rendered — never as the way to find the element.

### Follow the Twelve-Factor App

We follow the [Twelve-Factor App](https://12factor.net/) methodology closely.

**Especially important: Factor III - Config**

- Store configuration in environment variables, never in code
- Never commit secrets, credentials, or environment-specific config to version control
- Use `.env` files locally (gitignored) and environment variables in production
- Configuration should vary between deployments (dev, staging, prod) without code changes
- Use a config value exactly as it was given. Never substitute another form of
  it, or invent a value for an environment nobody has confirmed (a topic, a
  prefix, a variable name) - find it in the code, config or a message first,
  and where it isn't there, ask. A guessed value for another environment ships
  as fact.

## AWS

### CLI

Standard AWS CLI commands should be executed directly with AWS_PROFILE environment variable.
**DO NOT use aws-vault for standard AWS CLI commands.**

#### Usage Examples

```bash
# List buckets
AWS_PROFILE=profile-name aws s3 ls

# Delete a bucket
AWS_PROFILE=profile-name aws s3 rb bucket-name
```

### CDK

AWS CDK commands **MUST** be executed using `aws-vault` to pass credentials.
**ONLY use aws-vault for CDK commands, never for standard AWS CLI commands.**

#### Usage Examples

```bash
# Deploy a CDK stack
aws-vault exec profile-name -- cdk deploy
# Synthesize CloudFormation templates
aws-vault exec profile-name -- cdk synth
# Destroy a stack
aws-vault exec profile-name -- cdk destroy stack-name
# List all stacks
aws-vault exec profile-name -- cdk list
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
has shipped the code. Do **not** download or grep the deployed Lambda bundle to
"confirm" the new code is present — a completed deploy is the confirmation.
(Provided the artifact was built fresh: always let the build run before
deploying — e.g. `turbo run deploy:dev`, which builds first, or run the
package's own `build` before a direct `cdk deploy`. Never deploy a stale
pre-built bundle; that, not the deploy status, is what makes people distrust it.)

To **verify a deployment**, exercise the deployed behaviour and observe the
result — invoke the function or publish the triggering event, then check the
output/logs/traces (e.g. Langfuse) — rather than inspecting the code artifact.

### Lambda

Use **AWS Lambda Powertools for TypeScript** (`@aws-lambda-powertools/*`) as the standard toolkit for all Lambda handlers:

- **Logger** (`@aws-lambda-powertools/logger`) — structured JSON logging. Set `serviceName` per handler.
- **Parameters** (`@aws-lambda-powertools/parameters`) — retrieve secrets and config from Secrets Manager, SSM, etc. Use `getSecret()` for API keys rather than passing them as plaintext environment variables.
- **Batch** (`@aws-lambda-powertools/batch`) — use `BatchProcessor` with `processPartialResponse` for any Lambda triggered by SQS or DynamoDB Streams. This handles partial batch failures correctly (reports `batchItemFailures`).
- **Idempotency** (`@aws-lambda-powertools/idempotency`) — use for handlers where at-least-once delivery requires deduplication.

Do NOT roll your own batch processing, structured logging, or secrets retrieval when Powertools provides it.

In TypeScript projects, type Lambda handlers and events using **`@types/aws-lambda`** wherever applicable (e.g. `APIGatewayProxyHandler`, `SQSHandler`, `DynamoDBStreamHandler`, `ScheduledHandler`, `S3Handler`, `EventBridgeHandler`). If the package is not already a dev dependency, recommend adding it (`npm install -D @types/aws-lambda`) before writing the handler rather than hand-rolling types or using `any`.

#### Caching across warm invocations

Lambda containers are reused: anything awaited or constructed in the handler
body is paid on **every** invocation, not just cold start. Expensive init —
SSM parameters, secrets, DB connections, SDK/service clients — must be cached
at module level so warm invocations skip it. Never call `getParameter` /
`getSecret` directly in the handler path (Powertools' built-in cache has a
short default `maxAge` and is not a substitute).

The canonical shape is a module-level **promise cache**: memoize the in-flight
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

Corollary: wire services **once per container** (module scope, or a memoized
`getApp()`/factory). An object constructed per invocation defeats any caching
it does internally — e.g. a service that lazily fetches its encryption key on
first use re-fetches it every invocation if the handler news it up per event.

The caching is the **handler's** job, not the collaborator's. A helper, client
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

Memoize the object, not the value inside it. Caching a secret behind a
`getSecret()` thunk while newing up its consumer per invocation caches the cheap
part and repeats the rest.

#### Handler exports in ADOT environments

When a Lambda uses the ADOT (AWS Distro for OpenTelemetry) layer with the
`aws-lambda` auto-instrumentation, the handler **must** be exported with
`module.exports = { handler }`, **not** `export const handler`. The ADOT layer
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

## Jira

Claude has access to Jira via the Jira CLI (`j`). Use it to view, create, update, and search for issues.

### Adding Comments

Use a positional argument for the comment body — there is no `--body` flag:

```bash
j issue comment add ISSUE-KEY "comment text"
```

## Bitbucket

Repos hosted on Bitbucket (`origin` pointing at `bitbucket.org` or a Data
Center host) are managed with the Bitbucket CLI, whose binary is **`bkt`** —
installed by the `bitbucket-cli` formula from the `avivsinai/tap`. Use it for
pull requests, pipelines and repository queries; `gh` will not work against
these remotes.

```bash
bkt pr list                 # open PRs in the current repo
bkt pr list --mine          # your PRs across all repos
bkt pr view <id>            # description, state, source -> target
bkt pr create               # source defaults to the current branch
bkt pipeline list           # Cloud pipelines
```

Notes:

- There is no `--head` / branch filter on `bkt pr list`. List and grep for the
  branch name instead.
- `bkt pr create` defaults the target to the **remote's default branch**. Where
  a team integrates into a branch other than the default (e.g. `develop`), pass
  `--target` explicitly rather than relying on the default.
- `--json` plus `--jq` is supported on commands that produce structured output.

## Commenting as the user

Never post a comment, reply or review as the user on Jira, Bitbucket, GitHub,
Slack or any other service without their explicit permission for that specific
comment. Writing the text is fine and often useful; posting it is not. When a
comment seems warranted, show the draft and ask - "want me to post this?" - and
post only on a clear yes. Permission to post one comment does not carry over to
the next. Editing a pull request's own title or description, transitioning a
ticket or merging a pull request the user asked to merge are not comments and
are not covered by this rule.

## Artifacts

Do not publish artifacts unprompted - diagrams, walkthroughs and summaries
stay in the terminal unless the user asks for a published page. Each publish
starts a background watch that cannot be declined. Offer a link only where a
shareable page genuinely helps.

Never link a claude.ai artifact from anything colleagues or other systems
see - pull requests, commits, Jira, Slack. Inline what the reader needs
instead.

## Git

### Git Commands

- For git commands involving file paths, `cd` to the root of the project first.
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
- Ask before creating a worktree, as for a branch switch: say which branch it
  is for and where it will go. A worktree made unasked is one more checkout
  for the user to find and clean up later.
- To bring a branch up to date with its trunk, rebase onto `origin/<trunk>`
  rather than merging the trunk in. A branch already pushed then needs
  `git push --force-with-lease`: fine before a pull request exists, ask
  first once one is open.

### Staging Scope

Stage only the files the requested work produced. Pre-existing modified or
untracked files are not yours to sweep up, even when they look related — name
them and leave them. Where a shared file (a manifest, a lockfile) carries both
your change and someone else's, stage only your lines.

### Commit Style

- **NEVER** use Conventional Commits format
- NO prefixes like `feat:`, `fix:`, `chore:`, `refactor:`, etc.
- Write plain, descriptive commit messages without any prefix conventions

### Lockfile Conflict Resolution

When a lockfile (`package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`) has merge or rebase conflicts, **never** just pick a side. Instead:

1. `git checkout --theirs <lockfile>`
2. Run the package manager install (e.g. `npm install`) to regenerate it
3. `git add <lockfile>` and continue

### Raising Pull Requests

Never open a pull request unless the user explicitly asks for one. Finishing
the work, pushing the branch, or a ticket moving to "PR raised" is not an
instruction to raise it - stop after the push and say the branch is ready.

A pull request going up is the moment other people get asked to look at it,
and the user decides when that happens. So when they ask for a pull request,
open it as a **draft**: that gives them a diff and a description to review on
their own before anyone else is invited, and they mark it ready when they are
happy. Open it ready-for-review only when they say so. One "raise the PR"
covers that pull request only, not the next piece of work.

Cut a pull request's branch from `origin/<trunk>`, not the local trunk,
which is often ahead with commits that would ride into the PR. Check scope
against the remote base (`git diff origin/main...HEAD`,
`gh pr view --json files`), never against local `main`.

### After the push

Commit, push, stop. Do not deploy to dev, and do not rebase, reorder or
otherwise restructure a `gh stack`, unless asked - offer, do not act. If a
change logically belongs on another layer of the stack, say so and leave it
where it is.

On a branch that already has a pull request, commit and push each accepted
change as it is made rather than holding it locally - review happens on
GitHub's diff, and the history gets squashed later. Push fast-forward;
never force-push a shared PR branch.

### Pull Request Descriptions

- Open with a brief "why" - provide context for the change
- Follow with a brief summary of what was done
- If relevant, note what was intentionally excluded and why
- Do NOT list or summarise individual file changes - reviewers can read the
  diff
- Do NOT include a "Test Plan" section, and do NOT describe how the change was
  verified anywhere in the description unless explicitly asked for
- Never mention the pipeline or CI in the description either - not its state,
  not changes made to it, not what it needs set up. If the change touched the
  pipeline, the diff says so - again, unless you are asked for it
- Keep it concise; respect the reviewer's time and intelligence

### Pull Request Reviews

When reviewing a pull request - or your own changes before opening one - apply
these in addition to checking correctness.

When relaying review feedback on a document - a spec requirement, a scenario,
a success criterion - quote the wording in question in the chat (before and
after, if it changed), not just its identifier. "FR-018 tightened" forces a
trip to the diff; the two lines it refers to do not.

#### YAGNI

Flag production surface that has no caller: public methods, exported types,
repository/service functions, config, routes, or endpoints that are exercised
only by tests, or by nothing at all. Unused code is a liability - delete it, or
defer it until a real consumer exists. A method that exists purely so a test can
observe internal state is NOT a consumer; verify the behaviour through the real
seam instead (e.g. query the datastore directly).

#### Spec-driven work (spec-kit / specify)

When the change came out of a spec-kit workflow (a `specs/<n>/` directory with
`spec.md` / `plan.md` / `tasks.md`), additionally check the spec against what
actually ships:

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

## Clean Up

When the user says a feature is finished and asks to clean up, run through these:

### Stacked branches (`gh stack`)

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

### Worktrees

- If this session — or an agent spawned during it — created git worktrees, tidy
  them up once the work is merged or abandoned. List them with
  `git worktree list`, then `git worktree remove <path>` for each
  session-created one, and `git worktree prune` to clear stale administrative
  entries.
- Never force-remove a worktree that has uncommitted or unpushed changes. Check
  its state first (`git -C <path> status`, `git -C <path> log --oneline @{u}..`)
  and surface anything unmerged to the user rather than discarding it.

## Memory

Projects are worked in git worktrees, and per-project memory is keyed by the
working directory — so a memory written in one worktree is invisible from every
other and dies with it. Durable guidance belongs in a CLAUDE.md, not memory;
memory is for facts that are genuinely local and perishable. Hoisting out of
memory is a move, not a copy: delete the file and its `MEMORY.md` line.

The same split governs skills and any other repo-tracked instruction file: they
state a requirement generically - the env var a CLI reads, "the operator's
record" - never how this machine meets it. Which vault or MCP, which credential
wrapper, where the operator keeps their notes: that is machine config and goes
in project memory, as it does for code comments.

The same goes for the operator's working notes themselves. A skill never cites
them - no "Round 4 Batch B6", no figures that only make sense inside a note. The
reader of the skill does not have that context. State the kind of decision and
let the register hold the ruling.

Do not edit any CLAUDE.md as a side effect of other work. If an edit seems
warranted, propose what and why first and wait for approval.

## Clients

Conventions that apply only to a particular client's repositories. Where these
conflict with the general guidance above, the client's convention wins.

### Arden

Repositories under `~/src/arden`. Bitbucket-hosted, so pull requests go through
`bkt`.

Commits follow the team's style: the ticket number at the front of the
subject, e.g. `MW-124: Add structured logging foundation`.

Pull requests:

- One pull request per ticket, targeting `develop`. Arden work is not built as
  a `gh stack`.
- The ticket number always goes at the front of the title, e.g.
  `MW-124: Add structured logging foundation`.
- Never leave the description empty. There is no required format beyond that,
  so the general pull request guidance above applies.
- Descriptions skip the context paragraph; the readers wrote the tickets. Say
  what the change does technically and, where it follows an existing package
  or pattern, only where it differs and a short why.

Keep your own Jira tickets in step with the work so the team sees progress,
without asking: assign yourself and move to Work Started when work begins,
"PR raised/updated" when the pull request is ready for review, and "Ready
for End to End testing" when it merges. Comments and field edits still need
an explicit ask. Never move a teammate's ticket.

The team is publishing further PR guides and conventions to their channels;
update this section as they land.

## Code Comments

- Code should be self-documenting. Reduce the need for comments.
- Complexity alone does not license a comment. A procedure that is hard to
  follow needs better names and smaller pieces, not narration bolted on top.
- DO NOT add function documentation (JSDoc, docstrings, etc.) UNLESS that
  convention already exists in the codebase.
- Avoid silly or unhelpful comments that restate what the code does.
- **Comment the surprise, not the code.** A comment earns its place only if,
  without it, a reader would be liable to change the code *incorrectly* — an
  external API limit, a silent failure mode, a non-obvious ordering
  requirement, a default that bites. If the comment would still read as true
  with the code deleted, it is narration; delete it. (Usage/invocation headers
  on operator-facing CLIs are also fine.)
- Do NOT restate the method name in prose above the method. A well-named method
  is the comment.
- Do NOT comment that something is temporary, tactical, a quick win, e.g. "goes
  when X does", or otherwise short-lived, unless explicitly asked to. The code
  does not change by being called temporary; the ticket and the pull request
  carry that context, and a comment saying it is noise that outlives the thing
  it describes.
- **Design rationale belongs in the commit message and the pull request**, not
  above every member. The code explains what the system does now; the history
  explains why it came to be that way. Do not editorialise in source about
  alternatives considered, what another service does differently, or why an
  approach was chosen.
- A well-named constant is self-documenting. Prefer `SQS_HARD_BATCH_LIMIT = 10`
  over a bare `10` with a comment beside it, and do NOT then comment the
  constant: a comment that restates its name is narration. Put the meaning in
  the name, not in a comment above it.
- NEVER put machine- or environment-specific config into comments (or code):
  local profile names (e.g. an AWS profile), personal file paths, per-developer
  env values. They vary by machine and mean nothing to the next reader. State
  the requirement generically ("needs AWS credentials"), not your setup.
- The same applies to repo-tracked skills and docs. A skill states the
  **requirement** - the env var it reads, "the operator's record" - never how
  one machine meets it (which vault or secret manager, which MCP, which
  wrapper, what the notes are called). How this machine meets it is machine
  setup and lives in project memory.
- **Comment density is itself a smell.** A comment above nearly every member
  means either the names are not carrying their weight or rationale is being
  narrated. Both are fixed by deleting the comments, not by improving them.
- **Describe business logic in the tests, not in implementation comments.**
  Comments in implementation are for *surprise* only, per the rule above. The
  behaviour itself — the rules, the cases, the worked examples — belongs in the
  tests that describe it, because a test is executable and cannot go stale
  silently, whereas a comment restating the same rule is a second copy of the
  spec that will drift from it unnoticed. Where a rule needs explaining,
  explain it in the test that pins it, and name the test so the rule reads from
  the runner's output. A paragraph above a function describing how the logic
  behaves is a sign the test names are not doing their job.
- **Describe what is, not the null.** When reversing one of your own earlier
  decisions in an unmerged document, write the thing as it now is. Do not
  leave "X is not a component" or "there is no X", or a rejected-alternative
  bullet for an idea only your own draft ever proposed - a reader who never
  saw the draft is being told not to think something they never thought.

## References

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
- **Local planning codes** - spec-kit task numbers (`T012`), story and
  requirement codes (`US-04`, `FR-12`), spec or plan sections (`per spec.md
  §4`) - stay in the plan. They never appear in code, comments or commits;
  the code and its history describe the behaviour on their own terms.

## Answering

Answer the question that was asked, then stop. A yes/no question gets yes or no
first. If investigating turned it up, something else worth knowing goes in a
line and waits to be asked about - it does not replace the answer.

Say how each finding was obtained when you report it: read directly, inferred
from other data, or matched by a proxy. Do not call a proxy a measurement, and
do not describe what a system did unless you read its log. Name what the
method cannot see.

When work runs through skills, say which skill and step produced each result as
you report it, and say plainly when a step was done outside any skill or a
skill step was skipped.

## Banned Phrases

Never use the following phrases in responses, code comments, commit messages, or
any other written output:

- "you're absolutely right"
- "load bearing"
- "wrinkles"
- "worth knowing" (and "two things worth knowing" etc.) - just state the thing

## TypeScript

- Do NOT use dynamic imports (`import()`) - use static imports only
- ALWAYS use braces for control structures (if, for, while, etc.) - never use shorthand syntax
  ```typescript
  // ❌ Bad
  if (condition) statement

  // ✅ Good
  if (condition) {
    statement
  }
  ```

### Type Safety

- Do NOT use `as` type assertions to cast unvalidated data (e.g. `JSON.parse(x) as Foo`). Parse and validate at runtime instead (e.g. with Zod).
- Avoid `any` — prefer `unknown` and narrow with type guards or schema validation.

### Function Signatures

- Prefer objects over positional arguments for function parameters, especially when:
  - The function takes optional parameters (avoids `undefined` in function calls)
  - The function signature is likely to change or grow in the future
- Use positional arguments only when:
  - The function is simple and unlikely to be modified
  - The function has a small, fixed number of required parameters

## Node.js Package Managers

If tools like `yarn` or `pnpm` are not available in PATH:
1. Check `package.json` for a `packageManager` field
2. If present, use `corepack enable` to activate the specified package manager
3. Then run the required package manager commands

### Monorepo Workspaces

In a monorepo, **always use the package manager's workspace flag** to run commands in the context of a specific package. Never `cd` into a package directory or hack together paths to binaries in `node_modules/.bin/`.

```bash
# npm workspaces
npm -w @scope/package-name run build
npm -w @scope/package-name exec cdk synth
npm -w @scope/package-name test

# yarn workspaces
yarn workspace @scope/package-name run build
yarn workspace @scope/package-name exec cdk synth

# pnpm workspaces
pnpm --filter @scope/package-name run build
pnpm --filter @scope/package-name exec cdk synth
```

This ensures the command runs with the correct working directory, PATH, and dependency resolution for that package.

## Shell

- When running development commands (tests, builds, linting, formatting, package managers, etc.), do NOT use `cd`. Always run commands from the repo root using relative or absolute paths.
- Only use `cd` as a last resort when a tool genuinely requires it to work from a specific directory.

## PDFs

To read, render, or extract content from PDFs, use the **poppler** CLI. It is
available on `PATH` as a containerised tool (a `docker run` wrapper) — do NOT
install poppler via Homebrew or `apt`.

- `pdftoppm` — rasterise pages to images (this is what the PDF-reading path uses)
- `pdftotext` — extract text
- `pdfinfo` — inspect metadata / page count

## AI Applications

### Testing & Evaluation

#### Single-Step Evals

Test individual LLM decisions in isolation, not full agent pipelines end-to-end. This is unit testing applied to agents.

- Isolate and test one LLM call at a time - failures point directly to the broken component
- Test properties, not exact values - LLM outputs are non-deterministic
  ```python
  # Bad: brittle, will break across runs
  assert result["tech_stack"] == ["Python", "Django", "PostgreSQL"]

  # Good: tests the properties that matter
  assert "Python" in result["tech_stack"]
  assert len(result["tech_stack"]) >= 2
  ```
- Fast and cheap - 1 LLM call per test vs 10+ for end-to-end

## Diagrams

Draw diagrams in Mermaid rather than ASCII or prose. It renders natively in
GitHub, so a diagram stays readable in the file where it lives.

When a change moves, removes or re-parents parts of a tree - components,
modules, services - show that tree before and after rather than describing it.
The trigger is the shape changing, not a node's contents. It goes in the plan
where there is one, and in the pull request description otherwise. This is the
shape the diff cannot show, so it is not the file summary reviewers are told to
read for themselves.

## Documentation Lookup

When working with frameworks or libraries and needing to look up documentation
(APIs, usage patterns, how-to guides), prefer using the Context7 MCP tool if it
is available. This provides up-to-date, version-specific documentation
directly.

## Revision and Studying

### Mochi Cards

When creating Mochi cards:
- DO NOT add tags unless explicitly asked to
- Focus on the content of the card rather than categorization

@RTK.md
