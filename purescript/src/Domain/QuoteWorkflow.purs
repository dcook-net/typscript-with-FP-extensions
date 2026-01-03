module Domain.QuoteWorkflow
  ( Env
  , parseRequest
  , handle
  , completeWithDownstream
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String as String
import Data.String.CodeUnits as CodeUnits
import Data.Validation.Semigroup as V
import Domain.QuoteTypes
  ( DateString
  , CustomerId(..)
  , ProductCode(..)
  , CorrelationId(..)
  , StartDate(..)
  , DateOfBirth(..)
  , PromoCode(..)
  , DomainError(..)
  , DomainResult(..)
  , DownstreamOutcome(..)
  , PricingCommand
  , RequestDto
  , Risk
  , ValidRequest
  , ValidationError
  , ValidationCode(..)
  , QuoteResponse
  , WorkflowStep(..)
  )
import Domain.Validation
  ( Validation
  , ValidationResult
  , valid
  , invalid
  , andThen
  )

-- Environment provided by the Node shell

type Env =
  { today :: DateString
  , todayYear :: Int
  , maxStartDate :: DateString
  }

invalidFormatCode :: ValidationCode
invalidFormatCode = InvalidFormat

requiredCode :: ValidationCode
requiredCode = Required

outOfRangeCode :: ValidationCode
outOfRangeCode = OutOfRange

underageCode :: ValidationCode
underageCode = Underage

promoCodeMinLength :: Int
promoCodeMinLength = 4

promoCodeMaxLength :: Int
promoCodeMaxLength = 10

promoLengthMessage :: String
promoLengthMessage =
  "Promo code must be "
    <> show promoCodeMinLength
    <> " to "
    <> show promoCodeMaxLength
    <> " characters"

makeError :: String -> ValidationCode -> String -> ValidationError
makeError field code message =
  { field, code, message }

invalidField :: forall a. String -> ValidationCode -> String -> Validation a
invalidField field code message = invalid (makeError field code message)

validateNonEmpty :: String -> String -> Validation String
validateNonEmpty field value =
  case String.trim value of
    "" -> invalidField field requiredCode "Field is required"
    trimmed -> valid trimmed

validateVehicleValue :: Number -> Validation Number
validateVehicleValue value =
  if value > 0.0 then
    valid value
  else
    invalidField "risk.vehicleValue" MustBePositive "Vehicle value must be greater than zero"

validateRisk :: Risk -> Validation Risk
validateRisk risk =
  let
    vPostcode = validateNonEmpty "risk.postcode" risk.postcode
    vVehicleValue = validateVehicleValue risk.vehicleValue
  in
    valid (\postcode vehicleValue -> risk { postcode = postcode, vehicleValue = vehicleValue })
      <*> vPostcode
      <*> vVehicleValue

parseYear :: String -> String -> Validation Int
parseYear field value =
  case Int.fromString value of
    Just year -> valid year
    Nothing -> invalidField field invalidFormatCode "Year must be numeric"

isIsoDate :: String -> Boolean
isIsoDate s =
  let
    charAt i = CodeUnits.charAt i s
    isDigitChar c = c >= '0' && c <= '9'
    isDigitAt i =
      case charAt i of
        Just c -> isDigitChar c
        Nothing -> false
    charIs ch i =
      case charAt i of
        Just c -> c == ch
        Nothing -> false
  in
    String.length s == 10
      && isDigitAt 0
      && isDigitAt 1
      && isDigitAt 2
      && isDigitAt 3
      && isDigitAt 5
      && isDigitAt 6
      && isDigitAt 8
      && isDigitAt 9
      && charIs '-' 4
      && charIs '-' 7

validateDateOfBirth :: Env -> DateString -> Validation DateOfBirth
validateDateOfBirth env dob =
  if not (isIsoDate dob) then
    invalidField "dateOfBirth" invalidFormatCode "Date of birth must be YYYY-MM-DD"
  else
    let
      yearStr = String.take 4 dob
    in
      andThen (\year ->
        let ageYears = env.todayYear - year in
        if ageYears >= 18 then
          valid (DateOfBirth dob)
        else
          invalidField "dateOfBirth" underageCode "Customer must be at least 18 years old"
      ) (parseYear "dateOfBirth" yearStr)

isOnOrAfter :: DateString -> DateString -> Boolean
isOnOrAfter a b = a >= b

isOnOrBefore :: DateString -> DateString -> Boolean
isOnOrBefore a b = a <= b

validateStartDate :: Env -> DateString -> Validation StartDate
validateStartDate env startDate =
  if not (isIsoDate startDate) then
    invalidField "startDate" invalidFormatCode "Start date must be YYYY-MM-DD"
  else if not (isOnOrAfter startDate env.today) then
    invalidField "startDate" outOfRangeCode "Start date cannot be in the past"
  else if not (isOnOrBefore startDate env.maxStartDate) then
    invalidField "startDate" outOfRangeCode "Start date cannot be more than 30 days in the future"
  else
    valid (StartDate startDate)

validateCorrelationId :: String -> Validation String
validateCorrelationId value =
  let trimmed = String.trim value in
  if String.length trimmed == 0 then
    invalidField "correlationId" requiredCode "Correlation ID is required"
  else
    valid trimmed

validatePromoCode :: Maybe String -> Validation (Maybe PromoCode)
validatePromoCode promo =
  case promo of
    Nothing -> valid Nothing
    Just code ->
      let
        trimmed = String.trim code
        len = String.length trimmed
      in if len == 0 then
        valid Nothing
      else if len < promoCodeMinLength || len > promoCodeMaxLength then
        invalidField "promoCode" invalidFormatCode promoLengthMessage
      else
        let upper = String.toUpper trimmed in
        if upper == trimmed then
          valid (Just (PromoCode trimmed))
        else
          invalidField "promoCode" invalidFormatCode "Promo code must use A-Z and 0-9 only"

createValidRequest
  :: CustomerId
  -> ProductCode
  -> StartDate
  -> DateOfBirth
  -> Risk
  -> Maybe PromoCode
  -> CorrelationId
  -> ValidRequest
createValidRequest customerId productCode startDate dateOfBirth risk promoCode correlationId =
  { customerId
  , productCode
  , startDate
  , dateOfBirth
  , risk
  , promoCode
  , correlationId
  }

parseRequest :: Env -> RequestDto -> ValidationResult ValidRequest
parseRequest env dto =
  let
    vCustomerId = CustomerId <$> validateNonEmpty "customerId" dto.customerId
    vProductCode = ProductCode <$> validateNonEmpty "productCode" dto.productCode
    vStartDate = validateStartDate env dto.startDate
    vDob = validateDateOfBirth env dto.dateOfBirth
    vRisk = validateRisk dto.risk
    vPromo = validatePromoCode dto.promoCode
    vCorrelationId = CorrelationId <$> validateCorrelationId dto.correlationId
  in
    valid createValidRequest
      <*> vCustomerId
      <*> vProductCode
      <*> vStartDate
      <*> vDob
      <*> vRisk
      <*> vPromo
      <*> vCorrelationId

mapDownstreamOutcome :: DownstreamOutcome -> DomainResult
mapDownstreamOutcome outcome = case outcome of
  DownstreamOk quote -> Quoted quote
  DownstreamNotFound -> Error NotFound
  DownstreamInvalidState -> Error InvalidState
  DownstreamTransportError _ -> Error UpstreamUnavailable

completeWithDownstream :: DownstreamOutcome -> DomainResult
completeWithDownstream = mapDownstreamOutcome

handle :: Env -> RequestDto -> WorkflowStep
handle env dto =
  case V.toEither (parseRequest env dto) of
    Right validRequest ->
      let
        command :: PricingCommand
        command =
          { customerId: validRequest.customerId
          , productCode: validRequest.productCode
          }
      in NeedsPricing command
    Left errors ->
      errors
        # ValidationFailed
        # Error
        # Completed
