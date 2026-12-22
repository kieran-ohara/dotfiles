---
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript

- Use static imports only, not dynamic imports (`import()`)
- Use braces for every control structure (`if`, `for`, `while`), never the
  single-statement form.

## Type Safety

- Do not use `as` type assertions to cast unvalidated data (e.g. `JSON.parse(x) as Foo`). Parse and validate at runtime instead (e.g. with Zod).
- Avoid `any` — prefer `unknown` and narrow with type guards or schema validation.
- Avoid `as const`. Where a literal type is needed, annotate with the named type (`const sorts: LeadSort[] = [...]`).

## Function Signatures

- Prefer an object over positional arguments for function parameters, above
  all where a parameter is optional (avoids `undefined` in calls) or the
  signature is likely to grow. Positional arguments suit only a simple
  function with a small, fixed number of required parameters.

## Lambda Powertools

Use AWS Lambda Powertools for TypeScript (`@aws-lambda-powertools/*`) as the standard toolkit for all Lambda handlers:

- **Logger** (`@aws-lambda-powertools/logger`) — structured JSON logging. Set `serviceName` per handler.
- **Parameters** (`@aws-lambda-powertools/parameters`) — retrieve secrets and config from Secrets Manager, SSM, etc. Use `getSecret()` for API keys rather than passing them as plaintext environment variables.
- **Batch** (`@aws-lambda-powertools/batch`) — use `BatchProcessor` with `processPartialResponse` for any Lambda triggered by SQS or DynamoDB Streams. This handles partial batch failures correctly (reports `batchItemFailures`).
- **Idempotency** (`@aws-lambda-powertools/idempotency`) — use for handlers where at-least-once delivery requires deduplication.
