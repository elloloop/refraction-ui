import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { DeviceFrame } from '@refraction-ui/react-device-frame'
import { DeviceFrameExamples, TodayScreen, scaled } from './examples'

const meta: Meta<typeof DeviceFrame> = {
  title: 'Layout/DeviceFrame',
  component: DeviceFrame,
  argTypes: {
    device: {
      control: 'select',
      options: ['iphone', 'ipad', 'android-phone', 'android-tablet'],
    },
    orientation: { control: 'select', options: ['portrait', 'landscape'] },
  },
  args: {
    device: 'iphone',
  },
}

export default meta

type Story = StoryObj<typeof DeviceFrame>

export const IPhone: Story = {
  render: (args) => (
    <DeviceFrame {...args} style={scaled(0.5)}>
      <TodayScreen />
    </DeviceFrame>
  ),
}

export const IPad: Story = {
  args: { device: 'ipad' },
  render: (args) => (
    <DeviceFrame {...args} style={scaled(0.4)}>
      <TodayScreen tablet />
    </DeviceFrame>
  ),
}

export const Landscape: Story = { render: () => <DeviceFrameExamples section="landscape" /> }

/** Every device held both ways, and one with nothing on its screen. */
export const Everything: Story = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      {(['iphone', 'android-phone', 'ipad', 'android-tablet'] as const).map((device) =>
        (['portrait', 'landscape'] as const).map((orientation) => (
          <DeviceFrame
            key={`${device}-${orientation}`}
            device={device}
            orientation={orientation}
            style={scaled(device === 'iphone' || device === 'android-phone' ? 0.4 : 0.3)}
          >
            <TodayScreen turned={orientation === 'landscape'} tablet={device === 'ipad' || device === 'android-tablet'} />
          </DeviceFrame>
        )),
      )}
      <DeviceFrame device="iphone" aria-label="A phone with nothing on it" style={scaled(0.4)} />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex flex-wrap items-start gap-6"
      style={{
        '--rfr-device-frame-scale': '0.4',
        '--rfr-device-frame-border': 'hsl(var(--primary))',
        '--rfr-device-frame-border-width': '14px',
        '--rfr-device-frame-border-width-android-phone': '14px',
        '--rfr-device-frame-radius': '64px',
        '--rfr-device-frame-radius-android-phone': '40px',
        '--rfr-device-frame-shadow': 'none',
        '--rfr-device-frame-bg': 'hsl(var(--card))',
        '--rfr-device-frame-fg': 'hsl(var(--card-foreground))',
        '--rfr-device-frame-indicator-bg': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <DeviceFrame device="iphone">
        <TodayScreen />
      </DeviceFrame>
      <DeviceFrame device="android-phone">
        <TodayScreen />
      </DeviceFrame>
    </div>
  ),
}
