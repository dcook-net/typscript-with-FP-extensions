import express from "express";
import dayjs from "dayjs";
import type { QuoteRequestDto } from "./contracts/QuoteRequestDto";
import type { EnvDto, RequestDto, ExecuteFn, HttpAdapterModule } from "./contracts/HttpWorkflowInput";
import type { HttpResult } from "./contracts/HttpWorkflowOutput";

let loadedAdapter: Promise<HttpAdapterModule> | null = null;

const loadAdapter = (): Promise<HttpAdapterModule> => {
  if (loadedAdapter) {
    return loadedAdapter;
  }

  loadedAdapter = import("../../output/Adapters.Node.QuoteHttpAdapter/index.js");
  return loadedAdapter;
};

type LoadAdapterFn = () => Promise<HttpAdapterModule>;

const createApp = (loadAdapterFn: LoadAdapterFn = loadAdapter) => {
  const app = express();
  app.use(express.json());

  app.get("/health", (_req, res) => {
    res.json({ status: "ok", implementation: "purescript", version: "0.1.0" });
  });

  app.post("/quotes", async (req, res) => {
    const body = req.body as QuoteRequestDto;

    try {
      const { execute } = await loadAdapterFn();

      const today = dayjs();
      const todayStr = today.format("YYYY-MM-DD");
      const maxStartDate = today.add(30, "day").format("YYYY-MM-DD");

      const env: EnvDto = {
        today: todayStr,
        todayYear: today.year(),
        maxStartDate,
      };

      const requestDto: RequestDto = {
        customerId: body.customerId,
        productCode: body.productCode,
        startDate: body.startDate,
        dateOfBirth: body.dateOfBirth,
        risk: {
          postcode: body.risk.postcode,
          vehicleValue: body.risk.vehicleValue,
          hasPreviousClaims: body.risk.hasPreviousClaims,
        },
        promoCode: body.promoCode,
        correlationId: body.correlationId,
      };

      const affHttpResult = execute(env, requestDto);
      const httpResult = await (affHttpResult as unknown as Promise<HttpResult>);

      return res.status(httpResult.status).json(httpResult.body);
    } catch (err: unknown) {
      // eslint-disable-next-line no-console
      console.error("PureScript /quotes error", err);
      return res.status(500).json({
        errorCode: "UNEXPECTED_ERROR",
        message: err instanceof Error ? err.message : "Unexpected error",
      });
    }
  });

  return app;
};

const app = createApp();

const port = process.env.PORT || 3001;

if (typeof require !== "undefined" && typeof module !== "undefined" && require.main === module) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`PureScript sample server listening on port ${port}`);
  });
}

export { app, createApp };
