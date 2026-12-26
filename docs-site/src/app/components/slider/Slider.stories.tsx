import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Slider } from '@refraction-ui/react-slider'

const meta: Meta<typeof Slider> = {
  title: 'Inputs/Slider',
  component: Slider,
  parameters: {
    layout: 'centered',
  },
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof Slider>

export const Default: Story = {
  render: () => (
    <div className="w-80">
      <Slider aria-label="Brightness" defaultValue={40} />
    </div>
  ),
}

export const Variants: Story = {
  render: () => (
    <div className="w-80 space-y-6">
      <Slider aria-label="Volume, in steps of 25" defaultValue={75} step={25} />
      <Slider aria-label="Volume, disabled" defaultValue={75} disabled />
    </div>
  ),
}

/** From one end to the other, narrow, in a row with text, and disabled. */
export const Everything: Story = {
  render: () => (
    <div className="w-96 space-y-6 text-sm">
      {[0, 1, 50, 99, 100].map((value) => (
        <Slider key={value} aria-label={`At ${value}`} defaultValue={value} />
      ))}
      <Slider aria-label="Temperature" min={-20} max={40} step={0.5} defaultValue={18.5} />
      <Slider aria-label="Disabled" defaultValue={60} disabled />
      <div className="flex items-center gap-3">
        <span>Zoom</span>
        <Slider aria-label="Zoom" defaultValue={30} className="w-24" />
        <span className="tabular-nums text-muted-foreground">30%</span>
      </div>
    </div>
  ),
}

/** A brand's own slider, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="w-80 space-y-6"
      style={{
        '--rfr-slider-height': '2rem',
        '--rfr-slider-track-height': '1rem',
        '--rfr-slider-track-radius': '0.25rem',
        '--rfr-slider-track-bg': 'hsl(var(--foreground) / 0.15)',
        '--rfr-slider-track-bg-filled': 'hsl(var(--success))',
        '--rfr-slider-thumb-size': '1.5rem',
        '--rfr-slider-thumb-radius': '0.25rem',
        '--rfr-slider-thumb-border': 'hsl(var(--foreground))',
        '--rfr-slider-thumb-shadow': 'none',
      } as React.CSSProperties}
    >
      <Slider aria-label="Empty" defaultValue={0} />
      <Slider aria-label="Some" defaultValue={65} />
    </div>
  ),
}
