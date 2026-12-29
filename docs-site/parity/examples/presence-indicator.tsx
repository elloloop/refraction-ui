import * as React from 'react'
import { PresenceIndicator } from '@refraction-ui/react-presence-indicator'
import type { Examples } from '../main'

const statuses = ['online', 'offline', 'away', 'busy', 'dnd'] as const
const column: React.CSSProperties = { display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 12 }

const examples: Examples = {
  statuses: () => (
    <div style={column}>
      {statuses.map((s) => (
        <PresenceIndicator key={s} status={s} showLabel />
      ))}
    </div>
  ),
  dots: () => (
    <div style={column}>
      {statuses.map((s) => (
        <PresenceIndicator key={s} status={s} />
      ))}
    </div>
  ),
  sizes: () => (
    <div style={column}>
      <PresenceIndicator status="online" size="sm" showLabel />
      <PresenceIndicator status="online" size="md" showLabel />
      <PresenceIndicator status="online" size="lg" showLabel />
    </div>
  ),
  custom: () => (
    <div style={{ ...column, width: 200 }}>
      <PresenceIndicator status="away" showLabel label="In a meeting" />
      <PresenceIndicator status="busy" showLabel label="Out until Monday, writing the notes on the analytical engine" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" style={column}>
      <PresenceIndicator status="online" showLabel />
      <PresenceIndicator status="dnd" showLabel />
    </div>
  ),
}
export default examples
