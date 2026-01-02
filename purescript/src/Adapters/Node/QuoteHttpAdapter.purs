module Adapters.Node.QuoteHttpAdapter
  ( HttpResult
  , toHttpResult
  , execute
  ) where

import Prelude

import Effect.Aff (Aff)
import Data.Argonaut.Core (Json)
import Data.Argonaut.Core as Json
import Data.Tuple (Tuple(..))
import Foreign.Object as Object
import Domain.QuoteTypes
  ( DomainError(..)
  , DomainResult(..)
  , DownstreamOutcome
  , PricingCommand
  , RequestDto
  , QuoteResponse
  , ValidationError
  , ValidationCode(..)
  , QuoteReference(..)
  , ExpiryDate(..)
  , WorkflowStep(..)
  )
import Domain.QuoteWorkflow (Env, handle, completeWithDownstream)
import Infrastructure.PricingService as Pricing

-- Simple HTTP result type mirroring the ReScript adapter

type HttpResult =
  { status :: Int
  , body :: Json
  }

validationCodeToString :: ValidationCode -> String
validationCodeToString vc = case vc of
  Required -> "REQUIRED"
  InvalidFormat -> "INVALID_FORMAT"
  OutOfRange -> "OUT_OF_RANGE"
  Underage -> "UNDERAGE"
  MustBePositive -> "MUST_BE_POSITIVE"

encodeValidationError :: ValidationError -> Json
encodeValidationError e =
  Json.fromObject
    (Object.fromFoldable
      [ Tuple "field" (Json.fromString e.field)
      , Tuple "code" (Json.fromString (validationCodeToString e.code))
      , Tuple "message" (Json.fromString e.message)
      ])

encodeQuoteResponse :: QuoteResponse -> Json
encodeQuoteResponse q =
  let
    QuoteReference quoteRef = q.quoteReference
    ExpiryDate expiresAt = q.expiresAt
  in
    Json.fromObject
      (Object.fromFoldable
        [ Tuple "status" (Json.fromString q.status)
        , Tuple "quoteReference" (Json.fromString quoteRef)
        , Tuple "price" (Json.fromNumber q.price)
        , Tuple "currency" (Json.fromString q.currency)
        , Tuple "expiresAt" (Json.fromString expiresAt)
        , Tuple "decisions" (Json.fromArray (map Json.fromString q.decisions))
        ])

encodeDomainError :: DomainError -> { status :: Int, body :: Json }
encodeDomainError err = case err of
  ValidationFailed errors ->
    { status: 400
    , body:
        Json.fromObject
          (Object.fromFoldable
            [ Tuple "errors" (Json.fromArray (map encodeValidationError errors))
            ])
    }
  NotFound ->
    { status: 404
    , body:
        Json.fromObject
          (Object.fromFoldable
            [ Tuple "error" (Json.fromString "NOT_FOUND") ])
    }
  InvalidState ->
    { status: 409
    , body:
        Json.fromObject
          (Object.fromFoldable
            [ Tuple "error" (Json.fromString "INVALID_STATE") ])
    }
  UpstreamUnavailable ->
    { status: 503
    , body:
        Json.fromObject
          (Object.fromFoldable
            [ Tuple "error" (Json.fromString "UPSTREAM_UNAVAILABLE") ])
    }

-- Map domainResult to HTTP status/body

toHttpResult :: DomainResult -> HttpResult
toHttpResult dr = case dr of
  Quoted quote ->
    { status: 200
    , body: encodeQuoteResponse quote
    }
  Error err -> encodeDomainError err

execute :: Env -> RequestDto -> Aff HttpResult
execute env dto =
  case handle env dto of
    Completed result ->
      pure (toHttpResult result)

    NeedsPricing command -> do
      let
        pricingEnv :: Pricing.PricingEnv
        pricingEnv = { maxStartDate: env.maxStartDate }

      outcome :: DownstreamOutcome <- Pricing.createCallPricingService pricingEnv command
      let domainResult = completeWithDownstream outcome
      pure (toHttpResult domainResult)
