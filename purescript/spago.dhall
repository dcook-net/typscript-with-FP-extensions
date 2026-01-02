{ name = "purescript-sample"
, dependencies =
  [ "aff"
  , "argonaut-core"
  , "arrays"
  , "effect"
  , "foreign-object"
  , "integers"
  , "maybe"
  , "prelude"
  , "strings"
  , "tuples"
  ]
, packages = ./packages.dhall
, sources = [ "src/**/*.purs" ]
}
