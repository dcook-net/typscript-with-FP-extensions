# WireMock pricing service stub

This directory contains a simple WireMock setup that simulates a downstream pricing HTTP service used by all FP samples.

## Running WireMock

1. Download a WireMock standalone JAR (e.g. `wiremock-standalone.jar`) from the official site:

   - https://wiremock.org/docs/download-and-installation/

2. Place the JAR in this directory as:

   - `wiremock/wiremock-standalone.jar`

3. Start WireMock:

   ```bash
   ./run-wiremock.sh
   ```

   This will start WireMock on `http://localhost:8081` using the mappings in `wiremock/mappings/`.

## Pricing API shape

The FP samples will call a single pricing endpoint:

- `POST /pricing/quote`
- Base URL: `http://localhost:8081`

Request body (conceptual):

```json
{
  "customerId": "cust-123",
  "productCode": "PRODUCT",
  "maxStartDate": "YYYY-MM-DD"
}
```

Success response:

```json
{
  "status": "QUOTED",
  "quoteReference": "WM-QUOTE",
  "price": 123.45,
  "currency": "GBP",
  "expiresAt": "2099-12-31",
  "decisions": []
}
```

Error behaviours are controlled by `productCode` in the request body and are defined in the mapping files:

- `NOT_FOUND`       → 404 with `{ "code": "NOT_FOUND" }`
- `INVALID_STATE`   → 409 with `{ "code": "INVALID_STATE" }`
- `TIMEOUT`         → 500 with `{ "code": "TIMEOUT" }`

The F#/Fable implementation maps these HTTP status codes into the existing `DownstreamOutcome` union, and the other language samples can do the same.
