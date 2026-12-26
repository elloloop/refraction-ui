import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Checkbox } from '@refraction-ui/react-checkbox'

const meta: Meta<typeof Checkbox> = {
  title: 'Inputs/Checkbox',
  component: Checkbox,
  argTypes: {
    checked: { control: 'radio', options: [true, false, 'indeterminate'] },
    disabled: { control: 'boolean' },
    size: { control: 'radio', options: ['sm', 'default', 'lg'] },
  },
  args: {
    checked: false,
    disabled: false,
    size: 'default',
  },
}
export default meta

type Story = StoryObj<typeof Checkbox>

export const Default: Story = {
  render: (args) => (
    <div className="flex items-center gap-2">
      <Checkbox {...args} />
      <span className="text-sm font-medium">Accept terms and conditions</span>
    </div>
  ),
}

export const States: Story = {
  render: (args) => (
    <div className="flex flex-wrap items-center gap-8">
      <div className="flex flex-col items-center gap-2.5">
        <Checkbox {...args} checked={false} />
        <span className="text-xs text-muted-foreground font-medium">Unchecked</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <Checkbox {...args} checked={true} />
        <span className="text-xs text-muted-foreground font-medium">Checked</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <Checkbox {...args} checked="indeterminate" />
        <span className="text-xs text-muted-foreground font-medium">Indeterminate</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <Checkbox {...args} disabled checked={false} />
        <span className="text-xs text-muted-foreground font-medium">Disabled</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <Checkbox {...args} disabled checked={true} />
        <span className="text-xs text-muted-foreground font-medium">Disabled Checked</span>
      </div>
    </div>
  ),
}

const sizes = ['sm', 'default', 'lg'] as const
const states = [
  ['Off', false],
  ['On', true],
  ['Mixed', 'indeterminate'],
] as const

/** Every state in every size. */
export const Everything: Story = {
  render: () => (
    <div className="grid grid-cols-[repeat(6,auto)] items-center gap-x-8 gap-y-4 text-sm">
      {sizes.map((size) =>
        [false, true].map((disabled) =>
          states.map(([name, checked]) => (
            <label key={`${size}-${disabled}-${name}`} className="flex items-center gap-2">
              <Checkbox size={size} checked={checked} disabled={disabled} />
              {disabled ? `${name}, disabled` : name}
            </label>
          )),
        ),
      )}
    </div>
  ),
}

/** Terms that nobody agreed to, ticked and not. */
export const Invalid: Story = {
  render: () => (
    <div className="flex items-center gap-8 text-sm">
      {states.map(([name, checked]) => (
        <label key={name} className="flex items-center gap-2">
          <Checkbox aria-invalid checked={checked} />
          {name}
        </label>
      ))}
    </div>
  ),
}

/** A brand's own checkbox, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex items-center gap-8 text-sm"
      style={{
        '--rfr-checkbox-size': '1.25rem',
        '--rfr-checkbox-radius': 'var(--radius-pill, 9999px)',
        '--rfr-checkbox-border': 'hsl(var(--foreground))',
        '--rfr-checkbox-border-width': '2px',
        '--rfr-checkbox-bg-checked': 'hsl(var(--foreground))',
        '--rfr-checkbox-bg-checked-hover': 'hsl(var(--foreground) / 0.85)',
        '--rfr-checkbox-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      {states.map(([name, checked]) => (
        <label key={name} className="flex items-center gap-2">
          <Checkbox checked={checked} />
          {name}
        </label>
      ))}
    </div>
  ),
}
