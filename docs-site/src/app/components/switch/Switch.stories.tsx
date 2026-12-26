import type * as React from 'react'
import { Switch } from '@refraction-ui/react-switch'
import { SwitchExamples } from './examples'

const meta = { title: 'Inputs/Switch' }
export default meta

export const Settings = { render: () => <SwitchExamples section="settings" /> }
export const Sizes = { render: () => <SwitchExamples section="sizes" /> }
export const States = { render: () => <SwitchExamples section="states" /> }

/** Every state in every size. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-[repeat(4,auto)] items-center gap-x-8 gap-y-4">
      {(['sm', 'default', 'lg'] as const).map((size) =>
        [false, true].map((disabled) =>
          [false, true].map((checked) => (
            <Switch
              key={`${size}-${disabled}-${checked}`}
              aria-label={[size, checked ? 'on' : 'off', disabled && 'disabled'].filter(Boolean).join(', ')}
              size={size}
              checked={checked}
              disabled={disabled}
            />
          )),
        ),
      )}
    </div>
  ),
}

/** A brand's own switch, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex items-center gap-6"
      style={{
        '--rfr-switch-width': '3rem',
        '--rfr-switch-height': '1.75rem',
        '--rfr-switch-gap': '4px',
        '--rfr-switch-radius': '0.5rem',
        '--rfr-switch-bg': 'hsl(var(--foreground) / 0.45)',
        '--rfr-switch-bg-hover': 'hsl(var(--foreground) / 0.55)',
        '--rfr-switch-bg-checked': 'hsl(var(--success))',
        '--rfr-switch-bg-checked-hover': 'hsl(var(--success) / 0.9)',
        '--rfr-switch-thumb-shadow': 'none',
      } as React.CSSProperties}
    >
      <Switch aria-label="Off" checked={false} />
      <Switch aria-label="On" checked />
    </div>
  ),
}
