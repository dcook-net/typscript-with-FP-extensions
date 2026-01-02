import { Record } from "../../fable_modules/fable-library-js.4.28.0/Types.js";
import { option_type, bool_type, int32_type, array_type, float64_type, record_type, string_type } from "../../fable_modules/fable-library-js.4.28.0/Reflection.js";
import { toNumber } from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import Decimal from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import { map, toArray } from "../../fable_modules/fable-library-js.4.28.0/List.js";
import { RequestDto, Risk } from "../Domain/QuoteTypes.js";
import { singleton } from "../../fable_modules/fable-library-js.4.28.0/AsyncBuilder.js";
import { completeWithDownstream, handle } from "../Domain/QuoteWorkflow.js";
import { createCallPricingService } from "./PricingService.js";

export class HttpValidationError extends Record {
    constructor(field, code, message) {
        super();
        this.field = field;
        this.code = code;
        this.message = message;
    }
}

export function HttpValidationError_$reflection() {
    return record_type("FableSample.Infrastructure.HttpWorkflow.HttpValidationError", [], HttpValidationError, () => [["field", string_type], ["code", string_type], ["message", string_type]]);
}

export class HttpBody extends Record {
    constructor(status, quoteReference, price, currency, expiresAt, decisions, errorCode, message, errors) {
        super();
        this.status = status;
        this.quoteReference = quoteReference;
        this.price = price;
        this.currency = currency;
        this.expiresAt = expiresAt;
        this.decisions = decisions;
        this.errorCode = errorCode;
        this.message = message;
        this.errors = errors;
    }
}

export function HttpBody_$reflection() {
    return record_type("FableSample.Infrastructure.HttpWorkflow.HttpBody", [], HttpBody, () => [["status", string_type], ["quoteReference", string_type], ["price", float64_type], ["currency", string_type], ["expiresAt", string_type], ["decisions", array_type(string_type)], ["errorCode", string_type], ["message", string_type], ["errors", array_type(HttpValidationError_$reflection())]]);
}

export class HttpResult extends Record {
    constructor(status, body) {
        super();
        this.status = (status | 0);
        this.body = body;
    }
}

export function HttpResult_$reflection() {
    return record_type("FableSample.Infrastructure.HttpWorkflow.HttpResult", [], HttpResult, () => [["status", int32_type], ["body", HttpBody_$reflection()]]);
}

export class HttpRisk extends Record {
    constructor(Postcode, VehicleValue, HasPreviousClaims) {
        super();
        this.Postcode = Postcode;
        this.VehicleValue = VehicleValue;
        this.HasPreviousClaims = HasPreviousClaims;
    }
}

export function HttpRisk_$reflection() {
    return record_type("FableSample.Infrastructure.HttpWorkflow.HttpRisk", [], HttpRisk, () => [["Postcode", string_type], ["VehicleValue", float64_type], ["HasPreviousClaims", bool_type]]);
}

export class HttpRequestDto extends Record {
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

export function HttpRequestDto_$reflection() {
    return record_type("FableSample.Infrastructure.HttpWorkflow.HttpRequestDto", [], HttpRequestDto, () => [["CustomerId", string_type], ["ProductCode", string_type], ["StartDate", string_type], ["DateOfBirth", string_type], ["Risk", HttpRisk_$reflection()], ["PromoCode", option_type(string_type)], ["CorrelationId", string_type]]);
}

function simpleErrorBody(errorCode, message) {
    return new HttpBody("", "", 0, "", "", [], errorCode, message, []);
}

function okBody(quote) {
    return new HttpBody(quote.Status, quote.QuoteReference, toNumber(quote.Price), quote.Currency, quote.ExpiresAt, toArray(quote.Decisions), "", "", []);
}

function validationErrorBody(errors) {
    return new HttpBody("", "", 0, "", "", [], "VALIDATION_FAILED", "", toArray(map((e) => (new HttpValidationError(e.Field, e.Code, e.Message)), errors)));
}

function toHttpResult(result) {
    if (result.tag === 1) {
        const error = result.fields[0];
        switch (error.tag) {
            case 1:
                return new HttpResult(404, simpleErrorBody("NOT_FOUND", "Quote not found"));
            case 2:
                return new HttpResult(409, simpleErrorBody("INVALID_STATE", "Quote in invalid state"));
            case 3:
                return new HttpResult(503, simpleErrorBody("UPSTREAM_UNAVAILABLE", "Pricing service unavailable"));
            default:
                return new HttpResult(400, validationErrorBody(error.fields[0]));
        }
    }
    else {
        return new HttpResult(200, okBody(result.fields[0]));
    }
}

function toDomainRequest(dto) {
    return new RequestDto(dto.CustomerId, dto.ProductCode, dto.StartDate, dto.DateOfBirth, new Risk(dto.Risk.Postcode, new Decimal(dto.Risk.VehicleValue), dto.Risk.HasPreviousClaims), dto.PromoCode, dto.CorrelationId);
}

export function execute(env, dto) {
    return singleton.Delay(() => {
        const matchValue = handle(env, toDomainRequest(dto));
        return (matchValue.tag === 1) ? singleton.Bind(createCallPricingService(env.MaxStartDate, matchValue.fields[0]), (_arg) => {
            const domainResult = completeWithDownstream(_arg);
            return singleton.Return(toHttpResult(domainResult));
        }) : singleton.Return(toHttpResult(matchValue.fields[0]));
    });
}

