'use client'

import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
} from '@refraction-ui/react-steps'

function Check() {
  return (
    <svg viewBox="0 0 16 16" width="16" height="16" fill="none" stroke="currentColor" strokeWidth={2} aria-hidden="true">
      <path d="M3.5 8.5 6.5 11.5 12.5 5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

const checkoutSteps = [
  {
    status: 'completed' as const,
    indicator: <Check />,
    title: 'Account',
    description: 'Sign in or create an account to get started.',
  },
  {
    status: 'active' as const,
    indicator: '2',
    title: 'Shipping',
    description: 'Where should we deliver your order?',
  },
  {
    status: 'upcoming' as const,
    indicator: '3',
    title: 'Payment',
    description: 'Review your order and pay securely.',
  },
]

interface StepsExamplesProps {
  section: 'vertical' | 'horizontal'
}

export function StepsExamples({ section }: StepsExamplesProps) {
  if (section === 'vertical') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-8 text-card-foreground">
        <Steps orientation="vertical">
          {checkoutSteps.map((step) => (
            <Step key={step.title} status={step.status}>
              <StepIndicator status={step.status}>{step.indicator}</StepIndicator>
              <StepContent>
                <StepTitle>{step.title}</StepTitle>
                <StepDescription>{step.description}</StepDescription>
              </StepContent>
            </Step>
          ))}
        </Steps>
      </div>
    )
  }

  if (section === 'horizontal') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-8 text-card-foreground">
        <Steps orientation="horizontal">
          {checkoutSteps.map((step) => (
            <Step key={step.title} status={step.status}>
              <StepIndicator status={step.status}>{step.indicator}</StepIndicator>
              <StepContent>
                <StepTitle>{step.title}</StepTitle>
              </StepContent>
            </Step>
          ))}
        </Steps>
      </div>
    )
  }

  return null
}
