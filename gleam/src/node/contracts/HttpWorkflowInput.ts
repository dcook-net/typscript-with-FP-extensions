import type { HttpResult } from "./HttpWorkflowOutput";

export type EnvDto = {
  today: string;
  today_year: number;
  max_start_date: string;
};

export type RiskDto = {
  postcode: string;
  vehicle_value: number;
  has_previous_claims: boolean;
};

export type RequestDto = {
  customer_id: string;
  product_code: string;
  start_date: string;
  date_of_birth: string;
  risk: RiskDto;
  promo_code: string;
  correlation_id: string;
};

export type ExecuteFn = (env: EnvDto, dto: RequestDto) => Promise<HttpResult>;
