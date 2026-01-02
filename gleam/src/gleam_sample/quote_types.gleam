import gleam/option.{type Option}

pub type Risk {
  Risk(
    postcode: String,
    vehicle_value: Float,
    has_previous_claims: Bool,
  )
}

pub type DateString = String

pub type CustomerId {
  CustomerId(value: String)
}

pub type ProductCode {
  ProductCode(value: String)
}

pub type CorrelationId {
  CorrelationId(value: String)
}

pub type QuoteReference {
  QuoteReference(value: String)
}

pub type StartDate {
  StartDate(value: DateString)
}

pub type DateOfBirth {
  DateOfBirth(value: DateString)
}

pub type ExpiryDate {
  ExpiryDate(value: DateString)
}

pub type PromoCode {
  PromoCode(value: String)
}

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
    customer_id: CustomerId,
    product_code: ProductCode,
    start_date: StartDate,
    date_of_birth: DateOfBirth,
    risk: Risk,
    promo_code: Option(PromoCode),
    correlation_id: CorrelationId,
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
    quote_reference: QuoteReference,
    price: Float,
    currency: String,
    expires_at: ExpiryDate,
    decisions: List(Decision),
  )
}

pub type ValidationCode {
  Required
  InvalidFormat
  OutOfRange
  Underage
  MustBePositive
}

pub type ValidationError {
  ValidationError(
    field: String,
    code: ValidationCode,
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
    customer_id: CustomerId,
    product_code: ProductCode,
  )
}

pub type WorkflowStep {
  Completed(DomainResult)
  NeedsPricing(PricingCommand)
}
