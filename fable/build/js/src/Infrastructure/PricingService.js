import { singleton } from "../../fable_modules/fable-library-js.4.28.0/AsyncBuilder.js";
import { awaitPromise } from "../../fable_modules/fable-library-js.4.28.0/Async.js";
import { QuoteResponse, DownstreamOutcome } from "../Domain/QuoteTypes.js";
import { printf, toText } from "../../fable_modules/fable-library-js.4.28.0/String.js";
import Decimal from "../../fable_modules/fable-library-js.4.28.0/Decimal.js";
import { ofArray } from "../../fable_modules/fable-library-js.4.28.0/List.js";

const pricingUrl = "http://localhost:8081/pricing/quote";

export function createCallPricingService(maxStartDate, command) {
    return singleton.Delay(() => {
        const body = {
            customerId: command.CustomerId.fields[0],
            maxStartDate: maxStartDate,
            productCode: command.ProductCode.fields[0],
        };
        const bodyJson = JSON.stringify(body);
        return singleton.TryWith(singleton.Delay(() => {
            const init = {
                body: bodyJson,
                headers: {
                    "Content-Type": "application/json",
                },
                method: "POST",
            };
            return singleton.Bind(awaitPromise(fetch(pricingUrl, init)), (_arg) => {
                const response = _arg;
                const statusCode = response.status | 0;
                if (!response.ok) {
                    return (statusCode === 404) ? singleton.Return(new DownstreamOutcome(1, [])) : ((statusCode === 409) ? singleton.Return(new DownstreamOutcome(2, [])) : singleton.Return(new DownstreamOutcome(3, [toText(printf("HTTP %d from pricing service"))(statusCode)])));
                }
                else {
                    const textPromise = response.text();
                    return singleton.Bind(awaitPromise(textPromise), (_arg_1) => {
                        const parsedResponse = JSON.parse(_arg_1);
                        const statusStr = parsedResponse.status;
                        const quoteReference = parsedResponse.quoteReference;
                        const priceNumber = parsedResponse.price;
                        const currency = parsedResponse.currency;
                        const expiresAt = parsedResponse.expiresAt;
                        const decisionsArray = parsedResponse.decisions;
                        const quote = new QuoteResponse(statusStr, quoteReference, new Decimal(priceNumber), currency, expiresAt, ofArray(decisionsArray));
                        return singleton.Return(new DownstreamOutcome(0, [quote]));
                    });
                }
            });
        }), (_arg_2) => singleton.Return(new DownstreamOutcome(3, [_arg_2.message])));
    });
}

