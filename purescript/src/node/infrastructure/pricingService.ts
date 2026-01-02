export type PricingEnv = {
  maxStartDate: string;
};

export type PricingCommand = {
  customerId: string;
  productCode: string;
};

export type QuoteTypesModule = {
  DownstreamOk: new (quote: unknown) => unknown;
  DownstreamNotFound: { value: unknown };
  DownstreamInvalidState: { value: unknown };
  DownstreamTransportError: new (message: string) => unknown;
};

export type AffModule = {
  applicativeAff: {
    pure: <T>(value: T) => unknown;
  };
};

export const createCallPricingService = (
  env: PricingEnv,
  quoteTypes: QuoteTypesModule,
  aff: AffModule,
) =>
  (command: PricingCommand) => {
    const baseQuote = {
      status: "QUOTED",
      quoteReference: `PURESCRIPT-${command.customerId}-${command.productCode}`,
      price: 123.45,
      currency: "GBP",
      expiresAt: env.maxStartDate,
      decisions: [] as Array<string>,
    };

    if (command.productCode === "NOT_FOUND") {
      return aff.applicativeAff.pure(quoteTypes.DownstreamNotFound.value);
    }

    if (command.productCode === "INVALID_STATE") {
      return aff.applicativeAff.pure(quoteTypes.DownstreamInvalidState.value);
    }

    if (command.productCode === "TIMEOUT") {
      const error = new quoteTypes.DownstreamTransportError("Simulated timeout");
      return aff.applicativeAff.pure(error);
    }

    return aff.applicativeAff.pure(
      new quoteTypes.DownstreamOk(baseQuote),
    );
  };
