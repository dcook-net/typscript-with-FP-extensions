# PureScript – Pros and Cons

## Pros (vs plain TypeScript)

- **Purity and explicit effects**  
  PureScript separates pure code from `Effect`/`Aff`, so side effects cannot appear unnoticed in domain logic. This makes reasoning about behaviour and testing significantly easier than in typical TS.

- **Immutability by default**  
  Most domain values and data structures are immutable, and updates produce new values rather than mutating in place. Combined with explicit effects, this makes it easier to reason about state over time and avoid accidental shared mutation in the quote workflow.

- **Very strong type system**  
  Haskell‑grade types (`newtype`, higher‑kinded types, type classes) and Hindley–Milner style type inference give strong guarantees about domain models with relatively little annotation noise.

- **Making illegal states hard to represent**  
  Algebraic data types, `newtype` wrappers, and use of `Maybe`/`Either` make it natural to encode only valid combinations of data. Absence and error cases are modelled explicitly, so many “should never happen” states simply cannot be constructed in normal PureScript code.

- **Leaning on the compiler**  
  Strong static types and inference mean you can lean on the compiler during refactors: breaking changes tend to surface as type errors in precisely the places that need updating, rather than as subtle runtime bugs.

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


Things I don't like about pure script:

- Having to explicitly write the function signature about every expression is annoying and noisy
- 