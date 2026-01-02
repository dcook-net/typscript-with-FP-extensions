import express from "express";
import dayjs from "dayjs";
import { startAsPromise } from "../../build/js/fable_modules/fable-library-js.4.28.0/Async.js";
import { execute } from "../../build/js/src/Infrastructure/HttpWorkflow.js";
import type { QuoteRequestDto } from "./contracts/QuoteRequestDto";
import type { EnvDto, HttpRequestDto, ExecuteFn } from "./contracts/HttpWorkflowInput";

const executeTyped = execute as ExecuteFn;

const app = express();
app.use(express.json());

app.get("/health", (_req, res) => {
  res.json({ status: "ok", implementation: "fable", version: "0.1.0" });
});

app.post("/quotes", async (req, res) => {
  const body = req.body as QuoteRequestDto;

  const today = dayjs();
  const todayStr = today.format("YYYY-MM-DD");
  const maxStartDate = today.add(30, "day").format("YYYY-MM-DD");

  const env: EnvDto = {
    Implementation: "fable",
    Today: todayStr,
    TodayYear: today.year(),
    MaxStartDate: maxStartDate,
  };

  const requestDto: HttpRequestDto = {
    CustomerId: body.customerId ?? "",
    ProductCode: body.productCode ?? "",
    StartDate: body.startDate ?? "",
    DateOfBirth: body.dateOfBirth ?? "",
    Risk: {
      Postcode: body.risk?.postcode ?? "",
      VehicleValue: body.risk?.vehicleValue ?? 0,
      HasPreviousClaims: body.risk?.hasPreviousClaims ?? false,
    },
    PromoCode: body.promoCode ?? undefined,
    CorrelationId: body.correlationId ?? "",
  };

  try {
    const httpResult = await startAsPromise(executeTyped(env, requestDto));
    res.status(httpResult.status).json(httpResult.body);
  } catch (err: unknown) {
    // eslint-disable-next-line no-console
    console.error("Fable /quotes error", err);
    res.status(500).json({
      errorCode: "UNEXPECTED_ERROR",
      message: err instanceof Error ? err.message : "Unexpected error",
    });
  }
});

const port = process.env.PORT || 3001;

if (typeof require !== "undefined" && typeof module !== "undefined" && require.main === module) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`Fable sample server listening on port ${port}`);
  });
}

export { app };
