module Promise = Js.Promise
module String2 = Js.String2
open QuoteTypes
open Validation

type env = {
  today: dateString,
  todayYear: int,
  maxStartDate: dateString,
  callPricingService: validRequest => Promise.t<downstreamOutcome>,
}

let promoCodeMinLength = 4
let promoCodeMaxLength = 10
let invalidFormatCode = InvalidFormat
let requiredCode = Required
let outOfRangeCode = OutOfRange
let underageCode = Underage

let promoLengthMessage =
  "Promo code must be "
  ++ Js.Int.toString(promoCodeMinLength)
  ++ " to "
  ++ Js.Int.toString(promoCodeMaxLength)
  ++ " characters"

let makeError = (~field: string, ~code: validationCode, ~message: string): validationError => {
  field,
  code,
  message,
}

let invalidField = (~field, ~code, ~message) => invalid(makeError(~field, ~code, ~message))

let validateNonEmpty = (~field, value: string) =>
  switch Js.String.trim(value) {
  | "" => invalidField(~field, ~code=requiredCode, ~message="Field is required")
  | trimmed => valid(trimmed)
  }

let validateVehicleValue = value =>
  if value > 0.0 {
    valid(value)
  } else {
    invalidField(
      ~field="risk.vehicleValue",
      ~code=MustBePositive,
      ~message="Vehicle value must be greater than zero",
    )
  }

let validateRisk = (risk: risk) => {
  let vPostcode = validateNonEmpty(~field="risk.postcode", risk.postcode)
  let vVehicleValue = validateVehicleValue(risk.vehicleValue)

  switch (vPostcode, vVehicleValue) {
  | (Valid(postcode), Valid(vehicleValue)) =>
    Valid(
      (
        {
          postcode,
          vehicleValue,
          hasPreviousClaims: risk.hasPreviousClaims,
        }: risk
      ),
    )
  | (Invalid(e1), Valid(_)) => Invalid(e1)
  | (Valid(_), Invalid(e2)) => Invalid(e2)
  | (Invalid(e1), Invalid(e2)) => Invalid(List.concat(list{e1, e2}))
  }
}

let validatePromoCode = (promoOpt: option<string>): validation<option<promoCode>> =>
  switch promoOpt {
  | None => valid(None)
  | Some(code) =>
    let trimmed = Js.String.trim(code)
    let len = Js.String.length(trimmed)
    if len === 0 {
      valid(None)
    } else if len < promoCodeMinLength || len > promoCodeMaxLength {
      invalidField(
        ~field="promoCode",
        ~code=invalidFormatCode,
        ~message=promoLengthMessage,
      )
    } else {
      let upper = Js.String.toUpperCase(trimmed)
      if upper == trimmed {
        valid(Some(PromoCode(trimmed)))
      } else {
        invalidField(
          ~field="promoCode",
          ~code=invalidFormatCode,
          ~message="Promo code must use A-Z and 0-9 only",
        )
      }
    }
  }

let parseYear = (~field, value: string): validation<int> =>
  switch Belt.Int.fromString(value) {
  | Some(year) => valid(year)
  | None => invalidField(~field, ~code=invalidFormatCode, ~message="Year must be numeric")
  }

let isIsoDate = (s: string): bool => {
  let len = Js.String.length(s)

  let isDigitAt = i => {
    let code = String2.charCodeAt(s, i)
    code >= 48.0 && code <= 57.0
  }

  let charIs = (ch: string, i: int) => String2.charAt(s, i) == ch

  len == 10
  && isDigitAt(0)
  && isDigitAt(1)
  && isDigitAt(2)
  && isDigitAt(3)
  && isDigitAt(5)
  && isDigitAt(6)
  && isDigitAt(8)
  && isDigitAt(9)
  && charIs("-", 4)
  && charIs("-", 7)
}

let validateDateOfBirth = (env: env, dob: dateString): validation<dateOfBirth> => {
  if !isIsoDate(dob) {
    invalidField(
      ~field="dateOfBirth",
      ~code=invalidFormatCode,
      ~message="Date of birth must be YYYY-MM-DD",
    )
  } else {
    let yearStr = Js.String.slice(~from=0, ~to_=4, dob)
    let vYear = parseYear(~field="dateOfBirth", yearStr)
    andThen(year => {
      let ageYears = env.todayYear - year
      if ageYears >= 18 {
        valid(DateOfBirth(dob))
      } else {
        invalidField(
          ~field="dateOfBirth",
          ~code=underageCode,
          ~message="Customer must be at least 18 years old",
        )
      }
    }, vYear)
  }
}

let isOnOrAfter = (a: dateString, b: dateString) => a >= b

let isOnOrBefore = (a: dateString, b: dateString) => a <= b

let validateStartDate = (env: env, startDate: dateString): validation<startDate> => {
  if !isIsoDate(startDate) {
    invalidField(
      ~field="startDate",
      ~code=invalidFormatCode,
      ~message="Start date must be YYYY-MM-DD",
    )
  } else if !isOnOrAfter(startDate, env.today) {
    invalidField(
      ~field="startDate",
      ~code=outOfRangeCode,
      ~message="Start date cannot be in the past",
    )
  } else if !isOnOrBefore(startDate, env.maxStartDate) {
    invalidField(
      ~field="startDate",
      ~code=outOfRangeCode,
      ~message="Start date cannot be more than 30 days in the future",
    )
  } else {
    valid(StartDate(startDate))
  }
}

let validateCorrelationId = value => {
  let trimmed = Js.String.trim(value)
  if Js.String.length(trimmed) == 0 {
    invalidField(~field="correlationId", ~code=requiredCode, ~message="Correlation ID is required")
  } else {
    valid(trimmed)
  }
}

let parseRequest = (env: env, dto: requestDto): validation<validRequest> => {
  let vCustomerId = map(customerId => CustomerId(customerId), validateNonEmpty(~field="customerId", dto.customerId))
  let vProductCode = map(productCode => ProductCode(productCode), validateNonEmpty(~field="productCode", dto.productCode))
  let vStartDate = validateStartDate(env, dto.startDate)
  let vDob = validateDateOfBirth(env, dto.dateOfBirth)
  let vRisk = validateRisk(dto.risk)
  let vPromo = validatePromoCode(dto.promoCode)
  let vCorrelationId = map(correlationId => CorrelationId(correlationId), validateCorrelationId(dto.correlationId))

  let createValidRequest = customerId => productCode => startDate => dateOfBirth => risk => promoCode => (
    correlationId
  ): validRequest => {
    customerId,
    productCode,
    startDate,
    dateOfBirth,
    risk,
    promoCode,
    correlationId,
  }

  map(createValidRequest, vCustomerId)
  ->apply(vProductCode)
  ->apply(vStartDate)
  ->apply(vDob)
  ->apply(vRisk)
  ->apply(vPromo)
  ->apply(vCorrelationId)
}

let mapDownstreamOutcome = outcome =>
  switch outcome {
  | DownstreamOk(quote) => quote->Quoted
  | DownstreamNotFound => NotFound->Error
  | DownstreamInvalidState => InvalidState->Error
  | DownstreamTransportError(_) => UpstreamUnavailable->Error
  }

let handle = (env: env, dto: requestDto): Promise.t<domainResult> => {
  switch parseRequest(env, dto) {
  | Valid(validRequest) =>
    Promise.then_(
      outcome => Promise.resolve(mapDownstreamOutcome(outcome)),
      env.callPricingService(validRequest),
    )
  | Invalid(errors) =>
    errors
    ->ValidationFailed
    ->Error
    ->Promise.resolve
  }
}