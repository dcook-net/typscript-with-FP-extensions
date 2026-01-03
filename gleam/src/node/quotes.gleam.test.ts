import request from "supertest";
import dayjs from "dayjs";
import { app } from "./server";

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
  promoCode: null as string | null,
  correlationId: "corr-123",
};

describe("Gleam sample /quotes endpoint", () => {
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
    expect(response.body).toHaveProperty("errorCode", "VALIDATION_FAILED");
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
    expect(response.body).toHaveProperty("errorCode", "VALIDATION_FAILED");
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
    expect(response.body).toHaveProperty("errorCode", "NOT_FOUND");
  });

  it("maps INVALID_STATE from downstream to 409", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        productCode: "INVALID_STATE",
      });

    expect(response.status).toBe(409);
    expect(response.body).toHaveProperty("errorCode", "INVALID_STATE");
  });

  it("maps TIMEOUT from downstream to 503", async () => {
    const response = await request(app)
      .post("/quotes")
      .send({
        ...baseBody,
        productCode: "TIMEOUT",
      });

    expect(response.status).toBe(503);
    expect(response.body).toHaveProperty("errorCode", "UPSTREAM_UNAVAILABLE");
  });
});
