# Fable / F# – Pros and Cons

## Pros (vs plain TypeScript)

- **Richer domain modelling**  
  Discriminated unions, records, and single‑case DUs make it easy to encode domain concepts like `CustomerId`, `ProductCode`, `QuoteReference`, and validation codes without relying on "just strings".

- **Powerful, expressive type system**  
  Pattern matching, type inference, and algebraic data types give better exhaustiveness and refactor safety than TS unions in practice.

- **First‑class validation and error handling**  
  FsToolkit.ErrorHandling plus F# computation expressions make it natural to express railway‑oriented workflows and accumulated validation without ad‑hoc helpers.

- **Functional core, imperative shell**  
  The F# code encourages a clear separation between pure workflow logic and the impure Node/HTTP edge, which is harder to enforce in idiomatic TS.

- **Ecosystem and tooling**  
  Mature .NET tooling (IDE support, analyzers, refactorings) and a large library ecosystem, combined with Fable to target JS, give a robust foundation for larger systems.

## Cons / Trade‑offs

- **Extra toolchain complexity**  
  Requires the .NET SDK, Fable, and a slightly more involved build pipeline compared with a pure TS project.

- **Learning curve for F# and FsToolkit**  
  Developers used only to OO/TS need to learn F# syntax, expression‑oriented programming, and FsToolkit patterns.

- **Two ecosystems to understand**  
  When targeting JS you need to be aware of both .NET/F# and Node/JS tooling, which can add mental overhead for small teams.

- **Runtime interop seams**  
  Although interop is good, there are still boundaries (e.g. JSON, JS callbacks) where data must be marshalled between F# and JS, which would not exist in a pure TS stack.
