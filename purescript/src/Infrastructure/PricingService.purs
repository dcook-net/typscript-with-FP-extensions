module Infrastructure.PricingService
  ( PricingEnv
  , createCallPricingService
  ) where

import Prelude

import Effect.Aff (Aff)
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

type PricingEnv =
  { maxStartDate :: DateString
  }

createCallPricingService
  :: PricingEnv
  -> PricingCommand
  -> Aff DownstreamOutcome
createCallPricingService env command = do
  let
    CustomerId customerId = command.customerId
    ProductCode productCode = command.productCode

    baseQuote :: QuoteResponse
    baseQuote =
      { status: "QUOTED"
      , quoteReference: QuoteReference ("PURESCRIPT-" <> customerId <> "-" <> productCode)
      , price: 123.45
      , currency: "GBP"
      , expiresAt: ExpiryDate env.maxStartDate
      , decisions: []
      }

  pure case productCode of
    "NOT_FOUND" -> DownstreamNotFound
    "INVALID_STATE" -> DownstreamInvalidState
    "TIMEOUT" -> DownstreamTransportError "Simulated timeout"
    _ -> DownstreamOk baseQuote
