open QuoteTypes
module QWT = QuoteWorkflowTypes

module Promise = Js.Promise
type fetchResponse
type requestInit
type pricingBody
type pricingResponseJson

@val external fetchWithInit: (string, requestInit) => Promise.t<fetchResponse> = "fetch"

@send external text: (fetchResponse, unit) => Promise.t<string> = "text"
@bs.get external status: fetchResponse => int = "status"
@bs.get external ok: fetchResponse => bool = "ok"

@obj external makeRequestInit: (~method_: string=?, ~body: string=?, unit) => requestInit = ""

@obj external makePricingBody: (
  ~customerId: string,
  ~productCode: string,
  ~maxStartDate: string,
  unit,
) => pricingBody = ""

@val external stringifyAny: pricingBody => string = "JSON.stringify"
@val external parseAny: string => pricingResponseJson = "JSON.parse"

@bs.get external getStatus: pricingResponseJson => string = "status"
@bs.get external getQuoteReference: pricingResponseJson => string = "quoteReference"
@bs.get external getPrice: pricingResponseJson => float = "price"
@bs.get external getCurrency: pricingResponseJson => string = "currency"
@bs.get external getExpiresAt: pricingResponseJson => string = "expiresAt"

type pricingEnv = {
  maxStartDate: dateString,
}

let pricingUrl = "http://localhost:8081/pricing/quote"

let createCallPricingService = (
  env: pricingEnv,
  command: QWT.pricingCommand,
): Promise.t<downstreamOutcome> => {
  let CustomerId(customerId) = command.customerId
  let ProductCode(productCode) = command.productCode

  let body =
    makePricingBody(
      ~customerId,
      ~productCode,
      ~maxStartDate=env.maxStartDate,
      (),
    )

  let bodyJson = stringifyAny(body)
  let init = makeRequestInit(~method_="POST", ~body=bodyJson, ())

  fetchWithInit(pricingUrl, init)
  |> Promise.then_(response => {
       let statusCode = status(response)

       if !ok(response) {
         let outcome =
           switch statusCode {
           | 404 => DownstreamNotFound
           | 409 => DownstreamInvalidState
           | _ =>
             let msg =
               "HTTP "
               ++ Js.Int.toString(statusCode)
               ++ " from pricing service"
             DownstreamTransportError(msg)
           }

         Promise.resolve(outcome)
       } else {
         text(response, ())
         |> Promise.then_(text => {
              let parsed = parseAny(text)

              let statusStr = getStatus(parsed)
              let quoteRefStr = getQuoteReference(parsed)
              let priceNumber = getPrice(parsed)
              let currency = getCurrency(parsed)
              let expiresAtStr = getExpiresAt(parsed)

              let quote: quoteResponse = {
                status: statusStr,
                quoteReference: QuoteReference(quoteRefStr),
                price: priceNumber,
                currency: currency,
                expiresAt: ExpiryDate(expiresAtStr),
                decisions: [],
              }

              Promise.resolve(DownstreamOk(quote))
            })
       }
     })
  |> Promise.catch(_err =>
       Promise.resolve(
         DownstreamTransportError("Unexpected error when calling pricing service"),
       )
     )
}
