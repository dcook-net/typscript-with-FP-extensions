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

## Cons / Trade‑offs

- **Relatively young ecosystem**  
  Fewer libraries, tools, and community resources than for TS, F#, or even PureScript.

- **Less common on teams**  
  Most engineers will not have prior Gleam experience, so adoption carries a training cost.

- **Additional build and tooling complexity**  
  Requires the Gleam toolchain and a separate build step from TS, which adds overhead for small or JS‑only projects.

- **Interop seams with JS**  
  While Gleam can target JS, data still needs to be mapped at the edges; you do not get the same "drop‑in" feel as writing everything in TS.
