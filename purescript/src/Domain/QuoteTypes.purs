module Domain.QuoteTypes
  ( DateString
  , RequestDto
  , Risk
  , ValidationError
  , ValidRequest
  , QuoteResponse
  , DownstreamOutcome(..)
  , DomainError(..)
  , DomainResult(..)
  , PricingCommand
  , WorkflowStep(..)
  ) where

import Prelude
import Data.Maybe (Maybe)

-- Simple alias to document intent

type DateString = String

-- Incoming request DTO from the HTTP layer

type RequestDto =
  { customerId :: String
  , productCode :: String
  , startDate :: DateString
  , dateOfBirth :: DateString
  , risk :: Risk
  , promoCode :: Maybe String
  , correlationId :: String
  }

-- Risk details for the quote

type Risk =
  { postcode :: String
  , vehicleValue :: Number
  , hasPreviousClaims :: Boolean
  }

-- Single field-level validation error

type ValidationError =
  { field :: String
  , code :: String
  , message :: String
  }

-- Fully validated request passed to downstream pricing

type ValidRequest =
  { customerId :: String
  , productCode :: String
  , startDate :: DateString
  , dateOfBirth :: DateString
  , risk :: Risk
  , promoCode :: Maybe String
  , correlationId :: String
  }

-- Downstream pricing response

type QuoteResponse =
  { status :: String
  , quoteReference :: String
  , price :: Number
  , currency :: String
  , expiresAt :: DateString
  , decisions :: Array String
  }

-- Outcome of calling the downstream pricing service

data DownstreamOutcome
  = DownstreamOk QuoteResponse
  | DownstreamNotFound
  | DownstreamInvalidState
  | DownstreamTransportError String

-- Domain-level error exposed to the HTTP layer

data DomainError
  = ValidationFailed (Array ValidationError)
  | NotFound
  | InvalidState
  | UpstreamUnavailable

-- Top-level result of the quote workflow

data DomainResult
  = Quoted QuoteResponse
  | Error DomainError

-- Command passed to the pricing service

type PricingCommand =
  { customerId :: String
  , productCode :: String
  }

-- Pure workflow result describing the next step

data WorkflowStep
  = Completed DomainResult
  | NeedsPricing PricingCommand
