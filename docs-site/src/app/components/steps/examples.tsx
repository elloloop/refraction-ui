'use client'

import * as React from 'react'
import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
  StepTrigger,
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

function PressableSteps() {
  const [current, setCurrent] = React.useState(2)
  return (
    <Steps orientation="horizontal">
      {['Account', 'Shipping', 'Payment', 'Review'].map((title, index) => {
        const status = index < current ? 'completed' : index === current ? 'active' : 'upcoming'
        return (
          <Step key={title} status={status}>
            <StepIndicator status={status}>{index < current ? <Check /> : index + 1}</StepIndicator>
            <StepContent>
              <StepTitle as="h3">
                {index <= current ? <StepTrigger onClick={() => setCurrent(index)}>{title}</StepTrigger> : title}
              </StepTitle>
            </StepContent>
          </Step>
        )
      })}
    </Steps>
  )
}

interface StepsExamplesProps {
  section: 'vertical' | 'horizontal' | 'pressable'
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

  if (section === 'pressable') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-8 text-card-foreground">
        <PressableSteps />
      </div>
    )
  }

  return null
}
