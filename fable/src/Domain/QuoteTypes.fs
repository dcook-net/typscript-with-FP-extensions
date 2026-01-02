namespace FableSample.Domain

open System

type DateString = string

type CustomerId = CustomerId of string
type ProductCode = ProductCode of string
type CorrelationId = CorrelationId of string

type Risk =
  { Postcode: string
    VehicleValue: decimal
    HasPreviousClaims: bool }

type RequestDto =
  { CustomerId: string
    ProductCode: string
    StartDate: DateString
    DateOfBirth: DateString
    Risk: Risk
    PromoCode: string option
    CorrelationId: string }

type ValidRequest =
  { CustomerId: CustomerId
    ProductCode: ProductCode
    StartDate: DateString
    DateOfBirth: DateString
    Risk: Risk
    PromoCode: string option
    CorrelationId: CorrelationId }

type ValidationError =
  { Field: string
    Code: string
    Message: string }

type QuoteResponse =
  { Status: string
    QuoteReference: string
    Price: decimal
    Currency: string
    ExpiresAt: DateString
    Decisions: string list }

type PricingCommand =
  { CustomerId: CustomerId
    ProductCode: ProductCode }

type DownstreamOutcome =
  | DownstreamOk of QuoteResponse
  | DownstreamNotFound
  | DownstreamInvalidState
  | DownstreamTransportError of string

type DomainError =
  | ValidationFailed of ValidationError list
  | QuoteNotFound
  | InvalidState
  | UpstreamUnavailable of string

type DomainResult =
  | Quoted of QuoteResponse
  | Error of DomainError

type Env =
  { Implementation: string
    Today: DateString
    TodayYear: int
    MaxStartDate: DateString }

type WorkflowStep =
  | Completed of DomainResult
  | NeedsPricing of PricingCommand
