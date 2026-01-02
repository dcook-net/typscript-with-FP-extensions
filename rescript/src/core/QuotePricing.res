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
  let baseQuote: quoteResponse = {
    status: "QUOTED",
    quoteReference: "RESCRIPT-" ++ command.customerId ++ "-" ++ command.productCode,
    price: 123.45,
    currency: "GBP",
    expiresAt: env.maxStartDate,
    decisions: [],
  }

  let outcome =
    switch command.productCode {
    | "NOT_FOUND" => DownstreamNotFound
    | "INVALID_STATE" => DownstreamInvalidState
    | "TIMEOUT" => DownstreamTransportError("Simulated timeout")
    | _ => DownstreamOk(baseQuote)
    }

  Promise.resolve(outcome)
}
