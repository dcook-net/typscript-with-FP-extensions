import express from "express";
import dayjs from "dayjs";
import type { QuoteRequestDto } from "./contracts/QuoteRequestDto";

import * as QuoteHttpAdapter from "../../build/dev/javascript/gleam_sample/gleam_sample/quote_http_adapter.mjs";
import type { EnvDto, RequestDto, ExecuteFn } from "./contracts/HttpWorkflowInput";
import type { GleamList } from "./contracts/HttpWorkflowOutput";

const executeTyped = (QuoteHttpAdapter as { execute: ExecuteFn }).execute;

const app = express();
app.use(express.json());

app.get("/health", (_req, res) => {
  res.json({ status: "ok", implementation: "gleam", version: "0.1.0" });
});

app.post("/quotes", async (req, res) => {
  const body = req.body as QuoteRequestDto;

  const today = dayjs();
  const todayStr = today.format("YYYY-MM-DD");
  const maxStartDate = today.add(30, "day").format("YYYY-MM-DD");

  const env: EnvDto = {
    today: todayStr,
    today_year: today.year(),
    max_start_date: maxStartDate,
  };

  const requestDto: RequestDto = {
    customer_id: body.customerId,
    product_code: body.productCode,
    start_date: body.startDate,
    date_of_birth: body.dateOfBirth,
    risk: {
      postcode: body.risk.postcode,
      vehicle_value: body.risk.vehicleValue,
      has_previous_claims: body.risk.hasPreviousClaims,
    },
    promo_code: body.promoCode ?? "",
    correlation_id: body.correlationId,
  };

  try {
    const httpResult = await executeTyped(env, requestDto);

    const gleamBody = httpResult.body;

    const listToArray = <T>(list: GleamList<T>): T[] =>
      list && typeof list.toArray === "function" ? list.toArray() : [];

    const decisions = listToArray(gleamBody.decisions).map((d) => ({
      code: d.code,
      message: d.message,
    }));

    const errors = listToArray(gleamBody.errors).map((e) => ({
      field: e.field,
      code: e.code,
      message: e.message,
    }));

    const jsonBody = {
      status: gleamBody.status,
      quoteReference: gleamBody.quote_reference,
      price: gleamBody.price,
      currency: gleamBody.currency,
      expiresAt: gleamBody.expires_at,
      decisions,
      errorCode: gleamBody.error_code,
      message: gleamBody.message,
      errors,
    };

    return res.status(httpResult.status).json(jsonBody);
  } catch (err: unknown) {
    // eslint-disable-next-line no-console
    console.error("Gleam /quotes error", err);
    return res.status(500).json({
      errorCode: "UNEXPECTED_ERROR",
      message: err instanceof Error ? err.message : "Unexpected error",
    });
  }
});

const port = process.env.PORT || 3001;

if (typeof require !== "undefined" && typeof module !== "undefined" && require.main === module) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`Gleam sample server listening on port ${port}`);
  });
}

export { app };
