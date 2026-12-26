import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Collapsible, CollapsibleTrigger, CollapsibleContent } from '@refraction-ui/react-collapsible'
import { Chevron, CollapsibleCard } from './examples'

const meta: Meta<typeof Collapsible> = {
  title: 'Layout/Collapsible',
  component: Collapsible,
  argTypes: {
    defaultOpen: { control: 'boolean' },
    open: { control: 'boolean' },
  },
  args: {},
}
export default meta

type Story = StoryObj<typeof Collapsible>

export const Basic: Story = {
  render: (args) => (
    <div className="max-w-md">
      <CollapsibleCard {...args} title="Delivery instructions">
        Leave the parcel with a neighbour when nobody is in.
      </CollapsibleCard>
    </div>
  ),
}

export const DefaultOpen: Story = {
  args: {
    defaultOpen: true,
  },
  render: (args) => (
    <div className="max-w-md">
      <CollapsibleCard {...args} title="Shipping address">
        221 Harbour Street
        <br />
        Flat 4, second floor
      </CollapsibleCard>
    </div>
  ),
}

function Files() {
  return (
    <Collapsible defaultOpen className="grid gap-2 text-sm">
      <div className="flex items-center justify-between gap-3">
        <p className="font-medium text-foreground">3 files changed</p>
        <CollapsibleTrigger className="inline-flex items-center gap-1 text-muted-foreground hover:text-foreground">
          Details
          <Chevron />
        </CollapsibleTrigger>
      </div>
      <p className="rounded-[var(--radius)] border border-border px-3 py-2 font-mono text-foreground">src/index.ts</p>
      <CollapsibleContent className="grid gap-2">
        {['src/theme.ts', 'README.md'].map((file) => (
          <p key={file} className="rounded-[var(--radius)] border border-border px-3 py-2 font-mono text-foreground">
            {file}
          </p>
        ))}
      </CollapsibleContent>
    </Collapsible>
  )
}

/** Closed, open and disabled in a card; a small trigger beside a title; and a trigger with no look of its own. */
export const Everything: Story = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-8 sm:grid-cols-2">
      <div className="grid gap-3">
        <CollapsibleCard title="Shipping address" defaultOpen>
          221 Harbour Street
          <br />
          Flat 4, second floor
        </CollapsibleCard>
        <CollapsibleCard title="Delivery instructions">Leave it with a neighbour.</CollapsibleCard>
        <CollapsibleCard title="Gift wrapping" disabled>
          Not for this order.
        </CollapsibleCard>
      </div>
      <Files />
      <Collapsible defaultOpen className="text-sm">
        <CollapsibleTrigger>Show the reason</CollapsibleTrigger>
        <CollapsibleContent className="pt-2 text-muted-foreground">
          The bank declined the card. Nothing has been charged.
        </CollapsibleContent>
      </Collapsible>
    </div>
  ),
}

/** The custom properties set the focus ring, the corners it follows and how long opening takes; the rest is what you put in it. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-md"
      style={
        {
          '--rfr-collapsible-ring': 'hsl(var(--success))',
          '--rfr-collapsible-duration': '400ms',
          '--rfr-collapsible-trigger-radius': '9999px',
          '--rfr-collapsible-trigger-bg-hover': 'hsl(var(--success)/0.12)',
          '--rfr-collapsible-disabled-opacity': '0.3',
          '--card-radius': '1.25rem',
        } as React.CSSProperties
      }
    >
      <div className="grid gap-3">
        <CollapsibleCard title="Shipping address" defaultOpen>
          221 Harbour Street
        </CollapsibleCard>
        <CollapsibleCard title="Gift wrapping" disabled>
          Not for this order.
        </CollapsibleCard>
      </div>
    </div>
  ),
}
