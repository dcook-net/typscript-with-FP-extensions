open QuoteTypes

type pricingCommand = {
  customerId: string,
  productCode: string,
}

type workflowStep =
  | Completed(domainResult)
  | NeedsPricing(pricingCommand)
