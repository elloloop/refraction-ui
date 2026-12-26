import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'

const meta: Meta<typeof RadioGroup> = {
  title: 'Inputs/Radio',
  component: RadioGroup,
  parameters: {
    layout: 'centered',
  },
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof RadioGroup>

export const Default: Story = {
  render: () => (
    <RadioGroup defaultValue="email" name="contact">
      <RadioItem value="email">Email</RadioItem>
      <RadioItem value="phone">Phone</RadioItem>
    </RadioGroup>
  ),
}

export const Variants: Story = {
  render: () => (
    <RadioGroup defaultValue="email" name="contact-variants">
      <RadioItem value="email">Email</RadioItem>
      <RadioItem value="post" disabled>Post (not offered here)</RadioItem>
    </RadioGroup>
  ),
}

/** Muted words below the text. */
export const Descriptions: Story = {
  render: () => (
    <RadioGroup defaultValue="team" name="access" aria-label="Who can open this folder" className="max-w-xs">
      <RadioItem value="you" description="Nobody else can see that it exists.">Only you</RadioItem>
      <RadioItem value="team" description="The 12 people in Design can edit it, and everybody in the company can find it.">
        Your team
      </RadioItem>
      <RadioItem value="link" description="Turned off by your company." disabled>Anyone with the link</RadioItem>
    </RadioGroup>
  ),
}

const long = 'We write once a week, on Monday morning, with everything that changed in the projects you follow. Nothing is sent when nothing changed.'

/** Both directions, chosen and not, disabled, invalid, and text over more lines. */
export const Everything: Story = {
  render: () => (
    <div className="grid grid-cols-2 gap-12">
      <RadioGroup defaultValue="weekly" name="everything-column">
        <RadioItem value="daily">Daily</RadioItem>
        <RadioItem value="weekly" className="max-w-xs">{long}</RadioItem>
        <RadioItem value="never" disabled>Never (set by your company)</RadioItem>
      </RadioGroup>
      <RadioGroup defaultValue="b" name="everything-disabled" disabled>
        <RadioItem value="a">Off, group disabled</RadioItem>
        <RadioItem value="b">Chosen, group disabled</RadioItem>
      </RadioGroup>
      <RadioGroup defaultValue="md" name="everything-row" orientation="horizontal">
        <RadioItem value="sm">Small</RadioItem>
        <RadioItem value="md">Medium</RadioItem>
        <RadioItem value="lg">Large</RadioItem>
      </RadioGroup>
      <RadioGroup name="everything-none" orientation="horizontal">
        <RadioItem value="yes">Yes</RadioItem>
        <RadioItem value="no">No</RadioItem>
      </RadioGroup>
      <RadioGroup name="everything-invalid" aria-label="Invalid" aria-invalid defaultValue="post">
        <RadioItem value="post">Invalid, chosen</RadioItem>
        <RadioItem value="courier">Invalid, not chosen</RadioItem>
      </RadioGroup>
    </div>
  ),
}

/** A brand's own radio, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-radio-size': '1.25rem',
        '--rfr-radio-border': 'hsl(var(--foreground))',
        '--rfr-radio-border-width': '2px',
        '--rfr-radio-bg-checked': 'hsl(var(--foreground))',
        '--rfr-radio-bg-checked-hover': 'hsl(var(--foreground) / 0.85)',
        '--rfr-radio-dot-bg': 'hsl(var(--background))',
        '--rfr-radio-dot-size': '0.625rem',
        '--rfr-radio-gap': '0.75rem',
        '--rfr-radio-font-weight': '500',
      } as React.CSSProperties}
    >
      <RadioGroup defaultValue="standard" name="branded">
        <RadioItem value="standard">Standard delivery</RadioItem>
        <RadioItem value="express">Express delivery</RadioItem>
      </RadioGroup>
    </div>
  ),
}
