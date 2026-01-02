module Domain.Validation
  ( Validation(..)
  , ValidationResult
  , valid
  , invalid
  , map
  , apply
  , andThen
  , ignoreValue
  ) where

import Prelude

import Data.Array as Array
import Domain.QuoteTypes (ValidationError)

-- Validation that accumulates all errors instead of failing fast

data Validation a
  = Valid a
  | Invalid (Array ValidationError)

-- Alias for readability in signatures

type ValidationResult a = Validation a

valid :: forall a. a -> Validation a
valid = Valid

invalid :: forall a. ValidationError -> Validation a
invalid e = Invalid [ e ]

map :: forall a b. (a -> b) -> Validation a -> Validation b
map f v = case v of
  Valid x -> Valid (f x)
  Invalid es -> Invalid es

apply :: forall a b. Validation (a -> b) -> Validation a -> Validation b
apply vf vx = case vf, vx of
  Valid f, Valid x -> Valid (f x)
  Invalid e1, Valid _ -> Invalid e1
  Valid _, Invalid e2 -> Invalid e2
  Invalid e1, Invalid e2 -> Invalid (Array.concat [ e1, e2 ])

andThen :: forall a b. (a -> Validation b) -> Validation a -> Validation b
andThen f v = case v of
  Valid x -> f x
  Invalid es -> Invalid es

ignoreValue :: forall a. Validation a -> Validation Unit
ignoreValue = map (const unit)
