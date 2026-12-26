import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Input } from '@refraction-ui/react-input'

const meta: Meta<typeof Input> = {
  title: 'Inputs/Input',
  component: Input,
  parameters: {
    layout: 'centered',
  },
  args: {
    type: 'text',
    placeholder: 'Enter text',
    disabled: false,
    readOnly: false,
    required: false,
    size: 'default',
  },
  argTypes: {
    type: { 
      control: 'select',
      options: ['text', 'email', 'password', 'number', 'search', 'url', 'tel'] 
    },
    size: {
      control: 'select',
      options: ['sm', 'default', 'lg']
    },
    disabled: { control: 'boolean' },
    readOnly: { control: 'boolean' },
    required: { control: 'boolean' },
    placeholder: { control: 'text' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  render: (args) => (
    <div className="w-80">
      <Input {...args} />
    </div>
  ),
}

export const Invalid: Story = {
  render: (args) => (
    <div className="w-80 space-y-2">
      <Input {...args} aria-invalid={true} />
      <p className="text-xs text-destructive-text">This field has a validation error.</p>
    </div>
  ),
  args: {
    placeholder: 'Invalid input',
  }
}

const MailIcon = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <rect width="20" height="16" x="2" y="4" rx="2" />
    <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
  </svg>
)

const longText = 'A value that is much longer than the room there is for it in this field'
const sizes = ['sm', 'default', 'lg'] as const

/** Every size in every state. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      {sizes.map((size) => (
        <div key={size} className="grid grid-cols-4 gap-4">
          <Input size={size} aria-label="Empty" placeholder="Placeholder" />
          <Input size={size} aria-label="Filled" defaultValue="Ada Lovelace" />
          <Input size={size} aria-label="Long value" defaultValue={longText} />
          <Input size={size} aria-label="Long placeholder" placeholder={longText} />
          <Input size={size} aria-label="Leading icon" leadingIcon={<MailIcon />} placeholder="you@example.com" />
          <Input size={size} aria-label="Valid" validationState="valid" defaultValue="ada@example.com" />
          <Input size={size} aria-label="Valid with icon" validationState="valid" leadingIcon={<MailIcon />} defaultValue={longText} />
          <Input size={size} aria-label="Trailing icon" trailingIcon={<MailIcon />} defaultValue={longText} />
          <Input size={size} aria-label="Valid with both icons" validationState="valid" leadingIcon={<MailIcon />} trailingIcon={<MailIcon />} defaultValue={longText} />
          <Input size={size} aria-label="Invalid" validationState="invalid" defaultValue="ada@" />
          <Input size={size} aria-label="Marked invalid" aria-invalid placeholder="Required" />
          <Input size={size} aria-label="Read-only" readOnly value="Read-only value" />
          <Input size={size} aria-label="Read-only and empty" readOnly placeholder="Nothing here yet" />
          <Input size={size} aria-label="Disabled" disabled defaultValue="Disabled value" />
          <Input size={size} aria-label="Disabled with icon" disabled leadingIcon={<MailIcon />} placeholder="Disabled" />
          <Input size={size} aria-label="Password" type="password" defaultValue="correct horse" />
          <Input size={size} aria-label="Number" type="number" defaultValue={42} />
          <Input size={size} aria-label="File" type="file" />
        </div>
      ))}
    </div>
  ),
}

/** A brand's own input, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex w-[36rem] gap-3"
      style={{
        '--rfr-input-radius': '0px',
        '--rfr-input-height': '3rem',
        '--rfr-input-padding-x': '1rem',
        '--rfr-input-font-size': '1rem',
        '--rfr-input-border': 'hsl(var(--foreground))',
        '--rfr-input-border-hover': 'hsl(var(--primary-text, var(--primary)))',
        '--rfr-input-border-width': '2px',
        '--rfr-input-shadow': 'none',
      } as React.CSSProperties}
    >
      <Input aria-label="Email" leadingIcon={<MailIcon />} defaultValue="ada@example.com" />
      <Input aria-label="Coupon" placeholder="Coupon" />
    </div>
  ),
}
