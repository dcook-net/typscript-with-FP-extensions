import gleam/list
import gleam_sample/quote_types.{type ValidationError}

pub type Validation(a) {
  Valid(a)
  Invalid(List(ValidationError))
}

pub fn valid(value: a) -> Validation(a) {
  Valid(value)
}

pub fn invalid(error: ValidationError) -> Validation(a) {
  Invalid([error])
}

pub fn map(v: Validation(a), f: fn(a) -> b) -> Validation(b) {
  case v {
    Valid(x) -> Valid(f(x))
    Invalid(errors) -> Invalid(errors)
  }
}

pub fn apply(vf: Validation(fn(a) -> b), vx: Validation(a)) -> Validation(b) {
  case vf, vx {
    Valid(f), Valid(x) -> Valid(f(x))
    Invalid(e1), Valid(_) -> Invalid(e1)
    Valid(_), Invalid(e2) -> Invalid(e2)
    Invalid(e1), Invalid(e2) -> Invalid(list.append(e1, e2))
  }
}

pub fn and_then(v: Validation(a), f: fn(a) -> Validation(b)) -> Validation(b) {
  case v {
    Valid(x) -> f(x)
    Invalid(errors) -> Invalid(errors)
  }
}

pub fn and_map(vx: Validation(a), vf: Validation(fn(a) -> b)) -> Validation(b) {
  apply(vf, vx)
}

pub fn map2(v1: Validation(a), v2: Validation(b), f: fn(a, b) -> c) -> Validation(c) {
  apply(map(v1, fn(x) { fn(y) { f(x, y) } }), v2)
}

pub fn from_result(res: Result(a, ValidationError)) -> Validation(a) {
  case res {
    Ok(x) -> Valid(x)
    Error(error) -> Invalid([error])
  }
}

pub fn to_result(v: Validation(a)) -> Result(a, List(ValidationError)) {
  case v {
    Valid(x) -> Ok(x)
    Invalid(errors) -> Error(errors)
  }
}

pub fn ignore_value(v: Validation(a)) -> Validation(Nil) {
  map(v, fn(_) { Nil })
}
