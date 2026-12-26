import type * as React from 'react'
import { StatusBadge } from '@refraction-ui/react-status-badge'
import { LIVE_DOT_COLORS } from '@refraction-ui/react-live-dot'
import { StatusBadgeExamples } from './examples'

const meta = { title: 'Feedback/StatusBadge' }
export default meta

export const Basic = { render: () => <StatusBadgeExamples section="basic" /> }
export const DotColors = {
  render: () => <StatusBadgeExamples section="dot-colors" />,
}
export const Pulsing = { render: () => <StatusBadgeExamples section="pulsing" /> }
export const Icons = { render: () => <StatusBadgeExamples section="icons" /> }
export const Variants = {
  render: () => <StatusBadgeExamples section="variants" />,
}
export const SetupScreen = {
  render: () => <StatusBadgeExamples section="setup-screen" />,
}

const variants = ['outline', 'secondary', 'default', 'success', 'warning', 'destructive', 'tertiary', 'positive', 'caution', 'done'] as const

const Lock = () => (
  <svg viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth={1.75}>
    <path d="M5 7V5a3 3 0 0 1 6 0v2M3.500 7h9v6.500h-9z" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

/** Every variant with each mark, every dot colour, and a label that has to wrap. */
export const Everything = {
  render: () => (
    <div className="space-y-3">
      {variants.map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-3">
          <StatusBadge variant={variant} label={variant} />
          <StatusBadge variant={variant} label="Locked" icon={<Lock />} />
          <StatusBadge variant={variant} label="Checking…" pulsing />
        </div>
      ))}
      <div className="flex flex-wrap items-center gap-3">
        {LIVE_DOT_COLORS.map((color) => <StatusBadge key={color} label={color} dotColor={color} />)}
      </div>
      <div className="w-40">
        <StatusBadge label="Waiting for the second reviewer" dotColor="warning" />
      </div>
    </div>
  ),
}

/** A brand's own status badge: Badge's and LiveDot's custom properties, and its own few. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-3"
      style={{
        '--rfr-badge-radius': '4px',
        '--rfr-badge-outline-bg': 'hsl(var(--card))',
        '--rfr-badge-outline-border': 'hsl(var(--foreground) / 0.25)',
        '--rfr-badge-font-weight': '600',
        '--rfr-badge-font-size': '0.8125rem',
        '--rfr-badge-padding-x': '0.625rem',
        '--rfr-badge-padding-y': '0.25rem',
        '--rfr-status-badge-padding-start': '0.625rem',
        '--rfr-status-badge-gap': '0.5rem',
        '--rfr-status-badge-icon-size': '0.875rem',
        '--rfr-live-dot-radius': '1px',
      } as React.CSSProperties}
    >
      <StatusBadge label="Allowed" dotColor="success" />
      <StatusBadge label="Off" dotColor="muted" />
      <StatusBadge label="Locked" icon={<Lock />} />
    </div>
  ),
}
