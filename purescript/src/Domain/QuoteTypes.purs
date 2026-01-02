module Domain.QuoteTypes
  ( DateString
  , CustomerId(..)
  , ProductCode(..)
  , CorrelationId(..)
  , QuoteReference(..)
  , StartDate(..)
  , DateOfBirth(..)
  , ExpiryDate(..)
  , PromoCode(..)
  , RequestDto
  , Risk
  , ValidationCode(..)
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

newtype CustomerId = CustomerId String
newtype ProductCode = ProductCode String
newtype CorrelationId = CorrelationId String

newtype QuoteReference = QuoteReference String

newtype StartDate = StartDate DateString
newtype DateOfBirth = DateOfBirth DateString
newtype ExpiryDate = ExpiryDate DateString

newtype PromoCode = PromoCode String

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

data ValidationCode
  = Required
  | InvalidFormat
  | OutOfRange
  | Underage
  | MustBePositive

type ValidationError =
  { field :: String
  , code :: ValidationCode
  , message :: String
  }

-- Fully validated request passed to downstream pricing

type ValidRequest =
  { customerId :: CustomerId
  , productCode :: ProductCode
  , startDate :: StartDate
  , dateOfBirth :: DateOfBirth
  , risk :: Risk
  , promoCode :: Maybe PromoCode
  , correlationId :: CorrelationId
  }

-- Downstream pricing response

type QuoteResponse =
  { status :: String
  , quoteReference :: QuoteReference
  , price :: Number
  , currency :: String
  , expiresAt :: ExpiryDate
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
  { customerId :: CustomerId
  , productCode :: ProductCode
  }

-- Pure workflow result describing the next step

data WorkflowStep
  = Completed DomainResult
  | NeedsPricing PricingCommand
