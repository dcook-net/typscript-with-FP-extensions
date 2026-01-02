module QT = QuoteTypes
open Validation
module QWT = QuoteWorkflowTypes

module QW = QuoteWorkflow

let completeWithDownstream = QW.mapDownstreamOutcome

let handleStep = (env: QW.env, dto: QT.requestDto): QWT.workflowStep => {
  switch QW.parseRequest(env, dto) {
  | Valid(validRequest) =>
    let command: QWT.pricingCommand = {
      customerId: validRequest.customerId,
      productCode: validRequest.productCode,
    }
    QWT.NeedsPricing(command)
  | Invalid(errors) =>
    errors
    ->QT.ValidationFailed
    ->QT.Error
    ->QWT.Completed
  }
}
