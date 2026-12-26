import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Button } from '@refraction-ui/react-button'
import {
  Callout,
  CalloutIcon,
  CalloutContent,
  CalloutTitle,
  CalloutDescription,
  CalloutAction,
} from '@refraction-ui/react-callout'

const meta: Meta<typeof Callout> = {
  title: 'Feedback/Callout',
  component: Callout,
  argTypes: {
    variant: {
      control: 'select',
      options: ['default', 'info', 'success', 'warning', 'destructive'],
    },
  },
  args: {
    variant: 'default',
  },
}
export default meta

type Story = StoryObj<typeof Callout>

export const Default: Story = {
  render: (args) => (
    <Callout {...args}>
      A neutral note to draw attention to supporting information.
    </Callout>
  ),
}

function CalendarIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="3" y="5" width="18" height="16" rx="2" />
      <path d="M3 10h18M8 3v4M16 3v4" />
    </svg>
  )
}

export const Composition: Story = {
  args: {
    variant: 'info',
  },
  render: (args) => (
    <Callout {...args}>
      <CalloutIcon>
        <CalendarIcon />
      </CalloutIcon>
      <CalloutContent>
        <CalloutTitle>Scheduled maintenance</CalloutTitle>
        <CalloutDescription>
          The dashboard will be unavailable on Sunday from 02:00 to 04:00 UTC while we
          upgrade our infrastructure.
        </CalloutDescription>
      </CalloutContent>
    </Callout>
  ),
}

const tones = [
  ['default', 'Good to know', 'Drafts are kept for thirty days.'],
  ['info', 'Scheduled maintenance', 'The dashboard will be unavailable on Sunday from 02:00 to 04:00 UTC while we upgrade our infrastructure.'],
  ['success', 'Domain verified', 'Mail sent from this workspace now carries your own domain.'],
  ['warning', 'Your trial ends in 3 days', 'Add a payment method to keep the projects your team works on.'],
  ['destructive', 'Payment failed', 'The card was declined. Update it before Friday to avoid an interruption.'],
] as const

const long = 'https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break-anywhere-and-goes-on.pdf'

/** Every tone as plain text and with a title; an icon of its own, and none; then long words in a narrow one. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      {tones.map(([variant, title, text]) => (
        <div key={variant} className="grid grid-cols-2 items-start gap-3">
          <Callout variant={variant}>{text}</Callout>
          <Callout variant={variant}>
            <CalloutContent>
              <CalloutTitle>{title}</CalloutTitle>
              <CalloutDescription>{text}</CalloutDescription>
            </CalloutContent>
          </Callout>
        </div>
      ))}
      <div className="grid max-w-xl grid-cols-2 items-start gap-3">
        <Callout variant="info" icon={<CalendarIcon />}>An icon of its own.</Callout>
        <Callout variant="info">
          <CalloutIcon><CalendarIcon /></CalloutIcon>
          <CalloutContent>A composed icon.</CalloutContent>
        </Callout>
        <Callout variant="info" icon={false}>Note: without an icon.</Callout>
        <Callout variant="info" asChild>
          <section>As a section.</section>
        </Callout>
        <Callout variant="info">
          <CalloutContent><CalloutTitle>Only a title</CalloutTitle></CalloutContent>
        </Callout>
        <Callout variant="info">
          <CalloutContent>
            <CalloutTitle>A title that is long enough to take two lines</CalloutTitle>
            <CalloutDescription>{long}</CalloutDescription>
          </CalloutContent>
        </Callout>
      </div>
    </div>
  ),
}

/** An action beside the text, beside one line, and below the text in a narrow callout. */
export const WithAction: Story = {
  render: () => (
    <div className="space-y-6">
      {['', 'max-w-80', 'max-w-56'].map((width) => (
        <div key={width} className={`${width} space-y-3`}>
          <Callout variant="warning">
            <CalloutContent>
              <CalloutTitle>Your trial ends in 3 days</CalloutTitle>
              <CalloutDescription>Choose a plan to keep your projects.</CalloutDescription>
            </CalloutContent>
            <CalloutAction>
              <Button size="sm" variant="outline">Not now</Button>
              <Button size="sm">Choose a plan</Button>
            </CalloutAction>
          </Callout>
          <Callout variant="success">
            <CalloutContent>The project was archived.</CalloutContent>
            <CalloutAction><Button size="sm" variant="outline">Undo</Button></CalloutAction>
          </Callout>
        </div>
      ))}
    </div>
  ),
}

/** A brand's own callout, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-callout-info-bg': 'hsl(var(--foreground))',
        '--rfr-callout-info-fg': 'hsl(var(--background))',
        '--rfr-callout-description-fg': 'hsl(var(--background))',
        '--rfr-callout-border-width': '0px',
        '--rfr-callout-radius': '0px',
        '--rfr-callout-padding-x': '1.5rem',
        '--rfr-callout-padding-y': '1.5rem',
        '--rfr-callout-gap': '1rem',
        '--rfr-callout-icon-size': '1.5rem',
        '--rfr-callout-font-size': '1rem',
        '--rfr-callout-title-font-weight': '700',
        '--rfr-callout-title-gap': '0.5rem',
      } as React.CSSProperties}
    >
      <Callout variant="info">
        <CalloutContent>
          <CalloutTitle>Scheduled maintenance</CalloutTitle>
          <CalloutDescription>The dashboard will be unavailable on Sunday.</CalloutDescription>
        </CalloutContent>
      </Callout>
    </div>
  ),
}
