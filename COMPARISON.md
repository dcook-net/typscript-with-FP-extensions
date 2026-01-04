# FP pricing samples: code size comparison

This document compares the **amount of code to maintain** across the four FP pricing samples.

The intent is not to crown a “winner” based on lines of code alone, but to have a concrete metric to sit alongside ergonomics, readability, and DX.

## Benefits over plain TypeScript (common to all four)

Before comparing the FP implementations to each other, it is useful to call out what they all aim to provide over a well‑structured TS/Node service:

- **Immutability and explicit effects**  
  All four encourage immutable data and make side effects explicit (through `Effect`/`Aff`, `Result`, or similar), which makes behaviour easier to reason about than in typical mutable TS code.

- **Null‑safety and explicit absence/errors**  
  Absence and failure are modelled with `Option`/`Maybe`/`Result` or variants instead of ambient `null`/`undefined`, so “might be missing” and “might fail” are visible in the types and in pattern matches.

- **Nominal domain modelling**  
  Discriminated unions, variants, records, and newtypes let you introduce distinct types for things like `CustomerId`, `ProductCode`, and validation codes. This makes many illegal mixes of values unrepresentable, whereas TS needs branded types and discipline to get a similar effect.

- **Leaning on the compiler**  
  Strong static types, Hindley–Milner‑style inference, and exhaustive pattern matching mean refactors tend to surface as compile‑time errors in the right places, rather than as subtle runtime bugs.

- **Functional core, imperative shell**  
  Each sample pushes the business rules into a pure, expression‑oriented core with a thin HTTP/Node shell around it. That separation of concerns is possible in TS, but much easier to enforce in these FP languages.

These benefits come with their own trade‑offs (extra toolchains, smaller communities, and more opinionated syntax), which are captured in the per‑language `ProsAndCons.md` files.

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

---

# FP pricing samples: qualitative comparison

This section gives a qualitative reading of the numbers above, to feed into your "Likes" and "Dislikes" notes per language.

## 1. Core domain vs whole implementation LOC

Two main views:

- **Core + adapter (hand-written only)**
  - F#/Fable: 451
  - PureScript: 613
  - ReScript: 623
  - Gleam: 776
- **All hand-written code under `src/`**
  - F#/Fable: 698
  - PureScript: 951
  - ReScript: 1,094
  - Gleam: 1,083

Interpretation:

- F#/Fable is clearly the leanest in both the core and full `src` views.
- PureScript, ReScript, and Gleam are in a similar range overall; Gleam has the heaviest core, but once tests and server wiring are included, Gleam and ReScript are almost the same size.
- For questions like *"how much code do I need to touch to change a business rule?"* these numbers suggest that F#/Fable usually involves fewer lines, but the other three are not orders of magnitude larger.

## 2. Generated output size

Generated artefacts (from the previous section):

- F#/Fable JS (`fable/build/**/*.js`): 18,365 LOC
- PureScript JS (`purescript/output/**/*.js`): 49,771 LOC
- ReScript generated JS (`rescript/src/core/**/*.bs.js`): 1,214 LOC
- Gleam output (`gleam/build/**/*.{erl,js}`): 35,997 LOC

Interpretation:

- PureScript and Gleam produce a large volume of generated code relative to their hand-written cores.
- F#/Fable's generated JS footprint is smaller than PureScript's and Gleam's, but still substantial.
- In this repo ReScript has a very small generated JS footprint; most of the complexity lives in non-JS artefacts rather than large JS bundles.

These points matter when you care about bundle size, cold-start behaviour, or how "opaque" the generated layer feels when debugging.

## 3. Using LOC together with Likes / Dislikes

The LOC numbers are most useful as supporting evidence for your qualitative impressions rather than as a decision rule on their own. For example:

- **F#/Fable**
  - *Likes could include*: compact core and total code surface; rich types and expressive syntax that still stay relatively concise.
  - *Dislikes could include*: generated JS that you rarely want to read, and the need for the .NET toolchain.
- **PureScript**
  - *Likes could include*: very explicit, strongly typed validation; code that closely mirrors the conceptual workflow, even if it costs more lines.
  - *Dislikes could include*: the largest compiled JS output, and a relatively high LOC count compared to F#/Fable.
- **ReScript**
  - *Likes could include*: hand-written src LOC similar to Gleam, with a very small generated JS footprint; good interop with the JS ecosystem.
  - *Dislikes could include*: extra modules (interop, workflow types) adding to perceived surface area and some ceremony around modules.
- **Gleam**
  - *Likes could include*: very explicit, readable workflow code; validation that reads almost like prose.
  - *Dislikes could include*: the largest core LOC and sizeable generated output, i.e. you write and compile more code for similar behaviour.

You can use these bullets as a scaffold when filling in the language-specific Pros/Cons files and the `TODO.txt` comparison sections.
