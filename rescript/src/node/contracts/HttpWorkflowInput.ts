// TypeScript view of the ReScript HttpWorkflow boundary used by the Node / Express edge.
// In this sample the ReScript compiler emits .bs.js modules for the core workflow, but it
// does not generate these TypeScript contracts; we keep them by hand so server.ts can stay
// strongly typed at the language boundary. If the ReScript HttpWorkflow shape changes,
// these types need to be updated to match the compiled output. In a real system this
// contract could be generated from the ReScript source or build artefacts, but that is
// intentionally out of scope for this sample.
import type { HttpResult } from "./HttpWorkflowOutput";

export type EnvDto = {
  today: string;
  todayYear: number;
  maxStartDate: string;
};

export type RiskDto = {
  postcode: string;
  vehicleValue: number;
  hasPreviousClaims: boolean;
};

export type RequestDto = {
  customerId: string;
  productCode: string;
  startDate: string;
  dateOfBirth: string;
  risk: RiskDto;
  promoCode: string | undefined;
  correlationId: string;
};

export type ExecuteFn = (env: EnvDto, dto: RequestDto) => Promise<HttpResult>;
