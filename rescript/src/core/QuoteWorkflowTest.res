open QuoteWorkflow

let assertTrue = (~condition, ~message) =>
  if !condition {
    Js.Exn.raiseError(message)
  }

let assertEqualString = (~expected, ~actual, ~message) =>
  if expected != actual {
    Js.Exn.raiseError(message)
  }

let assertEqualInt = (~expected, ~actual, ~message) =>
  if expected != actual {
    Js.Exn.raiseError(message)
  }

let assertEqualLength = (~expected, ~actual, ~message) =>
  if expected != actual {
    Js.Exn.raiseError(message)
  }

let makeEnv = () => {
  let today = "2025-01-01"
  let maxStartDate = "2025-01-31"

  {
    today,
    todayYear: 2025,
    maxStartDate,
    callPricingService: _validRequest =>
      Promise.resolve(QuoteTypes.DownstreamTransportError("not used in tests")),
  }
}

let makeBaseDto = (): QuoteTypes.requestDto => {
  {
    customerId: "cust-123",
    productCode: "PRODUCT",
    startDate: "2025-01-10",
    dateOfBirth: "1990-01-01",
    risk: {
      postcode: "AB12CD",
      vehicleValue: 10000.0,
      hasPreviousClaims: false,
    },
    promoCode: None,
    correlationId: "corr-123",
  }
}

let testValidRequest = () => {
  let env = makeEnv()
  let dto = makeBaseDto()

  let validation = parseRequest(env, dto)

  switch validation {
  | Valid(cmd) =>
    let QuoteTypes.CustomerId(actualCustomerId) = cmd.customerId
    assertEqualString(
      ~expected=dto.customerId,
      ~actual=actualCustomerId,
      ~message="Expected customerId to be preserved for valid request",
    )
  | Invalid(errors) =>
    let count = List.length(errors)
    assertEqualLength(
      ~expected=0,
      ~actual=count,
      ~message="Expected no validation errors for valid request",
    )
  }
}

let testUnderageCustomer = () => {
  let env = makeEnv()
  let dto = {
    ...makeBaseDto(),
    dateOfBirth: "2010-01-01",
  }

  let validation = parseRequest(env, dto)

  switch validation {
  | Valid(_) => Js.Exn.raiseError("Expected underage customer to be invalid")
  | Invalid(errors) =>
    let count = List.length(errors)
    assertTrue(
      ~condition=count >= 1,
      ~message="Expected at least one validation error for underage customer",
    )
  }
}

let testStartDateInPast = () => {
  let env = makeEnv()
  let dto = {
    ...makeBaseDto(),
    startDate: "2024-12-31",
  }

  let validation = parseRequest(env, dto)

  switch validation {
  | Valid(_) => Js.Exn.raiseError("Expected past startDate to be invalid")
  | Invalid(errors) =>
    let count = List.length(errors)
    assertTrue(
      ~condition=count >= 1,
      ~message="Expected at least one validation error for past startDate",
    )
  }
}

let testStartDateTooFarInFuture = () => {
  let env = makeEnv()
  let dto = {
    ...makeBaseDto(),
    startDate: "2025-02-15",
  }

  let validation = parseRequest(env, dto)

  switch validation {
  | Valid(_) => Js.Exn.raiseError("Expected too-far future startDate to be invalid")
  | Invalid(errors) =>
    let count = List.length(errors)
    assertTrue(
      ~condition=count >= 1,
      ~message="Expected at least one validation error for future startDate",
    )
  }
}

let testMultipleFieldErrorsCollected = () => {
  let env = makeEnv()
  let dto = {
    ...makeBaseDto(),
    customerId: "",
    productCode: "",
  }

  let validation = parseRequest(env, dto)

  switch validation {
  | Valid(_) => Js.Exn.raiseError("Expected empty customerId and productCode to be invalid")
  | Invalid(errors) =>
    let count = List.length(errors)
    assertTrue(
      ~condition=count >= 2,
      ~message="Expected at least two validation errors to be collected",
    )
  }
}

let testDownstreamMapping = () => {
  let quote: QuoteTypes.quoteResponse = {
    status: "QUOTED",
    quoteReference: QuoteTypes.QuoteReference("TEST-REF"),
    price: 100.0,
    currency: "GBP",
    expiresAt: QuoteTypes.ExpiryDate("2025-01-31"),
    decisions: [],
  }

  let r1 = mapDownstreamOutcome(QuoteTypes.DownstreamOk(quote))
  let r2 = mapDownstreamOutcome(QuoteTypes.DownstreamNotFound)
  let r3 = mapDownstreamOutcome(QuoteTypes.DownstreamInvalidState)
  let r4 = mapDownstreamOutcome(QuoteTypes.DownstreamTransportError("timeout"))

  switch r1 {
  | QuoteTypes.Quoted(q) =>
    let QuoteTypes.QuoteReference(actualRef) = q.quoteReference
    assertEqualString(
      ~expected="TEST-REF",
      ~actual=actualRef,
      ~message="Expected quote reference to be preserved when downstream is ok",
    )
  | QuoteTypes.Error(_) => Js.Exn.raiseError("Expected Quoted when downstream is ok")
  }

  switch r2 {
  | QuoteTypes.Error(QuoteTypes.NotFound) => ()
  | _ => Js.Exn.raiseError("Expected NotFound mapping for DownstreamNotFound")
  }

  switch r3 {
  | QuoteTypes.Error(QuoteTypes.InvalidState) => ()
  | _ => Js.Exn.raiseError("Expected InvalidState mapping for DownstreamInvalidState")
  }

  switch r4 {
  | QuoteTypes.Error(QuoteTypes.UpstreamUnavailable) => ()
  | _ => Js.Exn.raiseError("Expected UpstreamUnavailable mapping for DownstreamTransportError")
  }
}

let runAll = () => {
  let tests: list<(string, unit => unit)> = list{
    ("valid request", testValidRequest),
    ("underage customer", testUnderageCustomer),
    ("start date in past", testStartDateInPast),
    ("start date too far in future", testStartDateTooFarInFuture),
    ("multiple field errors collected", testMultipleFieldErrorsCollected),
    ("downstream outcome mapping", testDownstreamMapping),
  }

  let total = List.length(tests)
  Js.log("Running quote workflow tests: " ++ Belt.Int.toString(total))

  let startMs = Js.Date.now()

  List.iter(((name, testFn)) => {
    Js.log(" - " ++ name)
    testFn()
  }, tests)

  let durationMs = Js.Date.now() -. startMs
  let durationInt = int_of_float(durationMs)

  Js.log(
    "QuoteWorkflow tests passed (" ++
    Belt.Int.toString(total) ++
    " tests, " ++
    Belt.Int.toString(durationInt) ++ "ms)",
  )
}

runAll()