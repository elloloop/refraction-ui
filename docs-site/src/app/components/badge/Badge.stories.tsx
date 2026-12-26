import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Badge } from '@refraction-ui/react-badge'

const meta: Meta<typeof Badge> = {
  title: 'Data Display/Badge',
  component: Badge,
  argTypes: {
    variant: {
      control: 'select',
      options: ['default', 'primary', 'secondary', 'destructive', 'outline', 'success', 'warning', 'tertiary', 'positive', 'caution', 'done'],
    },
    size: {
      control: 'select',
      options: ['sm', 'md'],
    },
    children: { control: 'text' },
  },
}
export default meta
type Story = StoryObj<typeof Badge>

export const Default: Story = {
  args: {
    variant: 'default',
    size: 'md',
    children: 'Badge Label',
  },
  render: (args) => <Badge {...args} />
}

export const Tertiary: Story = {
  args: { variant: 'tertiary', size: 'md', children: 'Tertiary' },
  render: (args) => <Badge {...args} />,
}

export const Positive: Story = {
  args: { variant: 'positive', size: 'md', children: 'Positive' },
  render: (args) => <Badge {...args} />,
}

export const Done: Story = {
  args: { variant: 'done', size: 'md', children: 'Done' },
  render: (args) => <Badge {...args} />,
}

const variants = ['default', 'secondary', 'outline', 'success', 'warning', 'destructive', 'tertiary', 'positive', 'caution', 'done'] as const

const Check = () => (
  <svg viewBox="0 0 16 16" width="12" height="12" fill="none" stroke="currentColor" strokeWidth={2} aria-hidden="true">
    <path d="M3 8.5 6.5 12 13 4.5" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

/** Every variant in every size, with an icon, as a link and beside other text. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-3">
      {variants.map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-3">
          <Badge variant={variant} size="sm">{variant}</Badge>
          <Badge variant={variant}>{variant}</Badge>
          <Badge variant={variant}><Check />Checked</Badge>
          <Badge variant={variant} asChild><a href="#badge">As a link</a></Badge>
          <Badge variant={variant}>8</Badge>
        </div>
      ))}
      <p className="flex items-center gap-2 text-sm">
        In a line of text <Badge variant="secondary" size="sm">Beta</Badge>
      </p>
      <div className="w-40">
        <Badge variant="outline">Waiting for the second reviewer</Badge>
      </div>
    </div>
  ),
}

/** A brand's own badge, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex flex-wrap gap-3"
      style={{
        '--rfr-badge-radius': '2px',
        '--rfr-badge-bg': 'hsl(var(--foreground))',
        '--rfr-badge-fg': 'hsl(var(--background))',
        '--rfr-badge-border-width': '1.5px',
        '--rfr-badge-outline-border': 'hsl(var(--foreground))',
        '--rfr-badge-success-bg': 'hsl(var(--muted))',
        '--rfr-badge-success-fg': 'hsl(var(--success-text))',
        '--rfr-badge-destructive-bg': 'hsl(var(--muted))',
        '--rfr-badge-destructive-fg': 'hsl(var(--destructive-text))',
        '--rfr-badge-font-weight': '700',
        '--rfr-badge-padding-x': '0.5rem',
        '--rfr-badge-padding-y': '0.1875rem',
      } as React.CSSProperties}
    >
      <Badge>New</Badge>
      <Badge variant="outline">Limited</Badge>
      <Badge variant="success">In stock</Badge>
      <Badge variant="destructive">Sold out</Badge>
    </div>
  ),
}
