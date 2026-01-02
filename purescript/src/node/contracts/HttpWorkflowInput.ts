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
  promoCode?: string | null;
  correlationId: string;
};

export type ExecuteFn = (env: EnvDto, dto: RequestDto) => Promise<HttpResult>;

export type HttpAdapterModule = {
  execute: ExecuteFn;
};
