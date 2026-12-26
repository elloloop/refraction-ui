import type * as React from 'react'
import { StatusIndicator } from '@refraction-ui/react-status-indicator'
import { StatusIndicatorExamples } from './examples'

const meta = { title: 'Data Display/StatusIndicator' }
export default meta

export const Basic = { render: () => <StatusIndicatorExamples section="basic" /> }
export const ChildrenAsLabel = {
  render: () => <StatusIndicatorExamples section="children" />,
}
export const DotOnly = {
  render: () => <StatusIndicatorExamples section="show-label" />,
}

const types = ['success', 'warning', 'error', 'info', 'pending', 'neutral'] as const

/** Every status, still, pulsing and as a dot alone, and a label that has to wrap. */
export const Everything = {
  render: () => (
    <div className="space-y-3">
      {types.map((type) => (
        <div key={type} className="flex items-center gap-8">
          <StatusIndicator type={type} pulse={false} />
          <StatusIndicator type={type} label="Pulsing" pulse />
          <StatusIndicator type={type} label={`${type}, a dot alone`} showLabel={false} pulse={false} />
        </div>
      ))}
      <div className="w-48">
        <StatusIndicator type="warning">Search is slower than usual while the index is rebuilt</StatusIndicator>
      </div>
      <div className="w-40">
        <StatusIndicator type="info">
          <strong className="font-medium text-foreground">Network</strong> is back
        </StatusIndicator>
      </div>
    </div>
  ),
}

/** A brand's own status, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-6"
      style={{
        '--rfr-status-indicator-size': '0.75rem',
        '--rfr-status-indicator-radius': '3px',
        '--rfr-status-indicator-gap': '0.625rem',
        '--rfr-status-indicator-fg': 'hsl(var(--foreground))',
        '--rfr-status-indicator-font-size': '0.9375rem',
        '--rfr-status-indicator-font-weight': '600',
        '--rfr-status-indicator-success-bg': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <StatusIndicator type="success" label="On air" />
      <StatusIndicator type="neutral" label="Off air" />
      <StatusIndicator type="error" label="No signal" />
    </div>
  ),
}
