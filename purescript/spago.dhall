{ name = "purescript-sample"
, dependencies =
  [ "aff"
  , "argonaut-core"
  , "effect"
  , "foreign-object"
  , "integers"
  , "maybe"
  , "either"
  , "prelude"
  , "strings"
  , "tuples"
  , "validation"
  ]
, packages = ./packages.dhall
, sources = [ "src/**/*.purs" ]
}
