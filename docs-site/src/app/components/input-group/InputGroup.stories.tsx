import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import {
  InputGroup,
  InputGroupAddon,
  InputGroupText,
  InputGroupButton,
} from '@refraction-ui/react-input-group'

const meta: Meta<typeof InputGroup> = {
  title: 'Inputs/InputGroup',
  component: InputGroup,
  args: {
    orientation: 'horizontal',
  },
  argTypes: {
    orientation: {
      control: 'radio',
      options: ['horizontal', 'vertical'],
    },
  },
}
export default meta

type Story = StoryObj<typeof InputGroup>

const longText = 'a-very-long-value-that-does-not-fit-into-the-room-between-the-parts'

const MailIcon = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="size-4">
    <rect width="20" height="16" x="2" y="4" rx="2" />
    <path d="m22 7-10 6L2 7" />
  </svg>
)

/** Every part in every place, every size of input and every state. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <div key={size} className="grid grid-cols-3 items-start gap-4">
          <InputGroup>
            <InputGroupText>$</InputGroupText>
            <Input size={size} aria-label="Amount" placeholder="0.00" />
            <InputGroupText>USD</InputGroupText>
          </InputGroup>
          <InputGroup>
            <InputGroupAddon>https://</InputGroupAddon>
            <Input size={size} aria-label="Address" defaultValue={longText} />
            <InputGroupAddon>.com</InputGroupAddon>
          </InputGroup>
          <InputGroup>
            <Input size={size} aria-label="Email" leadingIcon={MailIcon} placeholder="you@example.com" />
            <InputGroupButton>Subscribe</InputGroupButton>
          </InputGroup>
        </div>
      ))}
      <div className="grid grid-cols-3 items-start gap-4">
        <InputGroup>
          <InputGroupText>@</InputGroupText>
          <Input aria-label="Valid" validationState="valid" defaultValue="free-name" />
          <InputGroupButton>Claim</InputGroupButton>
        </InputGroup>
        <InputGroup>
          <InputGroupAddon>@</InputGroupAddon>
          <Input aria-label="Invalid" validationState="invalid" defaultValue="taken name" />
          <InputGroupButton>Claim</InputGroupButton>
        </InputGroup>
        <InputGroup>
          <InputGroupText>https://</InputGroupText>
          <Input aria-label="Read-only" readOnly value="example.com/invite" />
          <InputGroupButton>Copy</InputGroupButton>
        </InputGroup>
        <InputGroup>
          <InputGroupText>$</InputGroupText>
          <Input aria-label="Disabled" disabled defaultValue="12.00" />
          <InputGroupButton disabled>Pay</InputGroupButton>
        </InputGroup>
        <InputGroup>
          <Input aria-label="Two buttons" defaultValue="2" />
          <InputGroupButton aria-label="Less">−</InputGroupButton>
          <InputGroupButton aria-label="More">+</InputGroupButton>
        </InputGroup>
        <InputGroup>
          <InputGroupAddon>
            <input type="checkbox" defaultChecked aria-label="Use this rule" />
          </InputGroupAddon>
          <input aria-label="Plain input" placeholder="A plain input" />
          <Button>Add</Button>
        </InputGroup>
        <InputGroup>
          <Input aria-label="From" placeholder="From" />
          <Input aria-label="To" placeholder="To" />
        </InputGroup>
        <InputGroup orientation="vertical">
          <Input aria-label="First name" placeholder="First name" />
          <Input aria-label="Last name" placeholder="Last name" />
          <InputGroupButton orientation="vertical">Save</InputGroupButton>
        </InputGroup>
        <InputGroup orientation="vertical">
          <InputGroupAddon orientation="vertical">Card</InputGroupAddon>
          <Input aria-label="Card number" validationState="invalid" defaultValue="4242" />
          <InputGroupText>Ends in four digits</InputGroupText>
        </InputGroup>
      </div>
    </div>
  ),
}

/** A brand's own group, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="w-96"
      style={{
        '--rfr-input-group-radius': '999px',
        '--rfr-input-group-border-width': '2px',
        '--rfr-input-group-border': 'hsl(var(--foreground))',
        '--rfr-input-group-border-hover': 'hsl(var(--foreground))',
        '--rfr-input-group-shadow': 'none',
        '--rfr-input-group-padding-x': '1.25rem',
        '--rfr-input-group-button-bg': 'hsl(var(--foreground))',
        '--rfr-input-group-button-fg': 'hsl(var(--background))',
        '--rfr-input-group-button-bg-hover': 'hsl(var(--foreground)/0.85)',
        '--rfr-input-group-button-fg-hover': 'hsl(var(--background))',
        '--rfr-input-height': '3rem',
      } as React.CSSProperties}
    >
      <InputGroup>
        <InputGroupText>@</InputGroupText>
        <Input aria-label="Name" defaultValue="free-name" />
        <InputGroupButton>Claim</InputGroupButton>
      </InputGroup>
    </div>
  ),
}

export const Addons: Story = {
  render: (args) => (
    <div className="flex max-w-sm flex-col gap-4 w-full">
      <InputGroup {...args}>
        <InputGroupText>$</InputGroupText>
        <Input aria-label="Price" placeholder="0.00" inputMode="decimal" />
        <InputGroupText>USD</InputGroupText>
      </InputGroup>

      <InputGroup {...args}>
        <InputGroupAddon>@</InputGroupAddon>
        <Input aria-label="Username" placeholder="username" />
      </InputGroup>

      <InputGroup {...args}>
        <InputGroupText>https://</InputGroupText>
        <Input aria-label="Website" placeholder="example.com" />
      </InputGroup>
    </div>
  ),
}

export const Buttons: Story = {
  render: (args) => (
    <div className="flex max-w-sm flex-col gap-4 w-full">
      <InputGroup {...args}>
        <Input aria-label="Search" placeholder="Search…" type="search" />
        <InputGroupButton>Search</InputGroupButton>
      </InputGroup>

      <InputGroup {...args}>
        <Input aria-label="Email" placeholder="you@example.com" type="email" />
        <InputGroupButton>Subscribe</InputGroupButton>
      </InputGroup>
    </div>
  ),
}

export const Vertical: Story = {
  args: {
    orientation: 'vertical',
  },
  render: (args) => (
    <InputGroup {...args} className="max-w-sm w-full">
      <Input aria-label="First name" placeholder="First name" />
      <Input aria-label="Last name" placeholder="Last name" />
      <InputGroupButton orientation={args.orientation}>Save</InputGroupButton>
    </InputGroup>
  ),
}
