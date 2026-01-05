import gleam/javascript/promise

import gleam_sample/quote_types as qt

@external(javascript, "./quote_pricing_ffi.mjs", "call_pricing_service")
fn js_call_pricing_service(
  max_start_date: qt.DateString,
  command: qt.PricingCommand,
) -> promise.Promise(qt.DownstreamOutcome)

pub fn create_call_pricing_service(
  max_start_date max_start_date: qt.DateString,
) -> fn(qt.PricingCommand) -> promise.Promise(qt.DownstreamOutcome) {
  fn(command: qt.PricingCommand) {
    js_call_pricing_service(max_start_date, command)
  }
}
