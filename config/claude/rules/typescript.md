---
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript

- Use static imports only, not dynamic imports (`import()`)

## Type Safety

- Do not use `as` type assertions to cast unvalidated data (e.g. `JSON.parse(x) as Foo`). Parse and validate at runtime instead (e.g. with Zod).
- Avoid `any` — prefer `unknown` and narrow with type guards or schema validation.

## Function Signatures

- Prefer an object over positional arguments for function parameters, above
  all where a parameter is optional (avoids `undefined` in calls) or the
  signature is likely to grow. Positional arguments suit only a simple
  function with a small, fixed number of required parameters.
