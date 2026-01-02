import { Union, Record } from "../../fable_modules/fable-library-js.4.28.0/Types.js";
import { int32_type, union_type, list_type, option_type, record_type, bool_type, decimal_type, string_type } from "../../fable_modules/fable-library-js.4.28.0/Reflection.js";

export class Risk extends Record {
    constructor(Postcode, VehicleValue, HasPreviousClaims) {
        super();
        this.Postcode = Postcode;
        this.VehicleValue = VehicleValue;
        this.HasPreviousClaims = HasPreviousClaims;
    }
}

export function Risk_$reflection() {
    return record_type("FableSample.Domain.Risk", [], Risk, () => [["Postcode", string_type], ["VehicleValue", decimal_type], ["HasPreviousClaims", bool_type]]);
}

export class RequestDto extends Record {
    constructor(CustomerId, ProductCode, StartDate, DateOfBirth, Risk, PromoCode, CorrelationId) {
        super();
        this.CustomerId = CustomerId;
        this.ProductCode = ProductCode;
        this.StartDate = StartDate;
        this.DateOfBirth = DateOfBirth;
        this.Risk = Risk;
        this.PromoCode = PromoCode;
        this.CorrelationId = CorrelationId;
    }
}

export function RequestDto_$reflection() {
    return record_type("FableSample.Domain.RequestDto", [], RequestDto, () => [["CustomerId", string_type], ["ProductCode", string_type], ["StartDate", string_type], ["DateOfBirth", string_type], ["Risk", Risk_$reflection()], ["PromoCode", option_type(string_type)], ["CorrelationId", string_type]]);
}

export class ValidRequest extends Record {
    constructor(CustomerId, ProductCode, StartDate, DateOfBirth, Risk, PromoCode, CorrelationId) {
        super();
        this.CustomerId = CustomerId;
        this.ProductCode = ProductCode;
        this.StartDate = StartDate;
        this.DateOfBirth = DateOfBirth;
        this.Risk = Risk;
        this.PromoCode = PromoCode;
        this.CorrelationId = CorrelationId;
    }
}

export function ValidRequest_$reflection() {
    return record_type("FableSample.Domain.ValidRequest", [], ValidRequest, () => [["CustomerId", string_type], ["ProductCode", string_type], ["StartDate", string_type], ["DateOfBirth", string_type], ["Risk", Risk_$reflection()], ["PromoCode", option_type(string_type)], ["CorrelationId", string_type]]);
}

export class ValidationError extends Record {
    constructor(Field, Code, Message) {
        super();
        this.Field = Field;
        this.Code = Code;
        this.Message = Message;
    }
}

export function ValidationError_$reflection() {
    return record_type("FableSample.Domain.ValidationError", [], ValidationError, () => [["Field", string_type], ["Code", string_type], ["Message", string_type]]);
}

export class QuoteResponse extends Record {
    constructor(Status, QuoteReference, Price, Currency, ExpiresAt, Decisions) {
        super();
        this.Status = Status;
        this.QuoteReference = QuoteReference;
        this.Price = Price;
        this.Currency = Currency;
        this.ExpiresAt = ExpiresAt;
        this.Decisions = Decisions;
    }
}

export function QuoteResponse_$reflection() {
    return record_type("FableSample.Domain.QuoteResponse", [], QuoteResponse, () => [["Status", string_type], ["QuoteReference", string_type], ["Price", decimal_type], ["Currency", string_type], ["ExpiresAt", string_type], ["Decisions", list_type(string_type)]]);
}

export class PricingCommand extends Record {
    constructor(CustomerId, ProductCode) {
        super();
        this.CustomerId = CustomerId;
        this.ProductCode = ProductCode;
    }
}

export function PricingCommand_$reflection() {
    return record_type("FableSample.Domain.PricingCommand", [], PricingCommand, () => [["CustomerId", string_type], ["ProductCode", string_type]]);
}

export class DownstreamOutcome extends Union {
    constructor(tag, fields) {
        super();
        this.tag = tag;
        this.fields = fields;
    }
    cases() {
        return ["DownstreamOk", "DownstreamNotFound", "DownstreamInvalidState", "DownstreamTransportError"];
    }
}

export function DownstreamOutcome_$reflection() {
    return union_type("FableSample.Domain.DownstreamOutcome", [], DownstreamOutcome, () => [[["Item", QuoteResponse_$reflection()]], [], [], [["Item", string_type]]]);
}

export class DomainError extends Union {
    constructor(tag, fields) {
        super();
        this.tag = tag;
        this.fields = fields;
    }
    cases() {
        return ["ValidationFailed", "QuoteNotFound", "InvalidState", "UpstreamUnavailable"];
    }
}

export function DomainError_$reflection() {
    return union_type("FableSample.Domain.DomainError", [], DomainError, () => [[["Item", list_type(ValidationError_$reflection())]], [], [], [["Item", string_type]]]);
}

export class DomainResult extends Union {
    constructor(tag, fields) {
        super();
        this.tag = tag;
        this.fields = fields;
    }
    cases() {
        return ["Quoted", "Error"];
    }
}

export function DomainResult_$reflection() {
    return union_type("FableSample.Domain.DomainResult", [], DomainResult, () => [[["Item", QuoteResponse_$reflection()]], [["Item", DomainError_$reflection()]]]);
}

export class Env extends Record {
    constructor(Implementation, Today, TodayYear, MaxStartDate) {
        super();
        this.Implementation = Implementation;
        this.Today = Today;
        this.TodayYear = (TodayYear | 0);
        this.MaxStartDate = MaxStartDate;
    }
}

export function Env_$reflection() {
    return record_type("FableSample.Domain.Env", [], Env, () => [["Implementation", string_type], ["Today", string_type], ["TodayYear", int32_type], ["MaxStartDate", string_type]]);
}

export class WorkflowStep extends Union {
    constructor(tag, fields) {
        super();
        this.tag = tag;
        this.fields = fields;
    }
    cases() {
        return ["Completed", "NeedsPricing"];
    }
}

export function WorkflowStep_$reflection() {
    return union_type("FableSample.Domain.WorkflowStep", [], WorkflowStep, () => [[["Item", DomainResult_$reflection()]], [["Item", PricingCommand_$reflection()]]]);
}

