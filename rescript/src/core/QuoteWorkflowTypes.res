open QuoteTypes

type pricingCommand = {
  customerId: customerId,
  productCode: productCode,
}

type workflowStep =
  | Completed(domainResult)
  | NeedsPricing(pricingCommand)
