import type * as React from 'react'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { GridIcon, ListIcon } from './icons'
import { SegmentedControlExamples } from './examples'

const meta = { title: 'Inputs/SegmentedControl' }
export default meta

export const Basic = {
  render: () => <SegmentedControlExamples section="basic" />,
}
export const Sizes = {
  render: () => <SegmentedControlExamples section="sizes" />,
}
export const Icons = {
  render: () => <SegmentedControlExamples section="icons" />,
}

/** Both sizes: chosen first and last, with icons, with a disabled item, stretched, and too long for its place. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 items-start gap-8">
      {(['md', 'sm'] as const).map((size) => (
        <div key={size} className="space-y-4">
          {['day', 'month'].map((value) => (
            <div key={value}>
              <SegmentedControl aria-label={`Range, ${value}`} size={size} defaultValue={value}>
                <SegmentedControlItem value="day">Day</SegmentedControlItem>
                <SegmentedControlItem value="week">Week</SegmentedControlItem>
                <SegmentedControlItem value="month">Month</SegmentedControlItem>
              </SegmentedControl>
            </div>
          ))}
          <div>
            <SegmentedControl aria-label="Layout" size={size} defaultValue="list">
              <SegmentedControlItem value="list"><ListIcon />List</SegmentedControlItem>
              <SegmentedControlItem value="grid"><GridIcon />Grid</SegmentedControlItem>
              <SegmentedControlItem value="map" disabled>Map</SegmentedControlItem>
            </SegmentedControl>
          </div>
          <SegmentedControl aria-label="Stretched" size={size} defaultValue="open" className="w-full">
            <SegmentedControlItem value="open">Open</SegmentedControlItem>
            <SegmentedControlItem value="closed">Closed</SegmentedControlItem>
          </SegmentedControl>
          <div className="w-60">
            <SegmentedControl aria-label="Too long" size={size} defaultValue="a">
              <SegmentedControlItem value="a">Assigned to me</SegmentedControlItem>
              <SegmentedControlItem value="b">Waiting for review</SegmentedControlItem>
              <SegmentedControlItem value="c">Everything</SegmentedControlItem>
            </SegmentedControl>
          </div>
        </div>
      ))}
    </div>
  ),
}

/** A brand's own segmented control, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-segmented-control-bg': 'hsl(var(--primary) / 0.2)',
        '--rfr-segmented-control-radius': 'var(--radius-pill, 9999px)',
        '--rfr-segmented-control-gap': '0',
        '--rfr-segmented-control-item-height': '2.25rem',
        '--rfr-segmented-control-item-padding-x': '1.25rem',
        '--rfr-segmented-control-item-fg': 'hsl(var(--foreground))',
        '--rfr-segmented-control-item-bg-checked': 'hsl(var(--primary))',
        '--rfr-segmented-control-item-fg-checked': 'hsl(var(--primary-foreground))',
        '--rfr-segmented-control-item-border-checked': 'transparent',
        '--rfr-segmented-control-item-shadow-checked': 'none',
      } as React.CSSProperties}
    >
      <SegmentedControl aria-label="Billing" defaultValue="yearly">
        <SegmentedControlItem value="monthly">Monthly</SegmentedControlItem>
        <SegmentedControlItem value="yearly">Yearly</SegmentedControlItem>
      </SegmentedControl>
    </div>
  ),
}
