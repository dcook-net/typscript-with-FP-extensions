import { PricingCommand, WorkflowStep, DomainResult, DomainError, ValidRequest, CorrelationId, ProductCode, CustomerId, Risk, ValidationError } from "./QuoteTypes.js";
import { append, ofArray, forAll as forAll_1, singleton } from "../../fable_modules/fable-library-js.4.28.0/List.js";
import { FSharpResult$2 } from "../../fable_modules/fable-library-js.4.28.0/Result.js";
import { compareOrdinal, substring, printf, toText, isNullOrWhiteSpace } from "../../fable_modules/fable-library-js.4.28.0/String.js";
import { isUpper, isLetter, isDigit } from "../../fable_modules/fable-library-js.4.28.0/Char.js";
import { forAll } from "../../fable_modules/fable-library-js.4.28.0/Seq.js";
import { some } from "../../fable_modules/fable-library-js.4.28.0/Option.js";
import { FSharpChoice$4, FSharpChoice$2 } from "../../fable_modules/fable-library-js.4.28.0/Choice.js";
import { fromParts, compare } from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import { tryParse } from "../../fable_modules/fable-library-js.4.28.0/Int32.js";
import { FSharpRef } from "../../fable_modules/fable-library-js.4.28.0/Types.js";

function mkError(field, code, message) {
    return new ValidationError(field, code, message);
}

function invalidField(field, code, message) {
    return new FSharpResult$2(1, [singleton(mkError(field, code, message))]);
}

const invalidFormatCode = "INVALID_FORMAT";

const requiredCode = "REQUIRED";

const outOfRangeCode = "OUT_OF_RANGE";

const underageCode = "UNDERAGE";

const promoCodeMinLength = 4;

const promoCodeMaxLength = 10;

function trimmedOrNone(value) {
    const trimmed = value.trim();
    if (isNullOrWhiteSpace(trimmed)) {
        return undefined;
    }
    else {
        return trimmed;
    }
}

function isUpperAlphaNumeric(c) {
    if (isDigit(c)) {
        return true;
    }
    else if (isLetter(c)) {
        return isUpper(c);
    }
    else {
        return false;
    }
}

function hasOnlyUpperAlphaNumeric(s) {
    return forAll(isUpperAlphaNumeric, s.split(""));
}

function $007CPromoLengthOutOfRange$007C_$007C(length) {
    if ((length < promoCodeMinLength) ? true : (length > promoCodeMaxLength)) {
        return some(undefined);
    }
    else {
        return undefined;
    }
}

function $007CPromoHasInvalidChars$007CPromoCharsValid$007C(code) {
    if (hasOnlyUpperAlphaNumeric(code)) {
        return new FSharpChoice$2(1, [undefined]);
    }
    else {
        return new FSharpChoice$2(0, [undefined]);
    }
}

function isDigitChar(c) {
    return isDigit(c);
}

function isIsoDate(s) {
    if (((s.length === 10) && forAll_1((i) => isDigit(s[i]), ofArray([0, 1, 2, 3, 5, 6, 8, 9]))) && (s[4] === "-")) {
        return s[7] === "-";
    }
    else {
        return false;
    }
}

function validateNonEmpty(field, value) {
    const _arg = trimmedOrNone(value);
    if (_arg != null) {
        return new FSharpResult$2(0, [_arg]);
    }
    else {
        return invalidField(field, requiredCode, "Field is required");
    }
}

function validateVehicleValue(value) {
    if (compare(value, fromParts(0, 0, 0, false, 0)) > 0) {
        return new FSharpResult$2(0, [value]);
    }
    else {
        return invalidField("risk.vehicleValue", "MUST_BE_POSITIVE", "Vehicle value must be greater than zero");
    }
}

function validateRisk(risk) {
    let _arg;
    let input_2;
    const left = validateNonEmpty("risk.postcode", risk.Postcode);
    const right_1 = validateVehicleValue(risk.VehicleValue);
    const copyOfStruct = left;
    if (copyOfStruct.tag === 1) {
        const copyOfStruct_1 = right_1;
        input_2 = ((copyOfStruct_1.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct.fields[0], copyOfStruct_1.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct.fields[0]])));
    }
    else {
        const copyOfStruct_2 = right_1;
        input_2 = ((copyOfStruct_2.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct.fields[0], copyOfStruct_2.fields[0]]])));
    }
    if (input_2.tag === 1) {
        return new FSharpResult$2(1, [input_2.fields[0]]);
    }
    else {
        return new FSharpResult$2(0, [(_arg = input_2.fields[0], new Risk(_arg[0], _arg[1], risk.HasPreviousClaims))]);
    }
}

