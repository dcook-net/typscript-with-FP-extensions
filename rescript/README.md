# ReScript Sample: Quote Service

This folder contains a self-contained ReScript sample that implements a small quote service for your language evaluation.

The goal is to explore what strongly-typed, functional core logic looks like in ReScript, and how it integrates with a Node/Express edge.

## Overview

The sample exposes two HTTP endpoints via a Node/Express server (written in TypeScript) that delegates to ReScript core logic:

- `GET /health` – simple healthcheck.
- `POST /quotes` – accepts a JSON payload representing a quote request, validates it applicatively, calls a mocked downstream pricing service, and returns a JSON response.

All of the domain modelling, validation, and workflow is implemented in ReScript. The TypeScript layer is deliberately thin glue around the compiled ReScript output.

## Tech stack

- **Language**: ReScript v11 (configured via `rescript.json`).
- **Runtime**: Node.js.
- **HTTP**: Express (TypeScript) in `src/node/server.ts`.
- **Tests**:
  - ReScript core tests in `src/core/QuoteWorkflowTest.res`.
  - HTTP-level Jest + supertest tests in `src/node/quotes.spec.ts` (run from the parent server Jest config).

## Project structure

Within `server/rescript-sample`:

- `rescript.json` – ReScript compiler configuration (sources under `src/core`, CommonJS output with `.bs.js` suffix, in-source).  
- `package.json` – npm scripts for building and running the sample.

Core ReScript modules (pure domain logic):

- `src/core/QuoteTypes.res`
  - All domain types for the quote flow:
    - `requestDto` – shape of the incoming HTTP payload (strings, optionals, etc.).
    - `validRequest` – validated input used internally by the workflow.
    - `validationError` – field-level validation errors with `field`, `code`, `message`.
    - `downstreamOutcome` – result from the mocked pricing service.
    - `domainError` – domain-level errors.
    - `domainResult` – overall outcome of the quote request (quoted or domain-level error).

- `src/core/Validation.res`
  - A small applicative validation module with type `t<'a> = Valid('a) | Invalid(list<validationError>)`.
  - Provides `valid`, `invalid`, `map`, `apply`, `andThen`, etc.  
  - Designed to accumulate *all* field errors instead of failing fast.

- `src/core/QuoteWorkflow.res`
  - Core workflow for handling a quote request.
  - Defines an `env` record containing:
    - `today`, `todayYear`, `maxStartDate` – dates injected from the edge so the core logic has no direct time dependency.
    - `callPricingService` – function dependency used to call the downstream pricing service.
  - Provides field-level validators (non-empty, date of birth, start date, risk, promo code, correlation ID).
  - Uses the `Validation` module applicatively to validate all fields into a `validRequest` in one go, collecting every error.
  - Exposes:
    - `parseRequest : env => requestDto => Validation.t<validRequest>`.
    - `mapDownstreamOutcome : downstreamOutcome => domainResult`.
    - `handle : env => requestDto => Js.Promise.t<domainResult>` that performs validation, calls the downstream via `env.callPricingService`, and maps the `downstreamOutcome` into a `domainResult`.

- `src/core/QuoteWorkflowTypes.res`
  - Small module that defines workflow orchestration types:
    - `pricingCommand` – the minimal input required by the pricing layer (`customerId`, `productCode`).
    - `workflowStep` – either `Completed(domainResult)` or `NeedsPricing(pricingCommand)`.

- `src/core/QuoteWorkflowCore.res`
  - Functional core that orchestrates validation and downstream pricing as a two-step workflow.
  - Exposes:
    - `handleStep : env => requestDto => workflowStep` – validates the request and either:
      - returns `Completed(Error(ValidationFailed _))` for invalid input, or
      - returns `NeedsPricing(pricingCommand)` for valid input.
    - `completeWithDownstream : downstreamOutcome => domainResult` – maps raw downstream outcomes into domain results.

- `src/core/QuotePricing.res`
  - Mock pricing implementation living in the ReScript world.
  - Exposes `createCallPricingService : pricingEnv * pricingCommand => Js.Promise.t<downstreamOutcome>` which:
    - Produces a base quoted price for most `productCode`s.
    - Simulates `NOT_FOUND`, `INVALID_STATE`, and `TIMEOUT` error modes.

