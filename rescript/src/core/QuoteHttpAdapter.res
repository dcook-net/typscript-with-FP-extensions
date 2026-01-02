module Q = QuoteTypes
module QW = QuoteWorkflow
module QWT = QuoteWorkflowTypes
module QWC = QuoteWorkflowCore
module Pricing = QuotePricing
module Promise = Js.Promise

type httpResult = {
  status: int,
  body: Js.Json.t,
}

let decisionToJson = (d: Q.decision): Js.Json.t =>
  Js.Dict.fromArray([
    ("code", Js.Json.string(d.code)),
    ("message", Js.Json.string(d.message)),
  ])
  ->Js.Json.object_

let quoteToJson = (quote: Q.quoteResponse): Js.Json.t => {
  let Q.QuoteReference(quoteReference) = quote.quoteReference
  let Q.ExpiryDate(expiresAt) = quote.expiresAt

  let decisionsJson =
    quote.decisions
    ->Belt.Array.map(decisionToJson)
    ->Js.Json.array

  Js.Dict.fromArray([
    ("status", Js.Json.string(quote.status)),
    ("quoteReference", Js.Json.string(quoteReference)),
    ("price", Js.Json.number(quote.price)),
    ("currency", Js.Json.string(quote.currency)),
    ("expiresAt", Js.Json.string(expiresAt)),
    ("decisions", decisionsJson),
  ])
  ->Js.Json.object_
}

let validationCodeToString = (code: Q.validationCode): string =>
  switch code {
  | Q.Required => "REQUIRED"
  | Q.InvalidFormat => "INVALID_FORMAT"
  | Q.OutOfRange => "OUT_OF_RANGE"
  | Q.Underage => "UNDERAGE"
  | Q.MustBePositive => "MUST_BE_POSITIVE"
  }

let validationErrorToJson = (e: Q.validationError): Js.Json.t =>
  Js.Dict.fromArray([
    ("field", Js.Json.string(e.field)),
    ("code", Js.Json.string(validationCodeToString(e.code))),
    ("message", Js.Json.string(e.message)),
  ])
  ->Js.Json.object_

let validationErrorsToJson = (errors: list<Q.validationError>): Js.Json.t =>
  errors
  ->Array.of_list
  ->Belt.Array.map(validationErrorToJson)
  ->Js.Json.array

let errorBody = (~errorCode: string, ~message: string): Js.Json.t =>
  Js.Dict.fromArray([
    ("errorCode", Js.Json.string(errorCode)),
    ("message", Js.Json.string(message)),
  ])
  ->Js.Json.object_

let validationFailedBody = (errors: list<Q.validationError>): Js.Json.t =>
  Js.Dict.fromArray([
    ("errorCode", Js.Json.string("VALIDATION_FAILED")),
    ("errors", validationErrorsToJson(errors)),
  ])
  ->Js.Json.object_

let toHttpResult = (result: Q.domainResult): httpResult =>
  switch result {
  | Q.Quoted(quote) => {
      status: 200,
      body: quoteToJson(quote),
    }
  | Q.Error(Q.ValidationFailed(errors)) => {
      status: 400,
      body: validationFailedBody(errors),
    }
  | Q.Error(Q.NotFound) => {
      status: 404,
      body: errorBody(~errorCode="NOT_FOUND", ~message="Quote not found"),
    }
  | Q.Error(Q.InvalidState) => {
      status: 409,
      body: errorBody(
        ~errorCode="INVALID_STATE",
        ~message="Quote in invalid state",
      ),
    }
  | Q.Error(Q.UpstreamUnavailable) => {
      status: 503,
      body: errorBody(
        ~errorCode="UPSTREAM_UNAVAILABLE",
        ~message="Pricing service unavailable",
      ),
    }
  | Q.Error(Q.UnexpectedError(message)) => {
      status: 500,
      body: errorBody(~errorCode="UNEXPECTED_ERROR", ~message),
    }
  }

let execute = (
  env: QW.env,
  dto: Q.requestDto,
): Promise.t<httpResult> =>
  switch QWC.handleStep(env, dto) {
  | QWT.Completed(result) =>
    result
    ->toHttpResult
    ->Promise.resolve
  | QWT.NeedsPricing(command) =>
    let pricingEnv: Pricing.pricingEnv = {maxStartDate: env.maxStartDate}

    Promise.then_(
      outcome => {
        outcome
        ->QWC.completeWithDownstream
        ->toHttpResult
        ->Promise.resolve
      },
      Pricing.createCallPricingService(pricingEnv, command),
    )
  }
