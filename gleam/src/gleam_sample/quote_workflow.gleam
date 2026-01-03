import gleam/int
import gleam/option.{type Option, Some, None}
import gleam/order
import gleam/string

import gleam_sample/quote_types as qt
import gleam_sample/validation as v

pub type Env {
  Env(
    today: qt.DateString,
    today_year: Int,
    max_start_date: qt.DateString,
  )
}

const promo_code_min_length = 4
const promo_code_max_length = 10
const invalid_format_code = qt.InvalidFormat
const required_code = qt.Required
const out_of_range_code = qt.OutOfRange
const underage_code = qt.Underage

fn promo_length_message() -> String {
  "Promo code must be "
  <> int.to_string(promo_code_min_length)
  <> " to "
  <> int.to_string(promo_code_max_length)
  <> " characters"
}

fn make_error(field field: String, code code: qt.ValidationCode, message message: String) -> qt.ValidationError {
  qt.ValidationError(field: field, code: code, message: message)
}

fn invalid_field(field field: String, code code: qt.ValidationCode, message message: String) -> v.Validation(a) {
  v.invalid(make_error(field: field, code: code, message: message))
}

fn validate_non_empty(field field: String, value value: String) -> v.Validation(String) {
  let trimmed = string.trim(value)

  case string.length(trimmed) {
    0 -> invalid_field(field: field, code: required_code, message: "Field is required")
    _ -> v.valid(trimmed)
  }
}

fn validate_vehicle_value(value value: Float) -> v.Validation(Float) {
  case value >. 0.0 {
    True -> v.valid(value)
    False ->
      invalid_field(
        field: "risk.vehicleValue",
        code: qt.MustBePositive,
        message: "Vehicle value must be greater than zero",
      )
  }
}

fn validate_risk(risk risk: qt.Risk) -> v.Validation(qt.Risk) {
  let v_postcode = validate_non_empty(field: "risk.postcode", value: risk.postcode)
  let v_vehicle_value = validate_vehicle_value(value: risk.vehicle_value)

  let make_risk = fn(postcode: String) {
    fn(vehicle_value: Float) {
      qt.Risk(
        postcode: postcode,
        vehicle_value: vehicle_value,
        has_previous_claims: risk.has_previous_claims,
      )
    }
  }

  v.map(v_postcode, make_risk)
  |> v.apply(v_vehicle_value)
}

fn validate_promo_code(raw_promo raw_promo: String) -> v.Validation(Option(qt.PromoCode)) {
  let trimmed = string.trim(raw_promo)
  let len = string.length(trimmed)

  case len {
    0 -> v.valid(None)
    _ ->
      case len < promo_code_min_length || len > promo_code_max_length {
        True ->
          invalid_field(
            field: "promoCode",
            code: invalid_format_code,
            message: promo_length_message(),
          )

        False -> {
          let upper = string.uppercase(trimmed)

          case upper == trimmed {
            True -> trimmed |> qt.PromoCode |> Some |> v.valid
            False ->
              invalid_field(
                field: "promoCode",
                code: invalid_format_code,
                message: "Promo code must use A-Z and 0-9 only",
              )
          }
        }
      }
  }
}

fn parse_year(field field: String, value value: String) -> v.Validation(Int) {
  case int.parse(value) {
    Ok(year) -> v.valid(year)
    Error(_) -> invalid_field(field: field, code: invalid_format_code, message: "Year must be numeric")
  }
}

fn is_digit_char(ch ch: String) -> Bool {
  case ch {
    "0" -> True
    "1" -> True
    "2" -> True
    "3" -> True
    "4" -> True
    "5" -> True
    "6" -> True
    "7" -> True
    "8" -> True
    "9" -> True
    _ -> False
  }
}

fn char_at(source source: String, index index: Int) -> String {
  string.slice(from: source, at_index: index, length: 1)
}

fn is_iso_date(value value: String) -> Bool {
  case string.length(value) {
    10 -> {
      let c0 = char_at(source: value, index: 0)
      let c1 = char_at(source: value, index: 1)
      let c2 = char_at(source: value, index: 2)
      let c3 = char_at(source: value, index: 3)
      let c4 = char_at(source: value, index: 4)
      let c5 = char_at(source: value, index: 5)
      let c6 = char_at(source: value, index: 6)
      let c7 = char_at(source: value, index: 7)
      let c8 = char_at(source: value, index: 8)
      let c9 = char_at(source: value, index: 9)

      is_digit_char(ch: c0)
        && is_digit_char(ch: c1)
        && is_digit_char(ch: c2)
        && is_digit_char(ch: c3)
        && is_digit_char(ch: c5)
        && is_digit_char(ch: c6)
        && is_digit_char(ch: c8)
        && is_digit_char(ch: c9)
        && c4 == "-"
        && c7 == "-"
    }

    _ -> False
  }
}

