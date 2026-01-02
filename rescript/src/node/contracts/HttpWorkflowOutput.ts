// HttpResult shape we expect back from the ReScript HttpWorkflow at the HTTP boundary.
// As with the input contracts, this file is hand-written; the ReScript compiler in this
// sample only emits JavaScript (.bs.js) and does not generate TypeScript declarations.
// Keeping this contract here documents the boundary between the ReScript workflow and
// the TypeScript edge. In a real system this could be generated from the ReScript
// source or build artefacts, but that extra tooling is intentionally out of scope.
export type HttpResult = {
  status: number;
  body: unknown;
};
