import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { ShortcutBadge } from '@refraction-ui/react-keyboard-shortcut'
import { KeyboardShortcutExamples } from './examples'

const meta: Meta<typeof ShortcutBadge> = {
  title: 'Utilities/KeyboardShortcut',
  component: ShortcutBadge,
  args: {
    keys: ['Cmd', 'K'],
  },
  argTypes: {
    keys: { control: 'object' },
  },
}
export default meta

type Story = StoryObj<typeof ShortcutBadge>

export const Default: Story = {
  render: (args) => <ShortcutBadge {...args} />,
}

export const Commands: Story = { render: () => <KeyboardShortcutExamples section="basic" /> }

export const Listening: Story = { render: () => <KeyboardShortcutExamples section="listening" /> }

/** Hold Alt to see the keys. */
export const Hints: Story = { render: () => <KeyboardShortcutExamples section="hints" /> }

function Row({ label, keys, platform }: { label: string; keys: string[]; platform?: boolean }) {
  return (
    <div className="flex items-center justify-between gap-6 text-sm">
      <span>{label}</span>
      <ShortcutBadge keys={keys} platform={platform} />
    </div>
  )
}

/** One key, two and four, a named key, the keys of this platform, and badges in a line of text and on other fills. */
export const Everything: Story = {
  render: () => (
    <div className="max-w-md space-y-8">
      <div className="space-y-3">
        <Row label="Close" keys={['Escape']} platform={false} />
        <Row label="Save" keys={['Ctrl', 'S']} platform={false} />
        <Row label="Open the command palette" keys={['Ctrl', 'Shift', 'P']} platform={false} />
        <Row label="Take a picture of the screen" keys={['Ctrl', 'Alt', 'Shift', 'ArrowDown']} platform={false} />
        <Row label="Search, as this platform writes it" keys={['Meta', 'K']} />
      </div>
      <p className="text-sm leading-relaxed">
        Press <ShortcutBadge keys={['Ctrl', 'K']} platform={false} /> to search, or <ShortcutBadge keys={['?']} platform={false} /> to see every shortcut.
      </p>
      <div className="grid gap-3 sm:grid-cols-2">
        <div className="rounded-lg border border-border bg-card p-4"><Row label="On a card" keys={['Ctrl', 'K']} platform={false} /></div>
        <div className="rounded-lg bg-accent p-4 text-accent-foreground"><Row label="On an accent" keys={['Ctrl', 'K']} platform={false} /></div>
      </div>
    </div>
  ),
}

/** A brand's own badges, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-md space-y-3"
      style={
        {
          '--rfr-keyboard-shortcut-bg': 'hsl(var(--foreground))',
          '--rfr-keyboard-shortcut-fg': 'hsl(var(--background))',
          '--rfr-keyboard-shortcut-border': 'transparent',
          '--rfr-keyboard-shortcut-radius': '9999px',
          '--rfr-keyboard-shortcut-padding-x': '0.5rem',
          '--rfr-keyboard-shortcut-font-family': 'var(--font-mono)',
        } as React.CSSProperties
      }
    >
      <Row label="Save" keys={['Ctrl', 'S']} platform={false} />
      <Row label="Open the command palette" keys={['Ctrl', 'Shift', 'P']} platform={false} />
    </div>
  ),
}
