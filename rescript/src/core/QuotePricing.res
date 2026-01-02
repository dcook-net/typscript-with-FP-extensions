open QuoteTypes
module QWT = QuoteWorkflowTypes

module Promise = Js.Promise

type pricingEnv = {
  maxStartDate: dateString,
}

let createCallPricingService = (
  env: pricingEnv,
  command: QWT.pricingCommand,
): Promise.t<downstreamOutcome> => {
  let CustomerId(customerId) = command.customerId
  let ProductCode(productCode) = command.productCode

  let baseQuote: quoteResponse = {
    status: "QUOTED",
    quoteReference: QuoteReference("RESCRIPT-" ++ customerId ++ "-" ++ productCode),
    price: 123.45,
    currency: "GBP",
    expiresAt: ExpiryDate(env.maxStartDate),
    decisions: [],
  }

  let outcome =
    switch productCode {
    | "NOT_FOUND" => DownstreamNotFound
    | "INVALID_STATE" => DownstreamInvalidState
    | "TIMEOUT" => DownstreamTransportError("Simulated timeout")
    | _ => DownstreamOk(baseQuote)
    }

  Promise.resolve(outcome)
}
