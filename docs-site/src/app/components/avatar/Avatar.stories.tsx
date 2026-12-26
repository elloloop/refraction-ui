import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Avatar, AvatarImage, AvatarFallback } from '@refraction-ui/react-avatar'
import { AvatarExamples } from './examples'
import { portraits } from './portraits'

const meta: Meta<typeof Avatar> = {
  title: 'Data Display/Avatar',
  component: Avatar,
  argTypes: {
    size: {
      control: 'select',
      options: ['xs', 'sm', 'md', 'lg', 'xl'],
    },
    shape: {
      control: 'select',
      options: ['circle', 'square'],
    },
    presence: {
      control: 'select',
      options: [undefined, 'online', 'away', 'busy', 'dnd', 'offline'],
    },
  },
}
export default meta
type Story = StoryObj<typeof Avatar>

export const Default: Story = {
  args: { size: 'md' },
  render: (args) => (
    <div className="flex gap-4">
      <Avatar {...args}>
        <AvatarImage src={portraits.ada} alt="Ada Lovelace" />
        <AvatarFallback>JD</AvatarFallback>
      </Avatar>
      <Avatar {...args}>
        <AvatarFallback>JD</AvatarFallback>
      </Avatar>
    </div>
  )
}

export const FailedImage: Story = {
  args: { size: 'md' },
  render: (args) => (
    <Avatar {...args}>
      <AvatarImage src="data:image/png;base64,invalid" alt="User avatar" />
      <AvatarFallback>JD</AvatarFallback>
    </Avatar>
  ),
}

/** A presence dot on each status, every size and a square avatar. */
export const Presence: Story = {
  render: () => <AvatarExamples section="presence" />,
}

/** One avatar with presence, to try the controls on. */
export const PresencePlayground: Story = {
  args: { size: 'lg', shape: 'circle', presence: 'online', 'aria-label': 'Ada Lovelace' },
  render: (args) => (
    <Avatar {...args}>
      <AvatarFallback>AL</AvatarFallback>
    </Avatar>
  ),
}

const sizes = ['xs', 'sm', 'md', 'lg', 'xl'] as const
const statuses = ['online', 'away', 'busy', 'dnd', 'offline'] as const

/** Every size and shape with a photo, initials and one that failed, each with a presence dot. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-4">
      {(['circle', 'square'] as const).map((shape) =>
        sizes.map((size, i) => (
          <div key={`${shape}-${size}`} className="flex flex-wrap items-center gap-4">
            <Avatar size={size} shape={shape}>
              <AvatarImage src={portraits.ada} alt="Ada Lovelace" />
              <AvatarFallback>AL</AvatarFallback>
            </Avatar>
            <Avatar size={size} shape={shape}>
              <AvatarFallback>WM</AvatarFallback>
            </Avatar>
            <Avatar size={size} shape={shape}>
              <AvatarImage src="data:image/png;base64,invalid" alt="" />
              <AvatarFallback>GH</AvatarFallback>
            </Avatar>
            <Avatar size={size} shape={shape} presence={statuses[i]} aria-label="Alan Turing">
              <AvatarImage src={portraits.alan} alt="" />
              <AvatarFallback>AT</AvatarFallback>
            </Avatar>
            <Avatar size={size} shape={shape} presence={statuses[i]} aria-label="Edsger Dijkstra">
              <AvatarFallback>ED</AvatarFallback>
            </Avatar>
          </div>
        )),
      )}
    </div>
  ),
}

/** A brand's own avatar, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex items-center gap-4"
      style={{
        '--rfr-avatar-radius': '0.625rem',
        '--rfr-avatar-size': '2.75rem',
        '--rfr-avatar-bg': 'hsl(var(--primary))',
        '--rfr-avatar-fg': 'hsl(var(--primary-foreground))',
        '--rfr-avatar-font-size': '0.9375rem',
        '--rfr-avatar-font-weight': '700',
        '--rfr-avatar-border': 'transparent',
        '--rfr-avatar-presence-radius': '3px',
        '--rfr-presence-indicator-online-bg': 'hsl(var(--tertiary, var(--foreground)))',
      } as React.CSSProperties}
    >
      <Avatar presence="online" aria-label="Grace Hopper">
        <AvatarFallback>GH</AvatarFallback>
      </Avatar>
      <Avatar presence="away" aria-label="Katherine Johnson">
        <AvatarImage src={portraits.katherine} alt="" />
        <AvatarFallback>KJ</AvatarFallback>
      </Avatar>
      <Avatar>
        <AvatarFallback>ED</AvatarFallback>
      </Avatar>
    </div>
  ),
}
