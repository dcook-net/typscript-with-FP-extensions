export type GleamList<T> = {
  toArray(): T[];
};

export type DecisionBody = {
  code: string;
  message: string;
};

export type ValidationErrorBody = {
  field: string;
  code: string;
  message: string;
};

export type HttpBody = {
  status: string;
  quote_reference: string;
  price: number;
  currency: string;
  expires_at: string;
  decisions: GleamList<DecisionBody>;
  error_code: string;
  message: string;
  errors: GleamList<ValidationErrorBody>;
};

export type HttpResult = {
  status: number;
  body: HttpBody;
};
