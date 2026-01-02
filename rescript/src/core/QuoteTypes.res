type risk = {
  postcode: string,
  vehicleValue: float,
  hasPreviousClaims: bool,
}

type dateString = string

type customerId =
  | CustomerId(string)

type productCode =
  | ProductCode(string)

type correlationId =
  | CorrelationId(string)

type quoteReference =
  | QuoteReference(string)

type startDate =
  | StartDate(dateString)

type dateOfBirth =
  | DateOfBirth(dateString)

type expiryDate =
  | ExpiryDate(dateString)

type promoCode =
  | PromoCode(string)

type requestDto = {
  customerId: string,
  productCode: string,
  startDate: dateString,
  dateOfBirth: dateString,
  risk: risk,
  promoCode: option<string>,
  correlationId: string,
}

type validRequest = {
  customerId: customerId,
  productCode: productCode,
  startDate: startDate,
  dateOfBirth: dateOfBirth,
  risk: risk,
  promoCode: option<promoCode>,
  correlationId: correlationId,
}

type decision = {
  code: string,
  message: string,
}

type quoteResponse = {
  status: string,
  quoteReference: quoteReference,
  price: float,
  currency: string,
  expiresAt: expiryDate,
  decisions: array<decision>,
}
type validationCode =
  | Required
  | InvalidFormat
  | OutOfRange
  | Underage
  | MustBePositive

type validationError = {
  field: string,
  code: validationCode,
  message: string,
}

type downstreamOutcome =
  | DownstreamOk(quoteResponse)
  | DownstreamNotFound
  | DownstreamInvalidState
  | DownstreamTransportError(string)

type domainError =
  | ValidationFailed(list<validationError>)
  | NotFound
  | InvalidState
  | UpstreamUnavailable
  | UnexpectedError(string)

type domainResult =
  | Quoted(quoteResponse)
  | Error(domainError)