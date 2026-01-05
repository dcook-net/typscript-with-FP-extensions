# Fable / F# – Pros and Cons

## Pros (vs plain TypeScript)

- **Richer domain modelling**  
  Discriminated unions, records, and single‑case DUs make it easy to encode domain concepts like `CustomerId`, `ProductCode`, `QuoteReference`, and validation codes without relying on "just strings".

- **Immutability by default**  
  Most values in F# are immutable unless you explicitly opt in to mutation. Records, lists, and `let` bindings are all persistent by default, which makes it easier to reason about state, avoid accidental shared mutation, and introduce concurrency without worrying about data races in the core workflow logic.

- **Powerful, expressive type system**  
  Pattern matching, type inference, and algebraic data types give better exhaustiveness and refactor safety than TS unions in practice.

- **Nominal domain types (vs structural TS)**  
  In F# records and discriminated unions are nominal: two types with the same fields are not interchangeable unless they are defined as the same type. This makes single‑case DUs like `CustomerId` and `ProductCode` genuinely distinct types at compile time, so you cannot accidentally mix them up. In TypeScript’s structural type system you have to simulate this with branded types or conventions, whereas in F# it falls out of the default type system.

- **Null‑safe by default**  
  Idiomatic F# code almost never uses `null`: absence is modelled with `option` or discriminated unions instead. This pushes `null` to the very edges, making it much harder for unexpected `null` values to creep into core domain logic compared with typical TS or C# code.

- **First‑class validation and error handling**  
  FsToolkit.ErrorHandling plus F# computation expressions make it natural to express railway‑oriented workflows and accumulated validation without ad‑hoc helpers.

- **Pipeline‑friendly composition**  
  The `|>` operator and function‑first style make it natural to build workflows as readable pipelines: you compose small functions and pass data through them step by step. Combined with strong types and type inference, this makes the quote workflow read as a sequence of transformations rather than nested function calls or ad‑hoc control flow, which is harder to achieve cleanly in typical TS.

- **Functional core, imperative shell**  
  The F# code encourages a clear separation between pure workflow logic and the impure Node/HTTP edge, which is harder to enforce in idiomatic TS.

- **Ecosystem and tooling**  
  Mature .NET tooling (IDE support, analyzers, refactorings) and a large library ecosystem, combined with Fable to target JS, give a robust foundation for larger systems.

- **Ecosystem and tooling**  
  F# sits on top of the full .NET ecosystem: you can use a huge range of production‑grade libraries from NuGet (HTTP, persistence, messaging, cloud SDKs, etc.) as well as F#‑specific FP libraries. Compared with a pure TS stack you trade the very large, fast‑moving npm ecosystem for a more curated, long‑lived .NET ecosystem, while still being able to interop with JS libraries via Fable when needed.

- **First‑class debugging for the core workflow**  
  When the F# domain logic is exercised via .NET tests you can debug it with the full .NET toolchain (Visual Studio, Rider, Ionide for VS Code) instead of only stepping through generated JS. Breakpoints, watches, and stepping all work directly against the discriminated unions and records in the workflow, which can feel more precise and informative than debugging a comparable TS/JS implementation.

- **Strong Type inference**  
  F#’s ML‑style type inference means the compiler can usually infer precise types for functions and data without annotations, even across function boundaries. You still get rich algebraic types and exhaustiveness checks, but with far less type annotation noise than an equivalent, strongly‑typed TS implementation would typically require.

- **Leaning on the compiler**  
  The combination of strong types, nominal domain models, and strong type inference means you can push a lot of correctness into the type system and let the compiler guide you. Refactors to the quote workflow tend to either compile cleanly or fail loudly in the right places, so you get fast, precise feedback instead of chasing runtime bugs.

- **Making illegal states hard to represent**  
  Single‑case DUs, options instead of `null`, and explicit validation codes make it straightforward to rule out many invalid states in the type system. For example, a `CustomerId` cannot be confused with a `ProductCode`, and a missing date is modelled as `option` rather than an unchecked `null`. In TypeScript you can approximate this with branded types and discipline, but in F# it is the default way of modelling the domain.

- **Reuse across .NET**
  Because F# runs on .NET, the pure domain and workflow code can be compiled into a normal .NET library and consumed from C# or other .NET languages. Even some of the more impure infrastructure can be shared, although F#‑specific patterns (e.g. computation expressions, curried functions) are a bit less ergonomic to call from C#.

## Cons / Trade‑offs

- **Additional runtime and build toolchain**  
  On top of Node/JS you also need the .NET SDK and the Fable compiler, plus an extra F#→JS compilation step in CI/Docker. 
  Once scripted this is manageable, but it is still more moving parts than a pure TS service.

- **Learning curve for F# and FsToolkit**  
  Developers used only to OO/TS need to learn F# syntax, expression‑oriented programming, and FsToolkit patterns.

- **Two ecosystems to understand**  
  When targeting JS you need to be aware of both .NET/F# and Node/JS tooling, which can add mental overhead for teams.

- **Runtime interop seams**  
  Although interop is good, there are still boundaries (e.g. JSON, JS callbacks) where data must be marshalled between F# and JS, which would not exist in a pure TS stack.

- **Requires .NET SDK Installed**
  Devs need this installed locally to build and run. Although this is a one time install, which can be documented in the setup instructions, and automated.
  This is a dependency that needs to be maintained (.NET has an annual release cycle for major versions), but Renovate should be able to manage that. F# also has a release cycle, but it is less frequent than .NET’s and Renovate should be able to manage that too. Changes to the core language and libraries are deliberately conservative: maintainers focus on making the language better rather than following short‑term trends. As a result the language is very stable, and F# code is less likely to break over time due to platform churn.

- **Smaller language community than TS**  
  While the F# community is active and high‑quality, it is much smaller than the mainstream TypeScript/JavaScript world. There are fewer blog posts, Q&A answers, and “copy‑pasteable” examples.