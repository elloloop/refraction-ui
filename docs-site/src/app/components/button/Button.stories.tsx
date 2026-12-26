import * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Button } from '@refraction-ui/react-button'

const meta: Meta<typeof Button> = {
  title: 'Inputs/Button',
  component: Button,
  argTypes: {
    variant: {
      control: 'select',
      options: ['default', 'primary', 'destructive', 'outline', 'secondary', 'soft', 'tertiary', 'ghost', 'link'],
    },
    size: {
      control: 'select',
      options: ['default', 'sm', 'lg', 'icon', 'xs', 'icon-sm', 'icon-xs'],
    },
    touchTarget: { control: 'boolean' },
    disabled: { control: 'boolean' },
    loading: { control: 'boolean' },
    loadingLabel: { control: 'text' },
    shortcut: { control: 'text' },
    children: { control: 'text' },
  },
}
export default meta
type Story = StoryObj<typeof Button>

export const Default: Story = {
  args: {
    variant: 'default',
    size: 'default',
    children: 'Save',
  },
  render: (args) => <Button {...args} />
}

/** A quiet tint of the brand colour. */
export const Soft: Story = {
  args: { variant: 'soft', children: 'Soft' },
  render: (args) => <Button {...args} />,
}

/** The brand's second colour. */
export const Tertiary: Story = {
  args: { variant: 'tertiary', children: 'Tertiary' },
  render: (args) => <Button {...args} />,
}

// An icon button whose hit area is extended to 44×44 CSS px.
export const TouchTarget: Story = {
  args: { size: 'icon-sm', variant: 'outline', touchTarget: true, 'aria-label': 'Star', children: '★' },
  render: (args) => <Button {...args} />,
}

function SavesFor2Seconds(props: React.ComponentProps<typeof Button>) {
  const [saving, setSaving] = React.useState(false)
  React.useEffect(() => {
    if (!saving) return
    const done = setTimeout(() => setSaving(false), 2000)
    return () => clearTimeout(done)
  }, [saving])
  return <Button {...props} loading={saving} onClick={() => setSaving(true)} />
}

/** Press them: neither changes its width, for the words of the second are no wider than its usual ones. */
export const Loading: Story = {
  render: () => (
    <div className="flex gap-3">
      <SavesFor2Seconds>Save changes</SavesFor2Seconds>
      <SavesFor2Seconds loadingLabel="Saving…">Save changes</SavesFor2Seconds>
    </div>
  ),
}

const variants = ['default', 'destructive', 'outline', 'secondary', 'soft', 'tertiary', 'ghost', 'link'] as const
const sizes = ['xs', 'sm', 'default', 'lg'] as const

const Star = () => (
  <svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true">
    <path d="m12 2 3 7 7 .6-5.300 4.700 1.600 7.200L12 17.700 5.700 21.500l1.600-7.200L2 9.600 9 9z" />
  </svg>
)

/** Every variant in every size and state. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-3">
      {variants.map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-3">
          {sizes.map((size) => <Button key={size} variant={variant} size={size}>{variant}</Button>)}
          <Button variant={variant}><Star />With icon</Button>
          <Button variant={variant} loading>Save</Button>
          <Button variant={variant} loading loadingLabel="Saving…">Save</Button>
          <Button variant={variant} disabled>Disabled</Button>
          <Button variant={variant} size="icon" aria-label="Star"><Star /></Button>
          <Button variant={variant} size="icon" loading aria-label="Star"><Star /></Button>
        </div>
      ))}
    </div>
  ),
}

/** A brand's own button, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex gap-3"
      style={{
        '--rfr-button-radius': '0px',
        '--rfr-button-height': '3rem',
        '--rfr-button-padding-x': '1.75rem',
        '--rfr-button-font-weight': '700',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-bg-hover': 'hsl(var(--foreground) / 0.85)',
        '--rfr-button-fg': 'hsl(var(--background))',
        '--rfr-button-border': 'hsl(var(--foreground))',
        '--rfr-button-border-width': '2px',
      } as React.CSSProperties}
    >
      <Button>Continue</Button>
      <Button variant="outline">Back</Button>
    </div>
  ),
}