function validatePromoCode(promo) {
    if (promo != null) {
        const code = promo;
        const trimmedPromoCode = code.trim();
        const invalidPromoCode = (message) => invalidField("promoCode", invalidFormatCode, message);
        const matchValue = trimmedPromoCode.length | 0;
        if (matchValue === 0) {
            return new FSharpResult$2(0, [undefined]);
        }
        else if ($007CPromoLengthOutOfRange$007C_$007C(matchValue) != null) {
            return invalidPromoCode(toText(printf("Promo code must be %i to %i characters"))(promoCodeMinLength)(promoCodeMaxLength));
        }
        else if ($007CPromoHasInvalidChars$007CPromoCharsValid$007C(trimmedPromoCode).tag === 1) {
            return new FSharpResult$2(0, [trimmedPromoCode]);
        }
        else {
            return invalidPromoCode("Promo code must use A-Z and 0-9 only");
        }
    }
    else {
        return new FSharpResult$2(0, [undefined]);
    }
}

function parseYear(field, value) {
    let matchValue;
    let outArg = 0;
    matchValue = [tryParse(value, 511, false, 32, new FSharpRef(() => outArg, (v) => {
        outArg = (v | 0);
    })), outArg];
    if (matchValue[0]) {
        return new FSharpResult$2(0, [matchValue[1]]);
    }
    else {
        return invalidField(field, invalidFormatCode, "Year must be numeric");
    }
}

function validateDateOfBirth(env, dob) {
    if (!isIsoDate(dob)) {
        return invalidField("dateOfBirth", invalidFormatCode, "Date of birth must be YYYY-MM-DD");
    }
    else {
        const input_2 = parseYear("dateOfBirth", substring(dob, 0, 4));
        if (input_2.tag === 1) {
            return new FSharpResult$2(1, [input_2.fields[0]]);
        }
        else if ((env.TodayYear - input_2.fields[0]) >= 18) {
            return new FSharpResult$2(0, [dob]);
        }
        else {
            return invalidField("dateOfBirth", underageCode, "Customer must be at least 18 years old");
        }
    }
}

function isOnOrAfter(a, b) {
    return compareOrdinal(a, b) >= 0;
}

function isOnOrBefore(a, b) {
    return compareOrdinal(a, b) <= 0;
}

export function $007CInvalidDateFormat$007CStartDateInThePast$007CStartDateTooFarInFuture$007CValidStartDate$007C(env, startDate) {
    if (!isIsoDate(startDate)) {
        return new FSharpChoice$4(0, [undefined]);
    }
    else if (!isOnOrAfter(startDate, env.Today)) {
        return new FSharpChoice$4(1, [undefined]);
    }
    else if (!isOnOrBefore(startDate, env.MaxStartDate)) {
        return new FSharpChoice$4(2, [undefined]);
    }
    else {
        return new FSharpChoice$4(3, [undefined]);
    }
}

function validateStartDate(env, startDate) {
    const invalidStartDate = (code, message) => invalidField("startDate", code, message);
    const activePatternResult = $007CInvalidDateFormat$007CStartDateInThePast$007CStartDateTooFarInFuture$007CValidStartDate$007C(env, startDate);
    switch (activePatternResult.tag) {
        case 1:
            return invalidStartDate(outOfRangeCode, "Start date cannot be in the past");
        case 2:
            return invalidStartDate(outOfRangeCode, "Start date cannot be more than 30 days in the future");
        case 3:
            return new FSharpResult$2(0, [startDate]);
        default:
            return invalidStartDate(invalidFormatCode, "Start date must be YYYY-MM-DD");
    }
}

function validateCorrelationId(value) {
    const _arg = trimmedOrNone(value);
    if (_arg != null) {
        return new FSharpResult$2(0, [_arg]);
    }
    else {
        return invalidField("correlationId", requiredCode, "Correlation ID is required");
    }
}

