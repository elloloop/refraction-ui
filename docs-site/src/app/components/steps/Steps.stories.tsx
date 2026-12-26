import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
  StepTrigger,
  type StepsProps,
  type StepProps,
} from '@refraction-ui/react-steps'

const meta: Meta<typeof Steps> = {
  title: 'Navigation/Steps',
  component: Steps,
  argTypes: {
    orientation: { control: 'select', options: ['vertical', 'horizontal'] },
  },
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof Steps>

const Check = () => (
  <svg viewBox="0 0 16 16" width="16" height="16" fill="none" stroke="currentColor" strokeWidth={2} aria-hidden="true">
    <path d="M3.5 8.5 6.5 11.5 12.5 5" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

type Item = { title: string; description?: string }

const checkout: Item[] = [
  { title: 'Account', description: 'Sign in or create an account.' },
  { title: 'Shipping', description: 'Where should we deliver?' },
  { title: 'Payment', description: 'Pay by card or bank transfer.' },
  { title: 'Review', description: 'Check it all once more.' },
]

function Flow({ items, active, pressable = false, ...props }: { items: Item[]; active: number; pressable?: boolean } & StepsProps) {
  const statusOf = (index: number): StepProps['status'] =>
    index < active ? 'completed' : index === active ? 'active' : 'upcoming'
  return (
    <Steps {...props}>
      {items.map(({ title, description }, index) => (
        <Step key={title} status={statusOf(index)}>
          <StepIndicator status={statusOf(index)}>{index < active ? <Check /> : index + 1}</StepIndicator>
          <StepContent>
            <StepTitle>{pressable && index <= active ? <StepTrigger>{title}</StepTrigger> : title}</StepTitle>
            {description ? <StepDescription>{description}</StepDescription> : null}
          </StepContent>
        </Step>
      ))}
    </Steps>
  )
}

export const Default: Story = {
  args: { orientation: 'vertical' },
  render: (args) => <Flow items={checkout} active={1} {...args} />,
}

export const Variants: Story = {
  args: { orientation: 'horizontal' },
  render: (args) => <Flow items={checkout} active={1} {...args} />,
}

/** Both directions at the start, in the middle and at the end, long text and a narrow place. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-10">
      <div className="grid gap-8 sm:grid-cols-3">
        <Flow items={checkout} active={0} />
        <Flow items={checkout} active={2} />
        <Flow items={checkout} active={4} />
      </div>
      <Flow items={checkout} active={0} orientation="horizontal" />
      <Flow items={checkout} active={2} orientation="horizontal" />
      <Flow items={checkout.map(({ title }) => ({ title }))} active={4} orientation="horizontal" />
      <div className="grid gap-8 sm:grid-cols-2">
        <Flow
          items={[
            { title: 'Confirm the address where the parcel should arrive', description: 'A neighbour can take it in when nobody is at home. The courier leaves a note with the number of the house.' },
            { title: 'Pay' },
            { title: 'Track the parcel' },
          ]}
          active={0}
        />
        <div className="w-72">
          <Flow items={[{ title: 'Personal details' }, { title: 'Verification' }, { title: 'Done' }]} active={1} orientation="horizontal" />
        </div>
      </div>
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground">
        <Flow items={checkout.slice(0, 1)} active={0} />
      </div>
      <div className="grid gap-8 sm:grid-cols-2">
        <Flow items={checkout} active={1} pressable />
        <Flow items={checkout} active={2} orientation="horizontal" pressable />
      </div>
    </div>
  ),
}

/** A brand's own steps, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="grid gap-10 sm:grid-cols-[16rem_1fr]"
      style={{
        '--rfr-steps-indicator-size': '1.75rem',
        '--rfr-steps-indicator-radius': '6px',
        '--rfr-steps-indicator-border-width': '0px',
        '--rfr-steps-indicator-bg': 'hsl(var(--muted))',
        '--rfr-steps-indicator-bg-active': 'hsl(var(--foreground))',
        '--rfr-steps-indicator-fg-active': 'hsl(var(--background))',
        '--rfr-steps-indicator-bg-completed': 'hsl(var(--muted))',
        '--rfr-steps-indicator-fg-completed': 'hsl(var(--success-text))',
        '--rfr-steps-indicator-font-size': '0.75rem',
        '--rfr-steps-indicator-bg-hover': 'hsl(var(--foreground))',
        '--rfr-steps-indicator-bg-completed-hover': 'hsl(var(--accent))',
        '--rfr-steps-ring': 'hsl(var(--foreground))',
        '--rfr-steps-connector-width': '1px',
        '--rfr-steps-connector-bg-completed': 'hsl(var(--success-text))',
        '--rfr-steps-gap': '1.25rem',
      } as React.CSSProperties}
    >
      <Flow items={checkout} active={1} pressable />
      <Flow items={checkout} active={1} orientation="horizontal" pressable />
    </div>
  ),
}
