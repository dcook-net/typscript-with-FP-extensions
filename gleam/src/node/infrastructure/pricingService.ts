import * as QuoteInterop from "../../../build/dev/javascript/gleam_sample/gleam_sample/quote_interop.mjs";
import * as QuoteTypes from "../../../build/dev/javascript/gleam_sample/gleam_sample/quote_types.mjs";
import { toList } from "../../../build/dev/javascript/prelude.mjs";

export type PricingEnv = {
  maxStartDate: string;
};

export type PricingCommand = {
  customer_id: string;
  product_code: string;
};

export const createCallPricingService = (env: PricingEnv) =>
  (command: PricingCommand) => {
    const decisions = toList([] as Array<unknown>);

    const baseQuote = (QuoteTypes as any).QuoteResponse$QuoteResponse(
      "QUOTED",
      `GLEAM-${command.customer_id}-${command.product_code}`,
      123.45,
      "GBP",
      env.maxStartDate,
      decisions,
    );

    if (command.product_code === "NOT_FOUND") {
      return Promise.resolve(QuoteInterop.downstream_not_found());
    }

    if (command.product_code === "INVALID_STATE") {
      return Promise.resolve(QuoteInterop.downstream_invalid_state());
    }

    if (command.product_code === "TIMEOUT") {
      return Promise.resolve(
        QuoteInterop.downstream_transport_error("Simulated timeout"),
      );
    }

    return Promise.resolve(QuoteInterop.downstream_ok(baseQuote));
  };
