open QuoteTypes
open Belt

type validation<'a> =
  | Valid('a)
  | Invalid(list<validationError>)

let valid = value => Valid(value)

let invalid = error => Invalid(list{error})

let map = (f, v) =>
  switch v {
  | Valid(x) => Valid(f(x))
  | Invalid(errors) => Invalid(errors)
  }

let apply = (vf, vx) =>
  switch (vf, vx) {
  | (Valid(f), Valid(x)) => Valid(f(x))
  | (Invalid(e1), Valid(_)) => Invalid(e1)
  | (Valid(_), Invalid(e2)) => Invalid(e2)
  | (Invalid(e1), Invalid(e2)) => Invalid(List.concat(e1, e2))
  }

let map2 = (f, v1, v2) => apply(map(f, v1), v2)

let andThen = (f, v) =>
  switch v {
  | Valid(x) => f(x)
  | Invalid(errors) => Invalid(errors)
  }

let andMap = (vx, vf) => apply(vf, vx)

let fromResult = res =>
  switch res {
  | Result.Ok(x) => Valid(x)
  | Result.Error(error) => Invalid(list{error})
  }

let toResult = v =>
  switch v {
  | Valid(x) => Result.Ok(x)
  | Invalid(errors) => Result.Error(errors)
  }

let ignoreValue = v => map(_ => (), v)