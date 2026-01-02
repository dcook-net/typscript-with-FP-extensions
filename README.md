# FP Pricing Samples

Four minimal pricing service samples showing the same workflow in different FP languages:

- Fable (F# → JavaScript)
- PureScript
- ReScript
- Gleam

Each subfolder (`fable/`, `purescript/`, `rescript/`, `gleam/`) contains its own README with language-specific setup and commands.


## Comparing the FP samples

For each implementation there is a short pros/cons document:

- [Fable / F#](fable/ProsAndCons.md)
- [PureScript](purescript/ProsAndCons.md)
- [ReScript](rescript/ProsAndCons.md)
- [Gleam](gleam/ProsAndCons.md)

These outline what each language brings over plain TypeScript, the trade-offs involved, and when you might choose one over another.


## Running all samples

From the repo root:

```sh
npm install

# Build and test all four samples (requires .NET for Fable)
npm test

# Or directly
bash ./run-all.sh
```

For collaborators without .NET installed, you can run everything except Fable:
```sh 
npm run test:no-fable
```