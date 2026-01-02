import gleam/javascript/promise

import gleam_sample/quote_types as qt

pub fn create_call_pricing_service(max_start_date max_start_date: qt.DateString) -> fn(qt.PricingCommand) -> promise.Promise(qt.DownstreamOutcome) {
  fn(command: qt.PricingCommand) {
    let customer_id = command.customer_id.value
    let product_code = command.product_code.value

    let quote_reference =
      "GLEAM-" <> customer_id <> "-" <> product_code

    let base_quote = qt.QuoteResponse(
      status: "QUOTED",
      quote_reference: qt.QuoteReference(quote_reference),
      price: 123.45,
      currency: "GBP",
      expires_at: qt.ExpiryDate(max_start_date),
      decisions: [],
    )

    case product_code {
      "NOT_FOUND" ->
        qt.DownstreamNotFound
        |> promise.resolve

      "INVALID_STATE" ->
        qt.DownstreamInvalidState
        |> promise.resolve

      "TIMEOUT" ->
        qt.DownstreamTransportError("Simulated timeout")
        |> promise.resolve

      _ ->
        qt.DownstreamOk(base_quote)
        |> promise.resolve
    }
  }
}
