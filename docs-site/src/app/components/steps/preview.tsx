import type * as React from 'react'
import { Step, StepContent, StepDescription, StepIndicator, StepTitle, Steps } from '@refraction-ui/react-steps'
import { Glyph } from '../cast'

const STEPS = [
  { status: 'completed', title: 'Basket', description: '3 things' },
  { status: 'completed', title: 'Address', description: 'Harbour Lane 4' },
  { status: 'active', title: 'Delivery', description: 'Pick a day' },
  { status: 'upcoming', title: 'Payment', description: 'Card or bank' },
] as const

const list = (steps: readonly (typeof STEPS)[number][], first: number) =>
  steps.map(({ status, title, description }, index) => (
    <Step key={title} status={status}>
      <StepIndicator status={status}>
        {status === 'completed' ? <Glyph name="check" /> : first + index}
      </StepIndicator>
      <StepContent>
        <StepTitle>{title}</StepTitle>
        <StepDescription>{description}</StepDescription>
      </StepContent>
    </Step>
  ))

/** What the components page shows for Steps: across on a wide stage, down on a narrow one. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-5 @md:px-6 @md:py-7">
      <Steps orientation="horizontal" className="hidden w-full @md:flex">
        {list(STEPS, 1)}
      </Steps>
      <Steps className="@md:hidden" style={{ '--rfr-steps-gap': '0.875rem' } as React.CSSProperties}>
        {list(STEPS.slice(1), 2)}
      </Steps>
    </div>
  )
}
