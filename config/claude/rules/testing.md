---
paths:
  - "**/*.test.*"
  - "**/*.spec.*"
  - "**/*.stories.*"
  - "**/test/**"
  - "**/tests/**"
  - "**/__tests__/**"
---

# Testing

### Test the code we wrote

A test must exercise code we wrote. A test whose assertion would still pass
against an empty project — because the behaviour under test belongs to the
library, not to us — verifies the library's own test suite and costs a reviewer
time to read. Delete it rather than write it.

Zod schemas are the most common offender, because a schema is a declaration
with no logic in it: there is no branch to cover and no function to call. Asking
"does `z.string()` reject a number?" is asking whether Zod works.

```typescript
// ❌ Worthless — asserts Zod's own semantics, as would a test of nullable,
// required or array behaviour
it("accepts a number for low", () => {
  expect(Schema.safeParse([{ low: 400, high: 450 }]).success).toBe(true);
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

- What the model produces against it — a live extraction test asserting the
  shape that came back.
- What the projection or consumer does with it — assert the output of the
  code that reads the parsed value.

The same rule covers every dependency, not just Zod: do not test that the AWS
SDK marshals a request, that the framework routes a path, that the date library
adds a day, or that the ORM builds valid SQL for a query with no logic of ours
in it.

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

### Write the expected value out

Write a test's expected value literally - the URL, the string, the number -
rather than building it with the helper the code under test uses. A test that
calls `leadAddress(...)` for its expectation agrees with the code by
construction, and the reader has to run the helper in their head to know what
is asserted.

### Prove a new test can fail

A new test has to be seen going red. After writing one, delete the clause it
covers — the `.max()`, the refine, the prop, the guard — run it, and expect
red. If it still passes, it is asserting a library's behaviour or the input
never reaches the code under test. Do this before claiming a red/green cycle
happened. Where a test counts calls, settle the work before asserting rather
than putting `waitFor` on the count, which passes the moment the count is
right and never sees it go wrong.

### Set a test up where it can be read

A test reads top to bottom: what it starts from, what happens, what it
expects. Write the setup out in the test - the actions dispatched, the
leads served, the props passed - rather than folding it into helpers
defined elsewhere in the file, so a reader understands the test without
looking anything up.

A helper earns its place only by hiding noise no test is about: the
providers a component renders in, an `act()` wrapper, a fixture's
irrelevant fields. One named after what it builds (`after`, `shown`,
`restartedIn`) is setup moved out of sight, and goes back in the test.

### Test each behaviour once, where it is decided

A behaviour is tested by the unit that decides it: a reducer's or selector's
rule in its own tests, a component's rendering in its own. Before adding a
test, find that unit and check whether its own test already covers it. A
parent asserts the wiring between its children, not their behaviour again; a
pass-through gets one assertion in the test that already covers its
neighbours, not a test of its own; a value-agnostic handler is not
parameterised over values it never branches on.

A higher-level test that fails only when a lower-level one does is
duplication; delete it. Check by breaking each rule in turn and recording
which tests go red: a test that never goes red alone fails the bar and goes,
and a wire no test catches gets one.

A further assertion about a flow an existing test already drives goes into
that test, not into a sibling with the same setup. A variation earns its own
test only where its setup differs. Tests whose setup and assertions differ only
by a value fold into one `it.each` over that value.

When code moves to another unit, its tests move with it in the same change,
into that unit's test file. Once it has moved, drop any assertion about
behaviour a dependency now owns (a toast timing out, a dismiss control) in
favour of that dependency's own tests.

### Tests must stand alone

Each test sets up everything it asserts on and shares no mutable state with any
other test. No test may rely on a previous test having written a row, seeded a
fixture, or left a client in a particular state.

The check that catches this: run the test on its own (e.g. `jest -t '<name>'`).
If it passes in the suite but fails alone, it is asserting another test's side
effects. Where tests share a container or database, give each one its own key,
row, or namespace rather than reusing an identifier.

### Change only the tests the work breaks

Change a test only when the work you were asked to do requires it: the behaviour
it covers has changed, or your change breaks it.

Confirm it broke rather than assuming: restore the pre-change file and run it
against the new code. A test that still passes is not yours to touch, however
badly it reads - and a task list saying to update it, including one you wrote
yourself in a spec, is not a licence.

That covers renaming a test, deleting one, retitling a `describe` block and
tidying assertions that are not in your way. A name that no longer matches
what the test asserts is worth raising, not silently fixing: say which tests
and why, and let the call be made. Unrequested renames pad a diff the reviewer
needs kept small, and they change the shared vocabulary of the suite without
anyone having agreed to it. Flag freely; edit narrowly.

### Loading skeletons get no tests and no stories

A skeleton is a static placeholder with no behaviour of its own. Do not write a
test for it or a Storybook story of it. Where its fit matters (e.g. it reserves
room for a heading), check that by looking at the page it stands in for.

### Find elements by test id or role

In UI tests, locate elements with `data-testid` (`getByTestId`,
`queryByTestId`, `within(scope).getByTestId(...)`). Do not find them by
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