- `src/core/QuoteHttpAdapter.res`
  - HTTP-focused adapter that turns `domainResult` values into HTTP status codes and JSON bodies.
  - Exposes `execute : env * requestDto => Js.Promise.t<httpResult>` which:
    - Calls `QuoteWorkflowCore.handleStep`.
    - Invokes `QuotePricing.createCallPricingService` when pricing is needed.
    - Uses `QuoteWorkflowCore.completeWithDownstream` and local JSON helpers to build the HTTP response.

- `src/core/QuoteWorkflowTest.res`
  - Minimal ReScript test module that exercises the core workflow directly:
    - Valid request happy path.
    - Underage customers.
    - Start date in the past / too far in the future.
    - Multiple field errors collected applicatively.
    - Mapping of downstream outcomes to domain results.
  - Runs as a simple Node script against the compiled `.bs.js` output via `npm test`.

Node/TypeScript integration:

- `src/node/server.ts`
  - Express app that wires:
    - `GET /health`.
    - `POST /quotes` → parses JSON, constructs an `env`, calls into the compiled ReScript HTTP adapter, and converts the resulting `httpResult` into an HTTP response.
  - Uses `dayjs` from the parent project to compute `today` and `maxStartDate`.

- `src/node/quotes.spec.ts`
  - Jest + supertest tests that hit `/quotes` over HTTP and assert on status codes and response bodies.
  - Uses the exported Express `app` from `server.ts`.

## Installation

From the repository root (where the main `package.json` lives):

```bash
cd server/rescript-sample
npm install
```

> Note: This sample relies on dev dependencies from the parent project (e.g. Jest, ts-node, Express). Those are managed at the top level and are not duplicated here.

## Build

Compile the ReScript core:

```bash
cd server/rescript-sample
npm run rescript:build
```

Or use the top-level `build` alias:

```bash
npm run build
```

This compiles the `.res` files in `src/core` to CommonJS `.bs.js` files in-place.

## Tests

### Core ReScript workflow tests

Run the ReScript core tests only:

```bash
cd server/rescript-sample
npm test
```

This will:

1. Build the ReScript sources.
2. Execute the compiled `QuoteWorkflowTest.bs.js` directly with Node.

### HTTP-level tests

From the repository root, use the existing Jest setup:

```bash
npm test -- server
```

The `server` Jest project picks up `src/node/quotes.spec.ts`, which:

- Boots the Express app from `src/node/server.ts`.
- Exercises `POST /quotes` end-to-end.
- Asserts on both success and various error scenarios (validation failures, upstream failures, etc.).

## Running the server

To start the sample HTTP server:

```bash
cd server/rescript-sample
npm start
```

This will:

1. Run `npm run build` (ReScript compilation).
2. Start the Express server using `ts-node` and the root `tsconfig.json`.

By default the server listens on port `3001` (or `process.env.PORT` if set). You can then call:

- `GET http://localhost:3001/health`
- `POST http://localhost:3001/quotes` with a JSON body matching `QuoteTypes.requestDto`.

## Design notes

A few aspects that are useful for comparing ReScript to other languages in your evaluation:

- **Strongly-typed boundary**: `requestDto`, `command`, `downstreamOutcome`, and `domainResult` provide explicit types for every step of the workflow.
- **Applicative validation**: the custom `Validation` module keeps the API small but expressive, and demonstrates accumulating all field errors instead of failing on the first one.
- **Pure core, impure edge**: `env` carries time and I/O dependencies so that the core workflow remains pure and easy to test, while `workflowStep` and `pricingCommand` separate validation from pricing.
- **Interop story**: the ReScript `QuoteHttpAdapter` and the TypeScript `server.ts` show how ReScript compiles to straightforward CommonJS modules that you can wire into an existing Node/TypeScript stack.

This README is intentionally scoped to the ReScript sample so it can be compared directly against equivalent implementations in other languages (e.g. Gleam, PureScript, F# with Fable) using the same problem and HTTP contract.
