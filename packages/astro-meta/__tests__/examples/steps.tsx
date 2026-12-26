import { Step, StepContent, StepDescription, StepIndicator, StepTitle, StepTrigger, Steps } from '@refraction-ui/react-steps'

export const pressable = (
  <Steps orientation="horizontal">
    <Step status="completed">
      <StepIndicator status="completed">1</StepIndicator>
      <StepContent>
        <StepTitle as="h2">
          <StepTrigger>Account</StepTrigger>
        </StepTitle>
        <StepDescription>Sign in to get started.</StepDescription>
      </StepContent>
    </Step>
    <Step status="upcoming">
      <StepIndicator status="upcoming">2</StepIndicator>
      <StepContent>
        <StepTitle as="div">
          <StepTrigger disabled>Payment</StepTrigger>
        </StepTitle>
      </StepContent>
    </Step>
  </Steps>
)
