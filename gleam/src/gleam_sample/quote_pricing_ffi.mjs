import { toList } from "../gleam.mjs";
import * as $qt from "../gleam_sample/quote_types.mjs";

const pricingUrl = "http://localhost:8081/pricing/quote";

/**
 * JavaScript FFI for Gleam quote_pricing.
 *
 * This function is referenced from Gleam via:
 *   @external(javascript, "./quote_pricing_ffi.mjs", "call_pricing_service")
 * and must return a native JavaScript Promise that resolves to a
 * gleam_sample/quote_types.DownstreamOutcome value.
 */
export async function call_pricing_service(max_start_date, command) {
  const body = {
    customerId: command.customer_id.value,
    productCode: command.product_code.value,
    maxStartDate: max_start_date,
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
        return new $qt.DownstreamNotFound();
      }

      if (response.status === 409) {
        return new $qt.DownstreamInvalidState();
      }

      const message = `HTTP ${response.status} from pricing service`;
      return new $qt.DownstreamTransportError(message);
    }

    const json = await response.json();

    const decisions = toList(
      (json.decisions ?? []).map(
        (d) => new $qt.Decision(d.code, d.message),
      ),
    );

    const quote = new $qt.QuoteResponse(
      json.status,
      new $qt.QuoteReference(json.quoteReference),
      json.price,
      json.currency,
      new $qt.ExpiryDate(json.expiresAt),
      decisions,
    );

    return new $qt.DownstreamOk(quote);
  } catch (err) {
    const message =
      err instanceof Error
        ? err.message
        : "Unexpected error when calling pricing service";

    return new $qt.DownstreamTransportError(message);
  }
}
