namespace FableSample.Domain

open System
open FsToolkit.ErrorHandling
open FableSample.Domain

module QuoteWorkflow =
  
  let private mkError field code message : ValidationError =
    { Field = field; Code = code; Message = message }

  let private invalidField field code message : Result<'a, ValidationError list> =
    mkError field code message |> Validation.error

  let private invalidFormatCode = "INVALID_FORMAT"
  let private requiredCode = "REQUIRED"
  let private outOfRangeCode = "OUT_OF_RANGE"
  let private underageCode = "UNDERAGE"

  let private promoCodeMinLength = 4
  let private promoCodeMaxLength = 10

  let private trimmedOrNone (value: string) : string option =
    let trimmed = value.Trim()
    if String.IsNullOrWhiteSpace trimmed then None else Some trimmed

  let private isUpperAlphaNumeric (c: char) =
    Char.IsDigit c || (Char.IsLetter c && Char.IsUpper c)

  let private hasOnlyUpperAlphaNumeric (s: string) =
    s |> Seq.forall isUpperAlphaNumeric

  let private (|PromoLengthOutOfRange|_|) length =
    if length < promoCodeMinLength || length > promoCodeMaxLength then Some () else None

  let private (|PromoHasInvalidChars|PromoCharsValid|) (code: string) =
    if hasOnlyUpperAlphaNumeric code then
      PromoCharsValid
    else
      PromoHasInvalidChars

  let private isDigitChar (c: char) = Char.IsDigit c

  let private isIsoDate (s: string) : bool =
    s.Length = 10
    && [ 0; 1; 2; 3; 5; 6; 8; 9 ]
       |> List.forall (fun i -> Char.IsDigit s.[i])
    && s.[4] = '-'
    && s.[7] = '-'

  let private validateNonEmpty field (value: string) : Result<string, ValidationError list> =
    value
    |> trimmedOrNone
    |> function
      | None -> invalidField field requiredCode "Field is required"
      | Some trimmed -> Validation.ok trimmed

  let private validateVehicleValue (value: decimal) : Result<decimal, ValidationError list> =
    if value > 0M then
      Validation.ok value
    else
      invalidField
        "risk.vehicleValue"
        "MUST_BE_POSITIVE"
        "Vehicle value must be greater than zero"

  let private validateRisk (risk: Risk) : Result<Risk, ValidationError list> =
    validation {
      let! postcode = validateNonEmpty "risk.postcode" risk.Postcode
      and! vehicleValue = validateVehicleValue risk.VehicleValue

      return
        { Postcode = postcode
          VehicleValue = vehicleValue
          HasPreviousClaims = risk.HasPreviousClaims }
    }

  let private validatePromoCode (promo: string option) : Result<string option, ValidationError list> =
    match promo with
    | None -> Validation.ok None
    | Some code ->
        let trimmedPromoCode = code.Trim()
        let invalidPromoCode = invalidField "promoCode" invalidFormatCode

        match trimmedPromoCode.Length, trimmedPromoCode with
        | 0, _ ->
            Validation.ok None

        | PromoLengthOutOfRange, _ ->
            invalidPromoCode (sprintf "Promo code must be %i to %i characters" promoCodeMinLength promoCodeMaxLength)

        | _, PromoHasInvalidChars ->
            invalidPromoCode "Promo code must use A-Z and 0-9 only"

        | _, PromoCharsValid ->
            trimmedPromoCode |> Some |> Validation.ok

  let private parseYear field (value: string) : Result<int, ValidationError list> =
    match Int32.TryParse value with
    | true, year -> Validation.ok year
    | _ -> invalidField field invalidFormatCode "Year must be numeric"

  let private validateDateOfBirth (env: Env) (dob: DateString) : Result<DateString, ValidationError list> =
    if not (isIsoDate dob) then
      invalidField
        "dateOfBirth"
        invalidFormatCode
        "Date of birth must be YYYY-MM-DD"
    else
      dob.Substring(0, 4)
      |> parseYear "dateOfBirth"
      |> Validation.bind (fun year ->
           match env.TodayYear - year with
           | age when age >= 18 ->
               Validation.ok dob
           | _ ->
               invalidField
                 "dateOfBirth"
                 underageCode
                 "Customer must be at least 18 years old")

  let private isOnOrAfter (a: DateString) (b: DateString) =
    String.CompareOrdinal(a, b) >= 0

  let private isOnOrBefore (a: DateString) (b: DateString) =
    String.CompareOrdinal(a, b) <= 0

  let (|InvalidDateFormat|StartDateInThePast|StartDateTooFarInFuture|ValidStartDate|) (env: Env, startDate: DateString) =
    if not (isIsoDate startDate) then
      InvalidDateFormat
    elif not (isOnOrAfter startDate env.Today) then
      StartDateInThePast
    elif not (isOnOrBefore startDate env.MaxStartDate) then
      StartDateTooFarInFuture
    else
      ValidStartDate

  let private validateStartDate (env: Env) (startDate: DateString) : Result<DateString, ValidationError list> =
    let invalidStartDate = invalidField "startDate"

    match env, startDate with
    | InvalidDateFormat ->
        invalidStartDate
          invalidFormatCode
          "Start date must be YYYY-MM-DD"

    | StartDateInThePast ->
        invalidStartDate
          outOfRangeCode
          "Start date cannot be in the past"

    | StartDateTooFarInFuture ->
        invalidStartDate
          outOfRangeCode
          "Start date cannot be more than 30 days in the future"

    | ValidStartDate ->
        Validation.ok startDate

  let private validateCorrelationId (value: string) : Result<string, ValidationError list> =
    value
    |> trimmedOrNone
    |> function
      | None ->
          invalidField
            "correlationId"
            requiredCode
            "Correlation ID is required"
      | Some trimmed ->
          Validation.ok trimmed

  let private parseRequest (env: Env) (dto: RequestDto) : Result<ValidRequest, ValidationError list> =
    validation {
      let! customerId     = validateNonEmpty "customerId" dto.CustomerId
      and! productCode    = validateNonEmpty "productCode" dto.ProductCode
      and! startDate      = validateStartDate env dto.StartDate
      and! dateOfBirth    = validateDateOfBirth env dto.DateOfBirth
      and! risk           = validateRisk dto.Risk
      and! promo          = validatePromoCode dto.PromoCode
      and! correlationId  = validateCorrelationId dto.CorrelationId

      return
        { CustomerId = CustomerId customerId
          ProductCode = ProductCode productCode
          StartDate = startDate
          DateOfBirth = dateOfBirth
          Risk = risk
          PromoCode = promo
          CorrelationId = CorrelationId correlationId }
    }

  let private mapDownstream (outcome: DownstreamOutcome) : DomainResult =
    match outcome with
    | DownstreamOk quote -> Quoted quote
    | DownstreamNotFound -> Error QuoteNotFound
    | DownstreamInvalidState -> Error InvalidState
    | DownstreamTransportError message -> Error(UpstreamUnavailable message)

  let completeWithDownstream (outcome: DownstreamOutcome) : DomainResult =
    mapDownstream outcome

  let handle (env: Env) (dto: RequestDto) : WorkflowStep =
    match parseRequest env dto with
    | Ok validRequest ->
        { CustomerId = validRequest.CustomerId
          ProductCode = validRequest.ProductCode }
        |> NeedsPricing

    | Result.Error errors ->
        errors
        |> ValidationFailed
        |> DomainResult.Error
        |> Completed
