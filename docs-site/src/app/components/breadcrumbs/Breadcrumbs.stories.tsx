import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Breadcrumbs } from '@refraction-ui/react-breadcrumbs'

const meta: Meta<typeof Breadcrumbs> = {
  title: 'Navigation/Breadcrumbs',
  component: Breadcrumbs,
  argTypes: {
    pathname: { control: 'text' },
  },
}
export default meta
type Story = StoryObj<typeof Breadcrumbs>

export const Default: Story = {
  args: {
    pathname: '/docs/components/button',
  },
  render: (args) => <Breadcrumbs {...args} />
}

export const CustomLabels: Story = {
  args: {
    pathname: '/docs/components/button',
    labels: { docs: 'Documentation', components: 'UI Components' },
  },
  render: (args) => <Breadcrumbs {...args} />
}

export const ManualItems: Story = {
  args: {
    items: [
      { label: 'Home', href: '/' },
      { label: 'Products', href: '/products' },
      { label: 'Widgets', href: '/products/widgets' },
      { label: 'Blue Widget' },
    ],
  },
  render: (args) => <Breadcrumbs {...args} />
}

const trail = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Outdoor furniture', href: '/products/outdoor' },
  { label: 'Tables', href: '/products/outdoor/tables' },
  { label: 'Folding table' },
]

/** One step, a short and a shortened trail, other separators, and trails with too little room. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-6">
      <Breadcrumbs items={[{ label: 'Home' }]} />
      <Breadcrumbs pathname="/docs/components/button" />
      <Breadcrumbs items={trail} maxItems={3} />
      <Breadcrumbs items={trail} separator="›" />
      <Breadcrumbs items={trail} separator="→" />
      <div className="w-60 border-s border-border ps-4">
        <Breadcrumbs items={trail} />
      </div>
      <div className="w-60 border-s border-border ps-4">
        <Breadcrumbs
          items={[
            { label: 'Reports', href: '/reports' },
            { label: 'Quarterly results of every region and every product, compared' },
          ]}
        />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="grid gap-6"
      style={{
        '--rfr-breadcrumbs-font-size': '0.75rem',
        '--rfr-breadcrumbs-font-weight': '600',
        '--rfr-breadcrumbs-current-font-weight': '700',
        '--rfr-breadcrumbs-fg-hover': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-breadcrumbs-current-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-breadcrumbs-separator-fg': 'hsl(var(--primary))',
        '--rfr-breadcrumbs-gap': '0.75rem',
      } as React.CSSProperties}
    >
      <Breadcrumbs pathname="/docs/components/button" separator="•" />
      <Breadcrumbs items={trail} maxItems={3} separator="•" />
    </div>
  ),
}
