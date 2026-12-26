import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Pagination } from '@refraction-ui/react-pagination'

const meta: Meta<typeof Pagination> = {
  title: 'Navigation/Pagination',
  component: Pagination,
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof Pagination>

export const Default: Story = {
  args: { defaultPage: 1, totalPages: 5 },
}

export const Truncated: Story = {
  args: { defaultPage: 12, totalPages: 24 },
}

/** Every page at an end and in the middle, more neighbours, disabled, own controls, and too little room. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-6">
      <Pagination page={1} totalPages={1} />
      <Pagination page={1} totalPages={5} />
      <Pagination page={5} totalPages={5} />
      <Pagination page={12} totalPages={24} />
      <Pagination page={12} totalPages={24} siblingCount={2} />
      <Pagination page={12} totalPages={24} boundaryCount={2} />
      <Pagination page={1024} totalPages={2048} />
      <Pagination page={2} totalPages={5} previousLabel="Newer" nextLabel="Older" />
      <Pagination page={2} totalPages={5} previousLabel={null} nextLabel={null} />
      <Pagination page={2} totalPages={5} showControls={false} />
      <Pagination page={3} totalPages={5} disabled />
      <div className="w-64 border-s border-border ps-4">
        <Pagination page={12} totalPages={24} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-pagination-gap': '0.5rem',
        '--rfr-pagination-height': '2.25rem',
        '--rfr-pagination-padding-x': '0.5rem',
        '--rfr-button-radius': '9999px',
        '--rfr-button-outline-bg': 'transparent',
        '--rfr-button-border': 'transparent',
        '--rfr-button-shadow': 'none',
        '--rfr-button-font-weight': '600',
        '--rfr-pagination-current-bg': 'hsl(var(--foreground))',
        '--rfr-pagination-current-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <Pagination defaultPage={12} totalPages={24} />
    </div>
  ),
}
