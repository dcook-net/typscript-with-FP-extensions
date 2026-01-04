# Gleam – Pros and Cons

## Pros (vs plain TypeScript)

- **Small, focused, strongly‑typed language**  
  Gleam has a compact core with algebraic data types, `Result`, and `Option`, making it easy to model the domain precisely (IDs, dates, promo codes, validation codes) without the looseness of TS.

- **Designed for reliability (BEAM heritage)**  
  Although this sample targets JS, Gleam’s design is shaped by the Erlang/Elixir ecosystem, with a strong emphasis on correctness and simple, predictable semantics.

- **Clear functional style**  
  Immutability and expression‑oriented code encourage small, composable functions and a clear separation between pure logic and side effects.

- **Good cross‑pollination value**  
  Seeing the same workflow in Gleam provides a useful reference for how the domain might look in a BEAM‑based service or in other ML‑style languages.

- **Null‑safe, explicit absence and errors**  
  Gleam uses `Option` and `Result` instead of `null` or unchecked exceptions in normal code, so absence and failure are always visible in the types. This pushes “might be missing” and “might fail” cases into the type system rather than comments.

- **Making illegal states hard to represent**  
  Algebraic data types and typed records make it straightforward to model only valid domain states. Different stages of the quote workflow, and different error shapes, can be captured as distinct variants so many "this combination should never happen" states are not representable at all.

- **Leaning on the compiler and type inference**  
  Hindley–Milner‑style type inference and exhaustiveness checking on pattern matches mean refactors tend to either compile cleanly or fail with precise type errors, guiding you to every place that needs updating with relatively little type annotation.

## Cons / Trade‑offs

- **Relatively young ecosystem**  
  Fewer libraries, tools, and community resources than for TS, F#, or even PureScript.

- **Less common on teams**  
  Most engineers will not have prior Gleam experience, so adoption carries a training cost.

- **Additional build and tooling complexity**  
  Requires the Gleam toolchain and a separate build step from TS, which adds overhead for small or JS‑only projects.

- **Interop seams with JS**  
  While Gleam can target JS, data still needs to be mapped at the edges; you do not get the same "drop‑in" feel as writing everything in TS.
