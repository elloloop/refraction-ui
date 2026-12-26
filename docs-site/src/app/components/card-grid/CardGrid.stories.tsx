import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Card, CardDescription, CardHeader, CardTitle } from '@refraction-ui/react-card'
import { CardGrid } from '@refraction-ui/react-card-grid'

const meta: Meta<typeof CardGrid> = {
  title: 'Data Display/CardGrid',
  component: CardGrid,
  argTypes: {
    columns: { control: { type: 'number', min: 1, max: 6 } },
  },
  args: {
    columns: 3,
  },
}
export default meta

type Story = StoryObj<typeof CardGrid>

const cards = [
  { title: 'Analytics', body: 'Track engagement across every surface in real time.' },
  { title: 'Automation', body: 'Wire up workflows without writing glue code.' },
  { title: 'Integrations', body: 'Connect the tools your team already uses.' },
  { title: 'Security', body: 'SSO, audit logs, and fine-grained permissions.' },
  { title: 'Billing', body: 'Usage-based pricing with transparent invoices.' },
  { title: 'Support', body: 'Talk to a human whenever you get stuck.' },
]

function Cards({ count = cards.length }: { count?: number }) {
  return (
    <>
      {cards.slice(0, count).map((c) => (
        <Card key={c.title}>
          <CardHeader>
            <CardTitle>{c.title}</CardTitle>
            <CardDescription>{c.body}</CardDescription>
          </CardHeader>
        </Card>
      ))}
    </>
  )
}

export const Default: Story = {
  render: (args) => (
    <CardGrid {...args}>
      <Cards />
    </CardGrid>
  ),
}

export const TwoColumns: Story = {
  args: {
    columns: 2,
  },
  render: (args) => (
    <CardGrid {...args}>
      <Cards />
    </CardGrid>
  ),
}

/** Other numbers of columns, fewer cards than columns, little room, and a caller's own grid. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-8">
      <CardGrid>
        <Cards count={3} />
      </CardGrid>
      <CardGrid columns={2}>
        <Cards count={2} />
      </CardGrid>
      <CardGrid columns={1}>
        <Cards count={1} />
      </CardGrid>
      <CardGrid columns={3}>
        <Cards count={2} />
      </CardGrid>
      <div className="max-w-xs">
        <CardGrid columns={3}>
          <Cards count={2} />
        </CardGrid>
      </div>
      <CardGrid className="grid grid-cols-2 gap-2">
        <Cards count={2} />
      </CardGrid>
    </div>
  ),
}

/** Another rhythm, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <CardGrid
      style={{
        '--rfr-card-grid-gap': '1px',
        '--rfr-card-grid-min-width': '11rem',
        '--rfr-card-radius': '0px',
        '--rfr-card-shadow': 'none',
        '--rfr-card-border-width': '0px',
        '--rfr-card-bg': 'hsl(var(--secondary))',
        '--rfr-card-description-fg': 'hsl(var(--secondary-foreground))',
        '--rfr-card-padding': '1.25rem',
      } as React.CSSProperties}
    >
      <Cards />
    </CardGrid>
  ),
}
