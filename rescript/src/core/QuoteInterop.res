/* Shape that is easy for Node/TypeScript to consume */
type jsDomainResult = {
  kind: string,
  quote: option<QuoteTypes.quoteResponse>,
  validationErrors: option<array<QuoteTypes.validationError>>,
  errorMessage: option<string>,
}

let toJsDomainResult = (result: QuoteTypes.domainResult): jsDomainResult =>
  switch result {
  | QuoteTypes.Quoted(quote) =>
      {
        kind: "Quoted",
        quote: Some(quote),
        validationErrors: None,
        errorMessage: None,
      }
  | QuoteTypes.Error(QuoteTypes.ValidationFailed(errors)) =>
      {
        kind: "ValidationFailed",
        quote: None,
        validationErrors: Some(Array.of_list(errors)),
        errorMessage: None,
      }
  | QuoteTypes.Error(QuoteTypes.NotFound) =>
      {
        kind: "NotFound",
        quote: None,
        validationErrors: None,
        errorMessage: None,
      }
  | QuoteTypes.Error(QuoteTypes.InvalidState) =>
      {
        kind: "InvalidState",
        quote: None,
        validationErrors: None,
        errorMessage: None,
      }
  | QuoteTypes.Error(QuoteTypes.UpstreamUnavailable) =>
      {
        kind: "UpstreamUnavailable",
        quote: None,
        validationErrors: None,
        errorMessage: None,
      }
  | QuoteTypes.Error(QuoteTypes.UnexpectedError(message)) =>
      {
        kind: "UnexpectedError",
        quote: None,
        validationErrors: None,
        errorMessage: Some(message),
      }
  }

/* Helpers for building downstream outcomes from Node */
let downstreamOk = (quote: QuoteTypes.quoteResponse): QuoteTypes.downstreamOutcome =>
  QuoteTypes.DownstreamOk(quote)

let downstreamNotFound: QuoteTypes.downstreamOutcome = QuoteTypes.DownstreamNotFound

let downstreamInvalidState: QuoteTypes.downstreamOutcome = QuoteTypes.DownstreamInvalidState

let downstreamTransportError = (message: string): QuoteTypes.downstreamOutcome =>
  QuoteTypes.DownstreamTransportError(message)
