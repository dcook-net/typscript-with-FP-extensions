module Domain.Validation
  ( Validation
  , ValidationResult
  , valid
  , invalid
  , map
  , apply
  , andThen
  , ignoreValue
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Validation.Semigroup as V
import Domain.QuoteTypes (ValidationError)

-- Validation that accumulates all errors instead of failing fast,
-- backed by purescript-validation's V type.

type Validation a = V.V (Array ValidationError) a

type ValidationResult a = Validation a

valid :: forall a. a -> Validation a
valid = pure

invalid :: forall a. ValidationError -> Validation a
invalid e = V.invalid [ e ]

map :: forall a b. (a -> b) -> Validation a -> Validation b
map f v = f <$> v

apply :: forall a b. Validation (a -> b) -> Validation a -> Validation b
apply = (<*>)

andThen :: forall a b. (a -> Validation b) -> Validation a -> Validation b
andThen f v =
  case V.toEither v of
    Left errs -> V.invalid errs
    Right x -> f x

ignoreValue :: forall a. Validation a -> Validation Unit
ignoreValue = map (const unit)
