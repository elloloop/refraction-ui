import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Card } from '@refraction-ui/react-card'
import { HierarchyCanvas, type HierarchyOrientation } from '@refraction-ui/react-hierarchy-canvas'
import { HierarchyCanvasExample } from './examples'
const meta: Meta<typeof HierarchyCanvasExample> = {
  title: 'Data Display/HierarchyCanvas',
  component: HierarchyCanvasExample,
  parameters: { layout: 'padded' },
}
export default meta
type Story = StoryObj<typeof meta>
export const TopDown: Story = { args: { initialOrientation: 'vertical' } }
export const LeftToRight: Story = { args: { initialOrientation: 'horizontal' } }

const items = [
  { id: 'Product' },
  { id: 'Design', parentId: 'Product' },
  { id: 'Engineering', parentId: 'Product' },
  { id: 'Research', parentId: 'Product' },
  { id: 'Systems', parentId: 'Engineering' },
]
const geometry = { width: 120, height: 52, levelGap: 40, siblingGap: 16 }
const tree = (
  label: string,
  props: Partial<React.ComponentProps<typeof HierarchyCanvas>> & { orientation: HierarchyOrientation },
) => (
  <HierarchyCanvas
    role="group"
    aria-label={label}
    items={items}
    geometry={geometry}
    className="h-72 min-h-0 rounded-xl border border-border"
    renderItem={(id) => <Card className="flex h-full items-center justify-center text-sm font-medium">{id}</Card>}
    {...props}
  />
)

export const Everything: Story = {
  render: () => (
    <div className="grid gap-6 md:grid-cols-2">
      {tree('Top-down', { orientation: 'vertical' })}
      {tree('Left-to-right', { orientation: 'horizontal' })}
      {tree('Smaller, with sharp corners', {
        orientation: 'vertical',
        scale: 0.8,
        geometry: { ...geometry, cornerRadius: 0 },
      })}
      {tree('One card', { orientation: 'horizontal', items: items.slice(0, 1) })}
    </div>
  ),
}

export const Branded: Story = {
  render: () => (
    <div
      className="max-w-lg"
      style={
        {
          '--rfr-hierarchy-canvas-height': '18rem',
          '--rfr-hierarchy-canvas-min-height': '0px',
          '--rfr-hierarchy-canvas-line-fg': 'hsl(var(--primary))',
          '--rfr-hierarchy-canvas-line-opacity': '1',
          '--rfr-hierarchy-canvas-line-width': '2px',
        } as React.CSSProperties
      }
    >
      {tree('In a brand’s look', {
        orientation: 'vertical',
        className: 'rounded-2xl bg-muted',
        geometry: { ...geometry, cornerRadius: 16 },
      })}
    </div>
  ),
}
