import gleam/list
import gleam/javascript/promise

import gleam_sample/quote_types as qt
import gleam_sample/quote_workflow as qw
import gleam_sample/quote_pricing

pub type DecisionBody {
  DecisionBody(
    code: String,
    message: String,
  )
}

pub type ValidationErrorBody {
  ValidationErrorBody(
    field: String,
    code: String,
    message: String,
  )
}

pub type HttpBody {
  HttpBody(
    // Quote fields
    status: String,
    quote_reference: String,
    price: Float,
    currency: String,
    expires_at: String,
    decisions: List(DecisionBody),
    // Error fields
    error_code: String,
    message: String,
    errors: List(ValidationErrorBody),
  )
}

pub type HttpResult {
  HttpResult(
    status: Int,
    body: HttpBody,
  )
}

fn decision_to_body(decision decision: qt.Decision) -> DecisionBody {
  DecisionBody(code: decision.code, message: decision.message)
}

fn decisions_to_body(decisions decisions: List(qt.Decision)) -> List(DecisionBody) {
  list.map(decisions, decision_to_body)
}

fn validation_code_to_string(code code: qt.ValidationCode) -> String {
  case code {
    qt.Required -> "REQUIRED"
    qt.InvalidFormat -> "INVALID_FORMAT"
    qt.OutOfRange -> "OUT_OF_RANGE"
    qt.Underage -> "UNDERAGE"
    qt.MustBePositive -> "MUST_BE_POSITIVE"
  }
}

fn validation_error_to_body(error error: qt.ValidationError) -> ValidationErrorBody {
  ValidationErrorBody(
    field: error.field,
    code: validation_code_to_string(code: error.code),
    message: error.message,
  )
}

fn validation_errors_to_body(errors errors: List(qt.ValidationError)) -> List(ValidationErrorBody) {
  list.map(errors, validation_error_to_body)
}

fn quote_to_body(quote quote: qt.QuoteResponse) -> HttpBody {
  HttpBody(
    status: quote.status,
    quote_reference: quote.quote_reference.value,
    price: quote.price,
    currency: quote.currency,
    expires_at: quote.expires_at.value,
    decisions: decisions_to_body(decisions: quote.decisions),
    error_code: "",
    message: "",
    errors: [],
  )
}

fn validation_failed_body(errors errors: List(qt.ValidationError)) -> HttpBody {
  HttpBody(
    status: "",
    quote_reference: "",
    price: 0.0,
    currency: "",
    expires_at: "",
    decisions: [],
    error_code: "VALIDATION_FAILED",
    message: "",
    errors: validation_errors_to_body(errors: errors),
  )
}

fn simple_error_body(error_code error_code: String, message message: String) -> HttpBody {
  HttpBody(
    status: "",
    quote_reference: "",
    price: 0.0,
    currency: "",
    expires_at: "",
    decisions: [],
    error_code: error_code,
    message: message,
    errors: [],
  )
}

pub fn to_http_result(result result: qt.DomainResult) -> HttpResult {
  case result {
    qt.Quoted(quote) ->
      HttpResult(status: 200, body: quote_to_body(quote: quote))

    qt.Error(qt.ValidationFailed(errors)) ->
      HttpResult(status: 400, body: validation_failed_body(errors: errors))

    qt.Error(qt.NotFound) ->
      HttpResult(
        status: 404,
        body: simple_error_body(
          error_code: "NOT_FOUND",
          message: "Quote not found",
        ),
      )

    qt.Error(qt.InvalidState) ->
      HttpResult(
        status: 409,
        body: simple_error_body(
          error_code: "INVALID_STATE",
          message: "Quote in invalid state",
        ),
      )

    qt.Error(qt.UpstreamUnavailable) ->
      HttpResult(
        status: 503,
        body: simple_error_body(
          error_code: "UPSTREAM_UNAVAILABLE",
          message: "Pricing service unavailable",
        ),
      )

    qt.Error(qt.UnexpectedError(message)) ->
      HttpResult(
        status: 500,
        body: simple_error_body(
          error_code: "UNEXPECTED_ERROR",
          message: message,
        ),
      )
  }
}

pub fn execute(env env: qw.Env, dto dto: qt.RequestDto) -> promise.Promise(HttpResult) {
  case qw.handle(env: env, dto: dto) {
    qt.Completed(result) ->
      result
      |> to_http_result
      |> promise.resolve

    qt.NeedsPricing(command) -> {
      let call_pricing_service =
        quote_pricing.create_call_pricing_service(max_start_date: env.max_start_date)

      call_pricing_service(command)
      |> promise.map(fn(outcome: qt.DownstreamOutcome) {
        let domain_result =
          qw.complete_with_downstream(outcome: outcome)

        to_http_result(result: domain_result)
      })
    }
  }
}
