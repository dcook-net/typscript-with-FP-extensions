# PureScript – Pros and Cons

## Pros (vs plain TypeScript)

- **Purity and explicit effects**  
  PureScript separates pure code from `Effect`/`Aff`, so side effects cannot appear unnoticed in domain logic. This makes reasoning about behaviour and testing significantly easier than in typical TS.

- **Very strong type system**  
  Haskell‑grade types (`newtype`, higher‑kinded types, type classes) give strong guarantees about domain models and make invalid states harder to represent.

- **Principled validation**  
  The `purescript-validation` library provides applicative validation with error accumulation; the domain wraps it in `Domain.Validation` for a clear, reusable pattern.

- **Excellent for executable specifications**  
  The workflow reads almost like a specification of the business rules. When it compiles, many classes of errors have already been excluded.

- **Clear functional core / shell boundary**  
  The PureScript modules form a pure core, with a very thin Node/TypeScript shell for HTTP. This separation is much harder to enforce in idiomatic TS.

## Cons / Trade‑offs

- **Steep learning curve**  
  PureScript’s Haskell‑style type system and syntax can be a big step up for teams used only to TS or OO languages.

- **Smaller ecosystem**  
  Compared with TypeScript, there are fewer libraries, fewer examples, and fewer engineers already familiar with the stack.

- **Interop friction**  
  While JS interop exists, it requires more boilerplate and care than staying within TS, especially around FFI boundaries and build output.

- **Build and tooling overhead**  
  Requires Spago, the PS toolchain, and a compilation step separate from the TS build, which adds complexity for smaller projects.
