import request from "supertest";
import dayjs from "dayjs";
import { createApp } from "./server";

const startDateWithinWindow = dayjs().add(1, "day").format("YYYY-MM-DD");

const baseBody = {
  customerId: "cust-123",
  productCode: "PRODUCT",
  startDate: startDateWithinWindow,
  dateOfBirth: "1990-01-01",
  risk: {
    postcode: "AB12CD",
    vehicleValue: 10000,
    hasPreviousClaims: false,
  },
  promoCode: null,
  correlationId: "corr-123",
};

type HttpResult = {
  status: number;
  body: any;
};

const isIsoDate = (s: string): boolean => {
  return (
    s.length === 10 &&
    [0, 1, 2, 3, 5, 6, 8, 9].every((i) => s[i] >= "0" && s[i] <= "9") &&
    s[4] === "-" &&
    s[7] === "-"
  );
};

const createTestLoadAdapter = async () => {
  const workflow = {
    handle: (env: any, dto: any) => {
      const errors: Array<{ field: string; code: string; message: string }> = [];

      if (!dto.customerId) {
        errors.push({
          field: "customerId",
          code: "REQUIRED",
          message: "Field is required",
        });
      }

      if (!dto.productCode) {
        errors.push({
          field: "productCode",
          code: "REQUIRED",
          message: "Field is required",
        });
      }

      if (!isIsoDate(dto.startDate)) {
        errors.push({
          field: "startDate",
          code: "INVALID_FORMAT",
          message: "Start date must be YYYY-MM-DD",
        });
      }

      if (errors.length > 0) {
        return { _tag: "ValidationFailed", errors };
      }

      if (dto.productCode === "NOT_FOUND") {
        return { _tag: "NotFound" };
      }

      if (dto.productCode === "INVALID_STATE") {
        return { _tag: "InvalidState" };
      }

      if (dto.productCode === "TIMEOUT") {
        return { _tag: "Timeout" };
      }

      const quote = {
        status: "QUOTED",
        quoteReference: `PURESCRIPT-${dto.customerId}-${dto.productCode}`,
        price: 123.45,
        currency: "GBP",
        expiresAt: env.maxStartDate,
        decisions: [] as Array<string>,
      };

      return { _tag: "Quoted", quote };
    },
  };

  const httpAdapter = {
    toHttpResult: (domainResult: any): HttpResult => {
      switch (domainResult._tag) {
        case "Quoted":
          return { status: 200, body: domainResult.quote };
        case "ValidationFailed":
          return { status: 400, body: { errors: domainResult.errors } };
        case "NotFound":
          return { status: 404, body: { error: "NOT_FOUND" } };
        case "InvalidState":
          return { status: 409, body: { error: "INVALID_STATE" } };
        case "Timeout":
          return { status: 503, body: { error: "UPSTREAM_UNAVAILABLE" } };
        default:
          return { status: 500, body: { error: "UNEXPECTED" } };
      }
    },
  };

  return {
    execute: async (env: any, dto: any): Promise<HttpResult> => {
      const domainResult = workflow.handle(env, dto);
      const httpResult = httpAdapter.toHttpResult(domainResult);
      return httpResult;
    },
  };
};

const app = createApp(createTestLoadAdapter);

describe("PureScript sample /quotes endpoint", () => {
  it("returns 200 and a quote for a valid request", async () => {
    const response = await request(app).post("/quotes").send(baseBody);

    expect(response.status).toBe(200);
    expect(response.body).toHaveProperty("quoteReference");
    expect(response.body).toHaveProperty("price", 123.45);
  });

  it("returns 400 with validation errors for invalid request", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        customerId: "",
        productCode: "",
      });

    expect(response.status).toBe(400);
    expect(Array.isArray(response.body.errors)).toBe(true);
    expect(response.body.errors.length).toBeGreaterThanOrEqual(2);
  });

  it("treats non-ISO start dates as INVALID_FORMAT", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        startDate: "01-10-2026",
      });

    expect(response.status).toBe(400);
    expect(Array.isArray(response.body.errors)).toBe(true);

    const startDateError = response.body.errors.find(
      (e: { field: string; code: string }) => e.field === "startDate",
    );

    expect(startDateError).toBeDefined();
    expect(startDateError?.code).toBe("INVALID_FORMAT");
  });

  it("maps NOT_FOUND from downstream to 404", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        productCode: "NOT_FOUND",
      });

    expect(response.status).toBe(404);
    expect(response.body).toHaveProperty("error", "NOT_FOUND");
  });

  it("maps INVALID_STATE from downstream to 409", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        productCode: "INVALID_STATE",
      });

    expect(response.status).toBe(409);
    expect(response.body).toHaveProperty("error", "INVALID_STATE");
  });

  it("maps TIMEOUT from downstream to 503", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        productCode: "TIMEOUT",
      });

    expect(response.status).toBe(503);
    expect(response.body).toHaveProperty("error", "UPSTREAM_UNAVAILABLE");
  });
});
