import gleam_sample/quote_types as qt

// Helpers for constructing downstream outcomes from Node/TypeScript

pub fn downstream_ok(quote quote: qt.QuoteResponse) -> qt.DownstreamOutcome {
  qt.DownstreamOk(quote)
}

pub fn downstream_not_found() -> qt.DownstreamOutcome {
  qt.DownstreamNotFound
}

pub fn downstream_invalid_state() -> qt.DownstreamOutcome {
  qt.DownstreamInvalidState
}

pub fn downstream_transport_error(message message: String) -> qt.DownstreamOutcome {
  qt.DownstreamTransportError(message)
}
