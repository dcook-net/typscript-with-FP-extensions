type risk = {
  postcode: string,
  vehicleValue: float,
  hasPreviousClaims: bool,
}

type dateString = string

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
  customerId: string,
  productCode: string,
  startDate: dateString,
  dateOfBirth: dateString,
  risk: risk,
  promoCode: option<string>,
  correlationId: string,
}

type decision = {
  code: string,
  message: string,
}

type quoteResponse = {
  status: string,
  quoteReference: string,
  price: float,
  currency: string,
  expiresAt: string,
  decisions: array<decision>,
}

type validationError = {
  field: string,
  code: string,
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