import { singleton } from "../../fable_modules/fable-library-js.4.28.0/AsyncBuilder.js";
import { sleep } from "../../fable_modules/fable-library-js.4.28.0/Async.js";
import { fromParts } from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import { empty } from "../../fable_modules/fable-library-js.4.28.0/List.js";
import { DownstreamOutcome, QuoteResponse } from "../Domain/QuoteTypes.js";

export function createCallPricingService(maxStartDate, command) {
    return singleton.Delay(() => singleton.Bind(sleep(50), () => {
        const baseQuote = new QuoteResponse("QUOTED", `FABLE-${command.CustomerId}-${command.ProductCode}`, fromParts(12345, 0, 0, false, 2), "GBP", maxStartDate, empty());
        return singleton.Return((command.ProductCode === "NOT_FOUND") ? (new DownstreamOutcome(1, [])) : ((command.ProductCode === "INVALID_STATE") ? (new DownstreamOutcome(2, [])) : ((command.ProductCode === "TIMEOUT") ? (new DownstreamOutcome(3, ["Simulated timeout"])) : (new DownstreamOutcome(0, [baseQuote])))));
    }));
}

