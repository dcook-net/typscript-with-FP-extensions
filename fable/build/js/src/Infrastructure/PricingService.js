import { singleton } from "../../fable_modules/fable-library-js.4.28.0/AsyncBuilder.js";
import { sleep } from "../../fable_modules/fable-library-js.4.28.0/Async.js";
import { fromParts } from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import { empty } from "../../fable_modules/fable-library-js.4.28.0/List.js";
import { DownstreamOutcome, QuoteResponse } from "../Domain/QuoteTypes.js";

export function createCallPricingService(maxStartDate, command) {
    return singleton.Delay(() => singleton.Bind(sleep(50), () => {
        const productCode = command.ProductCode.fields[0];
        const baseQuote = new QuoteResponse("QUOTED", `FABLE-${command.CustomerId.fields[0]}-${productCode}`, fromParts(12345, 0, 0, false, 2), "GBP", maxStartDate, empty());
        return singleton.Return((productCode === "NOT_FOUND") ? (new DownstreamOutcome(1, [])) : ((productCode === "INVALID_STATE") ? (new DownstreamOutcome(2, [])) : ((productCode === "TIMEOUT") ? (new DownstreamOutcome(3, ["Simulated timeout"])) : (new DownstreamOutcome(0, [baseQuote])))));
    }));
}

