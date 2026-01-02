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
    baseQuote :: QuoteResponse
    baseQuote =
      { status: "QUOTED"
      , quoteReference: "PURESCRIPT-" <> command.customerId <> "-" <> command.productCode
      , price: 123.45
      , currency: "GBP"
      , expiresAt: env.maxStartDate
      , decisions: []
      }

  pure case command.productCode of
    "NOT_FOUND" -> DownstreamNotFound
    "INVALID_STATE" -> DownstreamInvalidState
    "TIMEOUT" -> DownstreamTransportError "Simulated timeout"
    _ -> DownstreamOk baseQuote
