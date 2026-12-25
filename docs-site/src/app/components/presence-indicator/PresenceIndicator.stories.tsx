import type * as React from 'react'
import { PresenceIndicator } from '@refraction-ui/react-presence-indicator'
import { PresenceIndicatorExamples } from './examples'

const meta = { title: 'Data Display/PresenceIndicator' }
export default meta

export const Basic = {
  render: () => <PresenceIndicatorExamples section="basic" />,
}

export const Sizes = {
  render: () => (
    <div className="flex items-center gap-8">
      <div className="flex flex-col items-center gap-2.5">
        <PresenceIndicator status="online" size="sm" showLabel />
        <span className="text-xs text-muted-foreground font-medium">Small</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <PresenceIndicator status="online" size="md" showLabel />
        <span className="text-xs text-muted-foreground font-medium">Medium</span>
      </div>
      <div className="flex flex-col items-center gap-2.5">
        <PresenceIndicator status="online" size="lg" showLabel />
        <span className="text-xs text-muted-foreground font-medium">Large</span>
      </div>
    </div>
  ),
}

export const CustomLabel = {
  render: () => (
    <PresenceIndicator status="busy" label="In a meeting" showLabel />
  ),
}

const statuses = ['online', 'away', 'busy', 'dnd', 'offline'] as const
const sizes = ['sm', 'md', 'lg'] as const

/** Every status in every size, with and without words, and a label that has to wrap. */
export const Everything = {
  render: () => (
    <div className="space-y-3">
      {statuses.map((status) => (
        <div key={status} className="flex items-center gap-6">
          {sizes.map((size) => <PresenceIndicator key={size} status={status} size={size} />)}
          {sizes.map((size) => <PresenceIndicator key={size} status={status} size={size} showLabel />)}
        </div>
      ))}
      <div className="w-40">
        <PresenceIndicator status="busy" label="Presenting to the whole company" showLabel />
      </div>
    </div>
  ),
}

/** A brand's own presence, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-6"
      style={{
        '--rfr-presence-indicator-online-bg': 'hsl(var(--primary))',
        '--rfr-presence-indicator-away-bg': 'hsl(var(--primary) / 0.4)',
        '--rfr-presence-indicator-size': '0.5rem',
        '--rfr-presence-indicator-radius': '1px',
        '--rfr-presence-indicator-gap': '0.5rem',
        '--rfr-presence-indicator-fg': 'hsl(var(--foreground))',
        '--rfr-presence-indicator-font-size': '0.8125rem',
        '--rfr-presence-indicator-font-weight': '600',
      } as React.CSSProperties}
    >
      {statuses.map((status) => <PresenceIndicator key={status} status={status} showLabel />)}
    </div>
  ),
}