function parseRequest(env, dto) {
    let _arg;
    let input_2;
    const left_10 = validateNonEmpty("customerId", dto.CustomerId);
    let right_11;
    const left_8 = validateNonEmpty("productCode", dto.ProductCode);
    let right_9;
    const left_6 = validateStartDate(env, dto.StartDate);
    let right_7;
    const left_4 = validateDateOfBirth(env, dto.DateOfBirth);
    let right_5;
    const left_2 = validateRisk(dto.Risk);
    let right_3;
    const left = validatePromoCode(dto.PromoCode);
    const right_1 = validateCorrelationId(dto.CorrelationId);
    const copyOfStruct = left;
    if (copyOfStruct.tag === 1) {
        const copyOfStruct_1 = right_1;
        right_3 = ((copyOfStruct_1.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct.fields[0], copyOfStruct_1.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct.fields[0]])));
    }
    else {
        const copyOfStruct_2 = right_1;
        right_3 = ((copyOfStruct_2.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct.fields[0], copyOfStruct_2.fields[0]]])));
    }
    const copyOfStruct_3 = left_2;
    if (copyOfStruct_3.tag === 1) {
        const copyOfStruct_1_1 = right_3;
        right_5 = ((copyOfStruct_1_1.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct_3.fields[0], copyOfStruct_1_1.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct_3.fields[0]])));
    }
    else {
        const copyOfStruct_2_1 = right_3;
        right_5 = ((copyOfStruct_2_1.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2_1.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct_3.fields[0], copyOfStruct_2_1.fields[0]]])));
    }
    const copyOfStruct_4 = left_4;
    if (copyOfStruct_4.tag === 1) {
        const copyOfStruct_1_2 = right_5;
        right_7 = ((copyOfStruct_1_2.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct_4.fields[0], copyOfStruct_1_2.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct_4.fields[0]])));
    }
    else {
        const copyOfStruct_2_2 = right_5;
        right_7 = ((copyOfStruct_2_2.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2_2.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct_4.fields[0], copyOfStruct_2_2.fields[0]]])));
    }
    const copyOfStruct_5 = left_6;
    if (copyOfStruct_5.tag === 1) {
        const copyOfStruct_1_3 = right_7;
        right_9 = ((copyOfStruct_1_3.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct_5.fields[0], copyOfStruct_1_3.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct_5.fields[0]])));
    }
    else {
        const copyOfStruct_2_3 = right_7;
        right_9 = ((copyOfStruct_2_3.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2_3.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct_5.fields[0], copyOfStruct_2_3.fields[0]]])));
    }
    const copyOfStruct_6 = left_8;
    if (copyOfStruct_6.tag === 1) {
        const copyOfStruct_1_4 = right_9;
        right_11 = ((copyOfStruct_1_4.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct_6.fields[0], copyOfStruct_1_4.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct_6.fields[0]])));
    }
    else {
        const copyOfStruct_2_4 = right_9;
        right_11 = ((copyOfStruct_2_4.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2_4.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct_6.fields[0], copyOfStruct_2_4.fields[0]]])));
    }
    const copyOfStruct_7 = left_10;
    if (copyOfStruct_7.tag === 1) {
        const copyOfStruct_1_5 = right_11;
        input_2 = ((copyOfStruct_1_5.tag === 1) ? (new FSharpResult$2(1, [append(copyOfStruct_7.fields[0], copyOfStruct_1_5.fields[0])])) : (new FSharpResult$2(1, [copyOfStruct_7.fields[0]])));
    }
    else {
        const copyOfStruct_2_5 = right_11;
        input_2 = ((copyOfStruct_2_5.tag === 1) ? (new FSharpResult$2(1, [copyOfStruct_2_5.fields[0]])) : (new FSharpResult$2(0, [[copyOfStruct_7.fields[0], copyOfStruct_2_5.fields[0]]])));
    }
    if (input_2.tag === 1) {
        return new FSharpResult$2(1, [input_2.fields[0]]);
    }
    else {
        return new FSharpResult$2(0, [(_arg = input_2.fields[0], new ValidRequest(new CustomerId(_arg[0]), new ProductCode(_arg[1][0]), _arg[1][1][0], _arg[1][1][1][0], _arg[1][1][1][1][0], _arg[1][1][1][1][1][0], new CorrelationId(_arg[1][1][1][1][1][1])))]);
    }
}

function mapDownstream(outcome) {
    switch (outcome.tag) {
        case 1:
            return new DomainResult(1, [new DomainError(1, [])]);
        case 2:
            return new DomainResult(1, [new DomainError(2, [])]);
        case 3:
            return new DomainResult(1, [new DomainError(3, [outcome.fields[0]])]);
        default:
            return new DomainResult(0, [outcome.fields[0]]);
    }
}

export function completeWithDownstream(outcome) {
    return mapDownstream(outcome);
}

export function handle(env, dto) {
    const matchValue = parseRequest(env, dto);
    if (matchValue.tag === 1) {
        return new WorkflowStep(0, [new DomainResult(1, [new DomainError(0, [matchValue.fields[0]])])]);
    }
    else {
        const validRequest = matchValue.fields[0];
        return new WorkflowStep(1, [new PricingCommand(validRequest.CustomerId, validRequest.ProductCode)]);
    }
}