fn validate_date_of_birth(env env: Env, dob dob: qt.DateString) -> v.Validation(qt.DateOfBirth) {
  case is_iso_date(value: dob) {
    True -> {
      let year_str = string.slice(from: dob, at_index: 0, length: 4)
      let v_year = parse_year(field: "dateOfBirth", value: year_str)

      v.and_then(v_year, fn(year: Int) {
        let age_years = env.today_year - year

        case age_years >= 18 {
          True -> v.valid(qt.DateOfBirth(dob))
          False ->
            invalid_field(
              field: "dateOfBirth",
              code: underage_code,
              message: "Customer must be at least 18 years old",
            )
        }
      })
    }

    False ->
      invalid_field(
        field: "dateOfBirth",
        code: invalid_format_code,
        message: "Date of birth must be YYYY-MM-DD",
      )
  }
}

fn is_on_or_after(a a: qt.DateString, b b: qt.DateString) -> Bool {
  case string.compare(a, b) {
    order.Lt -> False
    order.Eq -> True
    order.Gt -> True
  }
}

fn is_on_or_before(a a: qt.DateString, b b: qt.DateString) -> Bool {
  case string.compare(a, b) {
    order.Gt -> False
    order.Eq -> True
    order.Lt -> True
  }
}

fn validate_start_date(env env: Env, start_date start_date: qt.DateString) -> v.Validation(qt.StartDate) {
  case is_iso_date(value: start_date) {
    True -> {
      case is_on_or_after(a: start_date, b: env.today) {
        False ->
          invalid_field(
            field: "startDate",
            code: out_of_range_code,
            message: "Start date cannot be in the past",
          )

        True ->
          case is_on_or_before(a: start_date, b: env.max_start_date) {
            False ->
              invalid_field(
                field: "startDate",
                code: out_of_range_code,
                message: "Start date cannot be more than 30 days in the future",
              )

            True -> v.valid(qt.StartDate(start_date))
          }
      }
    }

    False ->
      invalid_field(
        field: "startDate",
        code: invalid_format_code,
        message: "Start date must be YYYY-MM-DD",
      )
  }
}

fn validate_correlation_id(value value: String) -> v.Validation(String) {
  let trimmed = string.trim(value)

  case string.length(trimmed) {
    0 ->
      invalid_field(
        field: "correlationId",
        code: required_code,
        message: "Correlation ID is required",
      )

    _ -> v.valid(trimmed)
  }
}

pub fn parse_request(env env: Env, dto dto: qt.RequestDto) -> v.Validation(qt.ValidRequest) {
  let v_customer_id = validate_non_empty(field: "customerId", value: dto.customer_id)
    |> v.map(qt.CustomerId)
  let v_product_code = validate_non_empty(field: "productCode", value: dto.product_code)
    |> v.map(qt.ProductCode)
  let v_start_date = validate_start_date(env: env, start_date: dto.start_date)
  let v_dob = validate_date_of_birth(env: env, dob: dto.date_of_birth)
  let v_risk = validate_risk(risk: dto.risk)
  let v_promo = validate_promo_code(raw_promo: dto.promo_code)
  let v_correlation_id = validate_correlation_id(value: dto.correlation_id)
    |> v.map(qt.CorrelationId)

  let make_valid_request = fn(customer_id: qt.CustomerId) {
    fn(product_code: qt.ProductCode) {
      fn(start_date: qt.StartDate) {
        fn(date_of_birth: qt.DateOfBirth) {
          fn(risk: qt.Risk) {
            fn(promo_code: Option(qt.PromoCode)) {
              fn(correlation_id: qt.CorrelationId) {
                qt.ValidRequest(
                  customer_id: customer_id,
                  product_code: product_code,
                  start_date: start_date,
                  date_of_birth: date_of_birth,
                  risk: risk,
                  promo_code: promo_code,
                  correlation_id: correlation_id,
                )
              }
            }
          }
        }
      }
    }
  }

  v.map(v_customer_id, make_valid_request)
  |> v.apply(v_product_code)
  |> v.apply(v_start_date)
  |> v.apply(v_dob)
  |> v.apply(v_risk)
  |> v.apply(v_promo)
  |> v.apply(v_correlation_id)
}

fn map_downstream(outcome outcome: qt.DownstreamOutcome) -> qt.DomainResult {
  case outcome {
    qt.DownstreamOk(quote) -> qt.Quoted(quote)
    qt.DownstreamNotFound -> qt.Error(qt.NotFound)
    qt.DownstreamInvalidState -> qt.Error(qt.InvalidState)
    qt.DownstreamTransportError(_) -> qt.Error(qt.UpstreamUnavailable)
  }
}

pub fn complete_with_downstream(outcome outcome: qt.DownstreamOutcome) -> qt.DomainResult {
  map_downstream(outcome: outcome)
}

pub fn handle(env env: Env, dto dto: qt.RequestDto) -> qt.WorkflowStep {
  case parse_request(env: env, dto: dto) {
    v.Valid(valid_request) -> {
      let command = qt.PricingCommand(
        customer_id: valid_request.customer_id,
        product_code: valid_request.product_code,
      )

      qt.NeedsPricing(command)
    }

    v.Invalid(errors) ->
      qt.Error(qt.ValidationFailed(errors))
      |> qt.Completed
  }
}
