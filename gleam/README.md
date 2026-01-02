# Gleam Sample: Quote Service

This sample implements the same quote workflow as the ReScript and PureScript samples, but using **Gleam** as the functional core and **Node/Express** as the HTTP edge.

The goal is to demonstrate:

- A pure Gleam domain model and workflow compiled to JavaScript.
- Applicative validation accumulating all errors.
- An impure environment record injected into pure logic.
- Integration with a Node/Express adapter and a mocked downstream pricing service.
- HTTP-level tests using Jest and supertest.

## Project layout

```text
gleam/
  gleam.toml                 # Gleam package definition (target = "javascript")
  package.json               # Node/Jest scripts for this sample
  jest.config.cjs            # Jest config for Node tests
  tsconfig.jest.json         # TS config for tests
  src/
    gleam_sample/
      quote_types.gleam      # Domain types (request, response, errors, outcomes)
      validation.gleam       # Applicative Validation type and helpers
      quote_workflow.gleam   # Core business logic (Env + handle)
      quote_http_adapter.gleam # DomainResult -> HTTP result mapping
      quote_interop.gleam    # Helpers for downstream outcomes (Node FFI)
    node/
      contracts/QuoteRequestDto.ts     # HTTP DTO shape
      server.ts                        # Express app wiring Gleam core to HTTP
      quotes.gleam.test.ts             # Jest/supertest tests for /quotes
```

The compiled Gleam JavaScript lives under:

```text
gleam/build/dev/javascript/gleam_sample/gleam_sample/
```

and is imported from the Node adapter.

## Commands

From the **repo root**:

```sh
# Run only the Gleam sample tests
npm --prefix gleam run test:node
```

From inside `gleam/`:

```sh
# Compile Gleam to JavaScript
gleam build

# Run Jest tests for the Node adapter
NODE_OPTIONS=--experimental-vm-modules \
TZ=UTC \
jest --config jest.config.cjs --runTestsByPath src/node/quotes.gleam.test.ts
```

## Running the HTTP server

To start the sample HTTP server and exercise it via Postman or a browser:

```sh
cd gleam

# 1. Compile the Gleam code to JavaScript
gleam build

# 2. Start the Express server using ts-node
NODE_OPTIONS=--loader ts-node/esm node src/node/server.ts
```

By default the server listens on port `3001` (or `process.env.PORT` if set). You can then call:

- `GET http://localhost:3001/health`
- `POST http://localhost:3001/quotes` with a JSON body matching `QuoteRequestDto` in `src/node/contracts/QuoteRequestDto.ts`.

## HTTP behaviour

The `/quotes` endpoint in this sample matches the behaviour of the ReScript and PureScript examples:

- **200 OK** with a quote body for a valid request.
- **400 Bad Request** with `errorCode = "VALIDATION_FAILED"` and an `errors` array for validation failures.
- **404 Not Found** with `errorCode = "NOT_FOUND"` when the pricing service returns `NOT_FOUND`.
- **409 Conflict** with `errorCode = "INVALID_STATE"` for invalid downstream state.
- **503 Service Unavailable** with `errorCode = "UPSTREAM_UNAVAILABLE"` for simulated timeouts.

The Jest tests in `src/node/quotes.gleam.test.ts` assert this contract end to end.

## Design notes

A few aspects that are useful for comparing Gleam to the other implementations:

- **Strongly-typed boundary**: `quote_types.gleam` defines request, response, downstream outcome, and domain result types so every step of the workflow is explicit.
- **Applicative validation**: `validation.gleam` models validation as a data type and accumulates field errors rather than failing fast.
- **Functional core, imperative shell**: `quote_workflow.gleam` and `quote_http_adapter.gleam` form the pure core, while the TypeScript `infrastructure/pricingService.ts` and `server.ts` files provide the impure infrastructure and HTTP shell.
- **Interop story**: Gleam compiles to straightforward JavaScript modules that the TypeScript edge can import, keeping the core logic in Gleam while the Node/Express integration stays in TypeScript.
