# ReScript – Pros and Cons

## Pros (vs plain TypeScript)

- **Algebraic data types with JS‑friendly output**  
  Variants and pattern matching give you proper sum types for domain results, errors, and validation codes, while compiling to simple, predictable JS.

- **Good fit for JS/React ecosystems**  
  ReScript is designed for JS interop, so consuming existing JS/TS libraries is straightforward compared with more exotic FP languages.

- **Null‑free by default**  
  Option types and strictness around `undefined` help avoid a large class of runtime errors that are common in TS codebases.

- **Ergonomic, pipe‑friendly style**  
  The syntax is optimised for pipeline‑oriented, expression‑based code, which maps well to the kind of workflow logic shown in the sample.

- **Simple build story**  
  The compiler outputs JS directly with minimal configuration, which is lighter than mixing TS with a separate language toolchain.

## Cons / Trade‑offs

- **Another language and syntax to learn**  
  Even though it targets JS, ReScript’s syntax and module system are different from TS, which can be a hurdle for teams heavily invested in TS idioms.

- **Smaller ecosystem than TS**  
  Fewer libraries, community resources, and off‑the‑shelf integrations than the mainstream TS ecosystem.

- **Tooling differences**  
  Although ReScript tooling is good, it is not the same as the TS tooling baked into many editors and build systems, which can cause some friction.

- **Interop boundaries still exist**  
  When interop with existing TS code is needed, types and values must be mapped explicitly at the boundaries instead of being shared directly.
