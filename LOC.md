# FP pricing samples: code size comparison

This document compares the **amount of code to maintain** across the four FP pricing samples.

The intent is not to crown a “winner” based on lines of code alone, but to have a concrete metric to sit alongside ergonomics, readability, and DX.

## Scope

Included for each implementation:

- **Domain types** (IDs, dates, promo codes, risk, errors, etc.)
- **Validation and workflow** (core quote workflow logic)
- **Pricing integration** (in-process pricing service abstraction)
- **HTTP adapter** from domain results to HTTP responses
- **Interop glue** modules where present (e.g. ReScript/Gleam interop modules)

Excluded:

- Tests (unit or HTTP)
- Node/Express shell code and server wiring
- Generated artefacts / build outputs

Line counts were taken with `wc -l`, so they include comments and blank lines.

## Summary

| Implementation | Files in scope (core + pricing + HTTP adapter)                           | LOC |
|----------------|---------------------------------------------------------------------------|-----|
| F#/Fable       | Domain + workflow + pricing + HttpWorkflow                               | 451 |
| PureScript     | Domain + validation + workflow + pricing + QuoteHttpAdapter              | 613 |
| ReScript       | Domain + validation + workflow(+types) + pricing + HttpAdapter + interop | 623 |
| Gleam          | Domain + validation + workflow + pricing + HttpAdapter + interop         | 776 |

These totals give a rough indication of how much code needs to be kept in sync when behaviour changes.

---

## F#/Fable

Files counted:

- `fable/src/Domain/QuoteTypes.fs` — **75** lines
  - Core domain types: IDs, dates, DTOs, validation error types, quote response.
- `fable/src/Domain/QuoteWorkflow.fs` — **213** lines
  - Validation and workflow logic, including ISO date checks, promo handling, and decision aggregation.
- `fable/src/Infrastructure/PricingService.fs` — **31** lines
  - Pricing service abstraction and simple in-process implementation.
- `fable/src/Infrastructure/HttpWorkflow.fs` — **132** lines
  - HTTP adapter from domain result to HTTP result shape.

**Total F#/Fable LOC:** `75 + 213 + 31 + 132 = 451`.

---

## PureScript

Files counted:

- `purescript/src/Domain/QuoteTypes.purs` — **133** lines
  - Domain types, including `ValidationCode` and `ValidationError`.
- `purescript/src/Domain/Validation.purs` — **44** lines
  - Validation combinators built on `purescript-validation`.
- `purescript/src/Domain/QuoteWorkflow.purs` — **264** lines
  - Request parsing, validation (including ISO date checks), and workflow logic.
- `purescript/src/Infrastructure/PricingService.purs` — **47** lines
  - Pricing service abstraction and in-process implementation.
- `purescript/src/Adapters/Node/QuoteHttpAdapter.purs` — **125** lines
  - Mapping from domain results to HTTP status codes and bodies.

**Total PureScript LOC:** `133 + 44 + 264 + 47 + 125 = 613`.

---

## ReScript

Files counted:

- `rescript/src/core/QuoteTypes.res` — **93** lines
  - Domain types, validation codes, and error structure.
- `rescript/src/core/Validation.res` — **47** lines
  - Validation helpers and applicative-style combinators.
- `rescript/src/core/QuoteWorkflowTypes.res` — **10** lines
  - Additional workflow-specific type definitions.
- `rescript/src/core/QuoteWorkflow.res` — **242** lines
  - Core workflow and validation logic, including ISO date checks.
- `rescript/src/core/QuotePricing.res` — **35** lines
  - Pricing service abstraction and simple implementation.
- `rescript/src/core/QuoteHttpAdapter.res` — **132** lines
  - HTTP adapter: mapping domain results to HTTP status and body.
- `rescript/src/core/QuoteInterop.res` — **64** lines
  - Interop helpers for bridging ReScript with the Node environment.

**Total ReScript LOC:** `93 + 47 + 10 + 242 + 35 + 132 + 64 = 623`.

---

## Gleam

Files counted:

- `gleam/src/gleam_sample/quote_types.gleam` — **133** lines
  - Domain types and error structure.
- `gleam/src/gleam_sample/validation.gleam` — **64** lines
  - Validation type and combinators.
- `gleam/src/gleam_sample/quote_workflow.gleam` — **336** lines
  - Core workflow and validation logic, including ISO date checks.
- `gleam/src/gleam_sample/quote_pricing.gleam` — **40** lines
  - Pricing service abstraction and implementation.
- `gleam/src/gleam_sample/quote_http_adapter.gleam` — **184** lines
  - HTTP adapter from domain result to HTTP body and status.
- `gleam/src/gleam_sample/quote_interop.gleam` — **19** lines
  - Interop glue for Node/JavaScript.

**Total Gleam LOC:** `133 + 64 + 336 + 40 + 184 + 19 = 776`.

---

## Whole implementation LOC (all source under `src/`)

The earlier sections focus on the **core domain + validation + workflow + pricing + HTTP adapter** only.

For a broader view of how much code lives in each sample, this section looks at **all files under each sample's `src/` folder**:

- Includes: domain, validation, workflow, pricing, HTTP adapters, interop, tests, and server wiring.
- Excludes: project files, READMEs, build artefacts, dependency caches.

Where a language emits generated code into `src` (ReScript's `*.bs.js` files), that generated LOC is called out separately.

| Implementation | Scope (all files under `src/`) | Total LOC in `src` | Estimated generated LOC | Estimated hand-written LOC |
|----------------|---------------------------------|--------------------|-------------------------|----------------------------|
| F#/Fable       | `fable/src/**`                 | 698                | 0                       | 698                        |
| PureScript     | `purescript/src/**`            | 951                | 0                       | 951                        |
| ReScript       | `rescript/src/**`              | 2308               | 1214 (`*.bs.js`)        | 1094                       |
| Gleam          | `gleam/src/**`                 | 1083               | 0                       | 1083                       |

Only the ReScript sample writes compiled artefacts into its `src` tree (`*.bs.js` files under `rescript/src/core`), which is why there is a non-zero generated LOC entry there.

---

## Generated output LOC (compiled artefacts)

In addition to the source we maintain, each implementation produces compiled output. The counts below reflect the size of those generated artefacts, not code we edit by hand.

Currently measured:

| Implementation | Output scope (compiled artefacts)    | Generated LOC |
|----------------|--------------------------------------|--------------:|
| F#/Fable       | `fable/build/**/*.js`                |        18,365 |
| PureScript     | `purescript/output/**/*.js`          |        49,771 |
| ReScript       | `rescript/src/core/**/*.bs.js`       |         1,214 |
| Gleam          | `gleam/build/**/*.{erl,js}`          |        35,997 |

These numbers are useful for understanding how much code ends up in the compiled artefacts, independently of how much source we maintain.

---

## Notes and caveats

- LOC is a **crude metric**:
  - Different languages encourage different levels of boilerplate.
  - Module granularity varies (e.g. ReScript and Gleam split more small modules).
- These counts are most useful as a **relative signal** when combined with:
  - How easy it is to read and reason about each implementation.
  - How easy it is to change validation rules or add new features.
  - Tooling, compile times, and runtime ergonomics.

Future enhancements could add other quantitative metrics (e.g. number of domain types, number of validation rules) alongside this LOC comparison.
