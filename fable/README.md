# Fable Sample: Quote Service

This sample implements the same quote workflow as the ReScript, PureScript, and Gleam samples, but using **F#** compiled to JavaScript via **Fable** as the functional core, and **Node/Express** as the HTTP edge.

The goal is to demonstrate:

- A pure F# domain model and workflow compiled to JavaScript with Fable.
- Applicative validation that accumulates all field errors.
- An explicit split between a pure core workflow and impure infrastructure code.
- Integration with a Node/Express adapter and a mocked downstream pricing service implemented in F#.
- HTTP-level tests using Jest and supertest.

## Project layout

```text
fable/
  FableSample.fsproj          # F# project (Fable-compatible, source for JS build)
  package.json                # Node/Jest scripts for this sample
  jest.config.cjs             # Jest config for Node tests
  tsconfig.jest.json          # TS config for tests
  src/
    Domain/
      QuoteTypes.fs          # Domain types (request, response, errors, outcomes, Env)
      QuoteWorkflow.fs       # Core business logic and validation using FsToolkit.ErrorHandling
    Infrastructure/
      PricingService.fs      # F# async pricing service (impure infrastructure)
      HttpWorkflow.fs        # F# HTTP orchestration and mapping to HttpResult
    node/
      contracts/QuoteRequestDto.ts     # HTTP DTO shape
      server.ts                        # Thin Express shell calling F# HttpWorkflow
      quotes.fable.test.ts             # Jest/supertest tests for /quotes
```

The compiled Fable JavaScript lives under:

```text
fable/build/js/
  fable_modules/fable-library-js.4.28.0/   # Fable runtime + Decimal
  src/Domain/QuoteTypes.js                 # Compiled domain types
  src/Domain/QuoteWorkflow.js              # Compiled quote workflow and validation
  src/Infrastructure/PricingService.js     # Compiled F# async pricing service
  src/Infrastructure/HttpWorkflow.js       # Compiled F# HTTP orchestration
```

and is imported from the Node adapter.

## Commands

From the **repo root**:

```sh
# Run only the Fable sample HTTP tests (builds first)
npm --prefix fable run test:node
```

From inside `fable/`:

```sh
# Compile F# to JavaScript via Fable
npm run build

# Or run Jest tests for the Node adapter (builds first)
npm run test:node

# Run Jest tests using the precompiled JS already in build/js
npm run test:node:prebuilt
```

The `test:node` script will:

1. Compile the F# sources to JavaScript using Fable into `build/js`.
2. Run Jest with `jest.config.cjs`, executing `src/node/quotes.fable.test.ts`.

The `test:node:prebuilt` script assumes `build/js` already exists (for example, when run via the repo‑root `run-all.sh` script).

## Running the HTTP server locally

To exercise the Fable sample via Postman or a browser:

```sh
cd fable

# 1. Ensure the F# code has been compiled to JS
npm run build

# 2. Start the Node/Express server
npm start
```

This will start the server on port `3001` by default. You can then send `POST /quotes` requests to `http://localhost:3001/quotes` using the same request bodies as in the Jest tests.

## HTTP behaviour

The `/quotes` endpoint in this sample matches the behaviour of the other language examples:

- **200 OK** with a quote body for a valid request.
- **400 Bad Request** with `errorCode = "VALIDATION_FAILED"` and an `errors` array for validation failures.
- **404 Not Found** with `errorCode = "NOT_FOUND"` when the pricing service returns a not-found outcome.
- **409 Conflict** with `errorCode = "INVALID_STATE"` for invalid downstream state.
- **503 Service Unavailable** with `errorCode = "UPSTREAM_UNAVAILABLE"` for simulated timeouts.

The Jest tests in `src/node/quotes.fable.test.ts` assert this contract end to end by calling the Express app directly with supertest.

## Design notes

A few aspects that are useful for comparing F# + Fable to the other implementations:

- **Strongly-typed boundary**: `QuoteTypes.fs` defines `RequestDto`, `QuoteResponse`, `DownstreamOutcome`, `DomainError`, and `DomainResult` so every step of the workflow is explicit.
- **Applicative validation**: validation is implemented using `FsToolkit.ErrorHandling` and its `validation { ... }` computation expression, allowing all fields to be validated at once while accumulating errors.
- **Pure core, impure infrastructure and shell**: the `QuoteWorkflow` module remains pure (returning `WorkflowStep` and `DomainResult`), the `PricingService` module performs async work using F# `Async`, and `server.ts` is the Node/Express shell that orchestrates everything.
- **Interop story**: Fable compiles to straightforward ES modules that the TypeScript `server.ts` can import directly, including F# records, discriminated unions, `decimal` values via the Fable `Decimal` type, and F# `Async` workflows via `startAsPromise`.
 - **TypeScript contracts at the edge**: the `src/node/contracts/HttpWorkflowInput.ts` and `HttpWorkflowOutput.ts` files are hand-written TypeScript views of the `HttpWorkflow` boundary. Fable emits JavaScript (and typings for its own runtime), but it does not generate these contracts for the application code in this sample. They are kept small and explicit so they can be maintained by hand, though in a larger system you could generate them from the F# types or from a shared schema.
