namespace FableSample.Infrastructure

open FableSample.Domain

module PricingService =
  let createCallPricingService (maxStartDate: DateString) : PricingCommand -> Async<DownstreamOutcome> =
    fun command ->
      async {
        do! Async.Sleep 50

        let (CustomerId customerId) = command.CustomerId
        let (ProductCode productCode) = command.ProductCode

        let baseQuote : QuoteResponse =
          { Status = "QUOTED"
            QuoteReference = $"FABLE-{customerId}-{productCode}"
            Price = 123.45M
            Currency = "GBP"
            ExpiresAt = maxStartDate
            Decisions = [] }

        return
          if productCode = "NOT_FOUND" then
            DownstreamNotFound
          elif productCode = "INVALID_STATE" then
            DownstreamInvalidState
          elif productCode = "TIMEOUT" then
            DownstreamTransportError "Simulated timeout"
          else
            DownstreamOk baseQuote
      }
