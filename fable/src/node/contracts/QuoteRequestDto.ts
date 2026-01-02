export type QuoteRequestDto = {
  customerId: string;
  productCode: string;
  startDate: string;
  dateOfBirth: string;
  risk: {
    postcode: string;
    vehicleValue: number;
    hasPreviousClaims: boolean;
  };
  promoCode?: string | null;
  correlationId: string;
};
