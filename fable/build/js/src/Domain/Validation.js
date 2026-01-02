import { FSharpResult$2 } from "../../fable_modules/fable-library-js.4.28.0/Result.js";
import { append, singleton } from "../../fable_modules/fable-library-js.4.28.0/List.js";
import { ValidationCE_validation } from "../../fable_modules/FsToolkit.ErrorHandling.5.1.0/ValidationCE.fs.js";

export function Validation_valid(value) {
    return new FSharpResult$2(0, [value]);
}

export function Validation_invalid(error) {
    return new FSharpResult$2(1, [singleton(error)]);
}

export function Validation_map(f, validation) {
    const input_1 = validation;
    if (input_1.tag === 1) {
        return new FSharpResult$2(1, [input_1.fields[0]]);
    }
    else {
        return new FSharpResult$2(0, [f(input_1.fields[0])]);
    }
}

export function Validation_apply(fVal, xVal) {
    const input = xVal;
    let matchResult, f, x, errs, errs1, errs2;
    const copyOfStruct = fVal;
    if (copyOfStruct.tag === 1) {
        const copyOfStruct_1 = input;
        if (copyOfStruct_1.tag === 1) {
            matchResult = 2;
            errs1 = copyOfStruct.fields[0];
            errs2 = copyOfStruct_1.fields[0];
        }
        else {
            matchResult = 1;
            errs = copyOfStruct.fields[0];
        }
    }
    else {
        const copyOfStruct_2 = input;
        if (copyOfStruct_2.tag === 1) {
            matchResult = 1;
            errs = copyOfStruct_2.fields[0];
        }
        else {
            matchResult = 0;
            f = copyOfStruct.fields[0];
            x = copyOfStruct_2.fields[0];
        }
    }
    switch (matchResult) {
        case 0:
            return new FSharpResult$2(0, [f(x)]);
        case 1:
            return new FSharpResult$2(1, [errs]);
        default:
            return new FSharpResult$2(1, [append(errs1, errs2)]);
    }
}

export function Validation_andThen(f, validation) {
    if (validation.tag === 1) {
        return new FSharpResult$2(1, [validation.fields[0]]);
    }
    else {
        return f(validation.fields[0]);
    }
}

export function Validation_fromBool(error, value) {
    if (value) {
        return new FSharpResult$2(0, [undefined]);
    }
    else {
        return Validation_invalid(error);
    }
}

export const Validation_validation = ValidationCE_validation;

