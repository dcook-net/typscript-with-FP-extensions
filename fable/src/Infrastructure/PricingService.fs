namespace FableSample.Infrastructure

open FableSample.Domain

module PricingService =
  let createCallPricingService (maxStartDate: DateString) : PricingCommand -> Async<DownstreamOutcome> =
    fun command ->
      async {
        do! Async.Sleep 50

        let baseQuote : QuoteResponse =
          { Status = "QUOTED"
            QuoteReference = $"FABLE-{command.CustomerId}-{command.ProductCode}"
            Price = 123.45M
            Currency = "GBP"
            ExpiresAt = maxStartDate
            Decisions = [] }

        return
          if command.ProductCode = "NOT_FOUND" then
            DownstreamNotFound
          elif command.ProductCode = "INVALID_STATE" then
            DownstreamInvalidState
          elif command.ProductCode = "TIMEOUT" then
            DownstreamTransportError "Simulated timeout"
          else
            DownstreamOk baseQuote
      }
