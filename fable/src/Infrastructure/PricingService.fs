namespace FableSample.Infrastructure

open Fable.Core
open Fable.Core.JsInterop
open Fable.Core.JS
open FableSample.Domain

module PricingService =

  [<Global>]
  let private fetch (input: string) (init: obj) : JS.Promise<obj> = jsNative

  let private pricingUrl = "http://localhost:8081/pricing/quote"

  let createCallPricingService (maxStartDate: DateString) : PricingCommand -> Async<DownstreamOutcome> =
    fun command ->
      async {
        let (CustomerId customerId) = command.CustomerId
        let (ProductCode productCode) = command.ProductCode

        let body =
          {| customerId = customerId
             productCode = productCode
             maxStartDate = maxStartDate |}

        let bodyJson = JSON.stringify body

        try
          let init =
            {| method = "POST"
               headers = {| ``Content-Type`` = "application/json" |}
               body = bodyJson |}

          let! response =
            fetch pricingUrl (box init)
            |> Async.AwaitPromise

          let statusCode: int = response?status
          let ok: bool = response?ok

          if not ok then
            match statusCode with
            | 404 ->
                return DownstreamNotFound
            | 409 ->
                return DownstreamInvalidState
            | _ ->
                return
                  DownstreamTransportError
                    (sprintf "HTTP %d from pricing service" statusCode)
          else
            let textPromise: JS.Promise<string> = response?text()
            let! text = textPromise |> Async.AwaitPromise
            let parsedResponse = JSON.parse text

            let statusStr: string = parsedResponse?status
            let quoteReference: string = parsedResponse?quoteReference
            let priceNumber: float = parsedResponse?price
            let currency: string = parsedResponse?currency
            let expiresAt: string = parsedResponse?expiresAt
            let decisionsArray: string array = parsedResponse?decisions

            let quote : QuoteResponse =
              { Status = statusStr
                QuoteReference = quoteReference
                Price = decimal priceNumber
                Currency = currency
                ExpiresAt = expiresAt
                Decisions = decisionsArray |> List.ofArray }

            return DownstreamOk quote
        with ex ->
          return DownstreamTransportError ex.Message
      }
