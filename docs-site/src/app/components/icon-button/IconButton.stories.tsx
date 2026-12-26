import type * as React from 'react'
import { IconButton, type IconButtonVariant } from '@refraction-ui/react-icon-button'
import { IconButtonExamples } from './examples'
import { BoldIcon, CloseIcon, MicOffIcon, SendIcon, SettingsIcon, TrashIcon } from './icons'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/IconButton' }
export default meta

export const Basic = { render: () => <IconButtonExamples section="basic" /> }
export const Variants = { render: () => <IconButtonExamples section="variants" /> }
export const Sizes = { render: () => <IconButtonExamples section="sizes" /> }
export const Toggle = { render: () => <IconButtonExamples section="toggle" /> }
export const TapTarget = { render: () => <IconButtonExamples section="tap-target" /> }
export const Disabled = { render: () => <IconButtonExamples section="disabled" /> }

const variants: IconButtonVariant[] = [
  'ghost',
  'outline',
  'secondary',
  'soft',
  'default',
  'tertiary',
  'destructive',
  'link',
]

/** Every variant in every size and state. */
export const Everything = {
  render: () => (
    <div className="space-y-3">
      {variants.map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-4">
          <span className="w-24 text-sm text-muted-foreground">{variant}</span>
          <IconButton variant={variant} icon={<SettingsIcon />} label="Settings, extra small" size="xs" />
          <IconButton variant={variant} icon={<SettingsIcon />} label="Settings, small" size="sm" />
          <IconButton variant={variant} icon={<SettingsIcon />} label="Settings" />
          <IconButton variant={variant} icon={<SettingsIcon />} label="Settings, 20 px icon" iconSize={20} />
          <IconButton variant={variant} icon={<BoldIcon />} label="Bold, off" pressed={false} />
          <IconButton variant={variant} icon={<BoldIcon />} label="Bold, on" pressed />
          <IconButton variant={variant} icon={<BoldIcon />} label="Bold, on, small" size="sm" pressed />
          <IconButton variant={variant} icon={<TrashIcon />} label="Delete, disabled" disabled />
          <IconButton variant={variant} icon={<BoldIcon />} label="Bold, on, disabled" pressed disabled />
        </div>
      ))}
    </div>
  ),
}

/** Round, larger and in the brand's own colour, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex items-center gap-3"
      style={{
        '--rfr-icon-button-radius': '9999px',
        '--rfr-icon-button-height': '3rem',
        '--rfr-icon-button-icon-size': '1.25rem',
        '--rfr-icon-button-ring': 'hsl(var(--foreground))',
        '--rfr-icon-button-bg-pressed': 'hsl(var(--foreground))',
        '--rfr-icon-button-fg-pressed': 'hsl(var(--background))',
        '--rfr-icon-button-shadow-pressed': 'none',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <IconButton icon={<CloseIcon />} label="Close" />
      <IconButton icon={<MicOffIcon />} label="Mute microphone" pressed />
      <IconButton icon={<SettingsIcon />} label="Settings" variant="outline" />
      <IconButton icon={<SendIcon />} label="Send" variant="default" />
    </div>
  ),
}
