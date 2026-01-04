namespace FableSample.Infrastructure

open Fable.Core
open Fable.Core.JsInterop
open Fable.Core.JS
open FableSample.Domain

module PricingService =

  [<Global>]
  let private fetch (input: string) (init: obj) : Promise<obj> = jsNative

  let private pricingUrl = "http://localhost:8081/pricing/quote"

  let createCallPricingService (maxStartDate: DateString) : PricingCommand -> Async<DownstreamOutcome> =
    fun command ->
      async {
        let (CustomerId customerId) = command.CustomerId
        let (ProductCode productCode) = command.ProductCode

        let body =
          createObj
            [ "customerId" ==> customerId
              "productCode" ==> productCode
              "maxStartDate" ==> maxStartDate ]

        let init =
          createObj
            [ "method" ==> "POST"
              "headers" ==> createObj [ "Content-Type" ==> "application/json" ]
              "body" ==> JSON.stringify body ]

        try
          let! respObj = fetch pricingUrl init |> Async.AwaitPromise

          let ok: bool = respObj?ok
          let status: float = respObj?status

          if not ok then
            match int status with
            | 404 ->
                return DownstreamNotFound
            | 409 ->
                return DownstreamInvalidState
            | _ ->
                return
                  DownstreamTransportError
                    (sprintf "HTTP %d from pricing service" (int status))
          else
            let! text : string = respObj?text() |> Async.AwaitPromise
            let parsed = JSON.parse text

            let statusStr: string = parsed?status
            let quoteReference: string = parsed?quoteReference
            let priceNumber: float = parsed?price
            let currency: string = parsed?currency
            let expiresAt: string = parsed?expiresAt
            let decisionsArray: string array = parsed?decisions

            let quote : QuoteResponse =
              { Status = statusStr
                QuoteReference = quoteReference
                Price = decimal priceNumber
                Currency = currency
                ExpiresAt = expiresAt
                Decisions = decisionsArray |> Array.toList }

            return DownstreamOk quote
        with ex ->
          return DownstreamTransportError ex.Message
      }
