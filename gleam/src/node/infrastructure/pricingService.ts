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

type PricingDecisionJson = {
  code: string;
  message: string;
};

type PricingResponseJson = {
  status: string;
  quoteReference: string;
  price: number;
  currency: string;
  expiresAt: string;
  decisions: PricingDecisionJson[];
};

const pricingUrl = "http://localhost:8081/pricing/quote";

export const createCallPricingService = (env: PricingEnv) =>
  async (command: PricingCommand) => {
    const body = {
      customerId: command.customer_id,
      productCode: command.product_code,
      maxStartDate: env.maxStartDate,
    };

    try {
      const response = await fetch(pricingUrl, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(body),
      });

      if (!response.ok) {
        if (response.status === 404) {
          return QuoteInterop.downstream_not_found();
        }

        if (response.status === 409) {
          return QuoteInterop.downstream_invalid_state();
        }

        const message = `HTTP ${response.status} from pricing service`;
        return QuoteInterop.downstream_transport_error(message);
      }

      const json = (await response.json()) as PricingResponseJson;

      const decisions = toList(
        (json.decisions ?? []).map((d) =>
          (QuoteTypes as any).Decision$Decision(d.code, d.message),
        ),
      );

      const quote = (QuoteTypes as any).QuoteResponse$QuoteResponse(
        json.status,
        (QuoteTypes as any).QuoteReference$QuoteReference(
          json.quoteReference,
        ),
        json.price,
        json.currency,
        (QuoteTypes as any).ExpiryDate$ExpiryDate(json.expiresAt),
        decisions,
      );

      return QuoteInterop.downstream_ok(quote);
    } catch (err: unknown) {
      const message =
        err instanceof Error
          ? err.message
          : "Unexpected error when calling pricing service";

      return QuoteInterop.downstream_transport_error(message);
    }
  };
