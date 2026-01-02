namespace FableSample.Domain

open System

open FsToolkit.ErrorHandling

// Local alias for the validation type used throughout the domain.
// This matches FsToolkit.ErrorHandling.Validation<'ok,'error> structurally
// (Result<'ok, 'error list>) but keeps the type concise at call sites.
type Validation<'a> = Result<'a, ValidationError list>

[<RequireQualifiedAccess>]
module Validation =

  let valid (value: 'a) : Validation<'a> =
    Ok value

  let invalid (error: ValidationError) : Validation<'a> =
    Result.Error [ error ]

  let map (f: 'a -> 'b) (validation: Validation<'a>) : Validation<'b> =
    FsToolkit.ErrorHandling.Validation.map f validation

  let apply (fVal: Validation<'a -> 'b>) (xVal: Validation<'a>) : Validation<'b> =
    FsToolkit.ErrorHandling.Validation.apply fVal xVal

  let andThen (f: 'a -> Validation<'b>) (validation: Validation<'a>) : Validation<'b> =
    match validation with
    | Ok x -> f x
    | Result.Error errors -> Result.Error errors

  let fromBool (error: ValidationError) (value: bool) : Validation<unit> =
    if value then
      Ok ()
    else
      invalid error

  // Re-export the FsToolkit.ErrorHandling validation computation expression
  let validation = ValidationCE.validation
