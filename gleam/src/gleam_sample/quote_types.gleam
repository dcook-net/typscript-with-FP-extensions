import gleam/option.{type Option}

pub type Risk {
  Risk(
    postcode: String,
    vehicle_value: Float,
    has_previous_claims: Bool,
  )
}

pub type DateString = String

pub type RequestDto {
  RequestDto(
    customer_id: String,
    product_code: String,
    start_date: DateString,
    date_of_birth: DateString,
    risk: Risk,
    promo_code: String,
    correlation_id: String,
  )
}

pub type ValidRequest {
  ValidRequest(
    customer_id: String,
    product_code: String,
    start_date: DateString,
    date_of_birth: DateString,
    risk: Risk,
    promo_code: Option(String),
    correlation_id: String,
  )
}

pub type Decision {
  Decision(
    code: String,
    message: String,
  )
}

pub type QuoteResponse {
  QuoteResponse(
    status: String,
    quote_reference: String,
    price: Float,
    currency: String,
    expires_at: String,
    decisions: List(Decision),
  )
}

pub type ValidationError {
  ValidationError(
    field: String,
    code: String,
    message: String,
  )
}

pub type DownstreamOutcome {
  DownstreamOk(QuoteResponse)
  DownstreamNotFound
  DownstreamInvalidState
  DownstreamTransportError(String)
}

pub type DomainError {
  ValidationFailed(List(ValidationError))
  NotFound
  InvalidState
  UpstreamUnavailable
  UnexpectedError(String)
}

pub type DomainResult {
  Quoted(QuoteResponse)
  Error(DomainError)
}

pub type PricingCommand {
  PricingCommand(
    customer_id: String,
    product_code: String,
  )
}

pub type WorkflowStep {
  Completed(DomainResult)
  NeedsPricing(PricingCommand)
}
