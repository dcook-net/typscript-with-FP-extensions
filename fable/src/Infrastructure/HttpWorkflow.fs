namespace FableSample.Infrastructure

open FableSample.Domain

module HttpWorkflow =
  type HttpValidationError =
    { field: string
      code: string
      message: string }

  type HttpBody =
    { status: string
      quoteReference: string
      price: float
      currency: string
      expiresAt: DateString
      decisions: string array
      errorCode: string
      message: string
      errors: HttpValidationError array }

  type HttpResult =
    { status: int
      body: HttpBody }

  type HttpRisk =
    { Postcode: string
      VehicleValue: float
      HasPreviousClaims: bool }

  type HttpRequestDto =
    { CustomerId: string
      ProductCode: string
      StartDate: DateString
      DateOfBirth: DateString
      Risk: HttpRisk
      PromoCode: string option
      CorrelationId: string }

  let private simpleErrorBody errorCode message : HttpBody =
    { status = ""
      quoteReference = ""
      price = 0.0
      currency = ""
      expiresAt = ""
      decisions = [||]
      errorCode = errorCode
      message = message
      errors = [||] }

  let private toHttpResult (result: DomainResult) : HttpResult =
    match result with
    | Quoted quote ->
        { status = 200
          body =
            { status = quote.Status
              quoteReference = quote.QuoteReference
              price = float quote.Price
              currency = quote.Currency
              expiresAt = quote.ExpiresAt
              decisions = quote.Decisions |> List.toArray
              errorCode = ""
              message = ""
              errors = [||] } }

    | Error error ->
        match error with
        | ValidationFailed errors ->
            let httpErrors =
              errors
              |> List.map (fun e ->
                   { field = e.Field
                     code = e.Code
                     message = e.Message })
              |> List.toArray

            { status = 400
              body =
                { status = ""
                  quoteReference = ""
                  price = 0.0
                  currency = ""
                  expiresAt = ""
                  decisions = [||]
                  errorCode = "VALIDATION_FAILED"
                  message = ""
                  errors = httpErrors } }

        | QuoteNotFound ->
            { status = 404
              body = simpleErrorBody "NOT_FOUND" "Quote not found" }

        | InvalidState ->
            { status = 409
              body = simpleErrorBody "INVALID_STATE" "Quote in invalid state" }

        | UpstreamUnavailable _ ->
            { status = 503
              body =
                simpleErrorBody
                  "UPSTREAM_UNAVAILABLE"
                  "Pricing service unavailable" }

  let private toDomainRequest (dto: HttpRequestDto) : RequestDto =
    { CustomerId = dto.CustomerId
      ProductCode = dto.ProductCode
      StartDate = dto.StartDate
      DateOfBirth = dto.DateOfBirth
      Risk =
        { Postcode = dto.Risk.Postcode
          VehicleValue = decimal dto.Risk.VehicleValue
          HasPreviousClaims = dto.Risk.HasPreviousClaims }
      PromoCode = dto.PromoCode
      CorrelationId = dto.CorrelationId }

  let execute (env: Env) (dto: HttpRequestDto) : Async<HttpResult> =
    async {
      let request = toDomainRequest dto

      match QuoteWorkflow.handle env request with
      | Completed result ->
          return toHttpResult result

      | NeedsPricing command ->
          let! outcome = PricingService.createCallPricingService env.MaxStartDate command
          let domainResult = QuoteWorkflow.completeWithDownstream outcome
          return toHttpResult domainResult
    }
