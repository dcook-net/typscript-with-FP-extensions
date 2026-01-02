// TypeScript view of the F# HttpWorkflow boundary used by the Node / Express edge.
// In this sample Fable emits JavaScript for HttpWorkflow.fs, but it does not generate
// these TypeScript contracts for us; we keep them by hand so server.ts can stay
// strongly typed at the language boundary. If the F# HttpWorkflow shape changes,
// these types need to be updated to match the compiled output.
import type { Async } from "../../../build/js/fable_modules/fable-library-js.4.28.0/AsyncBuilder.js";

import type { HttpResult } from "./HttpWorkflowOutput";

export type EnvDto = {
  Implementation: string;
  Today: string;
  TodayYear: number;
  MaxStartDate: string;
};

export type HttpRisk = {
  Postcode: string;
  VehicleValue: number;
  HasPreviousClaims: boolean;
};

export type HttpRequestDto = {
  CustomerId: string;
  ProductCode: string;
  StartDate: string;
  DateOfBirth: string;
  Risk: HttpRisk;
  PromoCode: string | undefined;
  CorrelationId: string;
};

export type ExecuteFn = (env: EnvDto, dto: HttpRequestDto) => Async<HttpResult>;
