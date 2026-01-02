// HttpResult shape we expect back from the F# HttpWorkflow at the HTTP boundary.
// As with the input contracts, this file is hand-written; Fable does not emit
// a declaration for it in this sample. Keeping it here documents the contract
// between HttpWorkflow.fs and the TypeScript edge and keeps server.ts fully typed.
export type HttpValidationError = {
  field: string;
  code: string;
  message: string;
};

export type HttpBody = {
  status: string;
  quoteReference: string;
  price: number;
  currency: string;
  expiresAt: string;
  decisions: string[];
  errorCode: string;
  message: string;
  errors: HttpValidationError[];
};

export type HttpResult = {
  status: number;
  body: HttpBody;
};
