module Infrastructure.PricingService
  ( PricingEnv
  , createCallPricingService
  ) where

import Prelude

import Effect.Aff (Aff, catchError)
import Effect.Exception (message)
import Affjax (printError)
import Affjax.Node as AX
import Affjax.RequestBody as RequestBody
import Affjax.ResponseFormat as ResponseFormat
import Affjax.StatusCode (StatusCode(..))
import Data.Argonaut.Core (Json)
import Data.Argonaut.Core as Json
import Data.Traversable (traverse)
import Data.Tuple (Tuple(..))
import Foreign.Object as Object
import Domain.QuoteTypes
  ( DateString
  , DownstreamOutcome(..)
  , PricingCommand
  , QuoteResponse
  , QuoteReference(..)
  , ExpiryDate(..)
  , CustomerId(..)
  , ProductCode(..)
  )
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))

type PricingEnv =
  { maxStartDate :: DateString
  }

pricingUrl :: String
pricingUrl = "http://localhost:8081/pricing/quote"

decodeQuoteResponse :: Json -> Either String QuoteResponse
decodeQuoteResponse json =
  case Json.toObject json of
    Nothing ->
      Left "Expected JSON object in pricing response"

    Just obj ->
      let
        getString :: String -> Either String String
        getString field =
          case Object.lookup field obj >>= Json.toString of
            Just value -> Right value
            Nothing ->
              Left ("Missing or invalid string field '" <> field <> "' in pricing response")

        getNumber :: String -> Either String Number
        getNumber field =
          case Object.lookup field obj >>= Json.toNumber of
            Just value -> Right value
            Nothing ->
              Left ("Missing or invalid number field '" <> field <> "' in pricing response")

        getStringArray :: String -> Either String (Array String)
        getStringArray field =
          case Object.lookup field obj >>= Json.toArray of
            Just arr ->
              case traverse Json.toString arr of
                Just xs -> Right xs
                Nothing ->
                  Left ("Invalid string array field '" <> field <> "' in pricing response")
            Nothing ->
              Left ("Missing or invalid array field '" <> field <> "' in pricing response")
      in do
        status <- getString "status"
        quoteRefStr <- getString "quoteReference"
        price <- getNumber "price"
        currency <- getString "currency"
        expiresAtStr <- getString "expiresAt"
        decisions <- getStringArray "decisions"

        pure
          { status
          , quoteReference: QuoteReference quoteRefStr
          , price
          , currency
          , expiresAt: ExpiryDate expiresAtStr
          , decisions
          }

createCallPricingService
  :: PricingEnv
  -> PricingCommand
  -> Aff DownstreamOutcome
createCallPricingService env command =
  let
    CustomerId customerId = command.customerId
    ProductCode productCode = command.productCode

    requestJson :: Json
    requestJson =
      Json.fromObject
        (Object.fromFoldable
          [ Tuple "customerId" (Json.fromString customerId)
          , Tuple "productCode" (Json.fromString productCode)
          , Tuple "maxStartDate" (Json.fromString env.maxStartDate)
          ]
        )

    body = RequestBody.json requestJson
  in
    (do
      result <- AX.post ResponseFormat.json pricingUrl (Just body)

      case result of
          Left err ->
            pure (DownstreamTransportError (printError err))
    
          Right response ->
            case response.status of
              StatusCode 404 ->
                pure DownstreamNotFound
    
              StatusCode 409 ->
                pure DownstreamInvalidState
    
              StatusCode 200 ->
                case decodeQuoteResponse response.body of
                  Left errMsg ->
                    pure (DownstreamTransportError errMsg)
                  Right quote ->
                    pure (DownstreamOk quote)
    
              StatusCode code ->
                pure (DownstreamTransportError ("HTTP " <> show code <> " from pricing service"))
    ) `catchError` \err ->
      pure (DownstreamTransportError (message err))
