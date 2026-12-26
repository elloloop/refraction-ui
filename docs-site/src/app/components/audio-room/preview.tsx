import type * as React from 'react'
import { AudioRoom } from '@refraction-ui/react-audio-room'
import { portraits } from '../cast'

const look = {
  '--rfr-audio-room-orb-size': '3.5rem',
  '--rfr-audio-room-item-width': '5rem',
  '--rfr-audio-room-row-gap': '0.875rem',
  '--rfr-audio-room-padding-y': '1rem',
  '--rfr-audio-room-name-font-size': '0.75rem',
  '--rfr-audio-room-badge-size': '1.25rem',
} as React.CSSProperties

/** What the components page shows for AudioRoom. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card" style={look}>
      <AudioRoom
        aria-label="Audio room"
        participants={[
          { id: '1', name: 'Katherine', avatarUrl: portraits.katherine, speaking: true },
          { id: '2', name: 'Edsger', avatarUrl: portraits.edsger, muted: true },
          { id: '3', name: 'Barbara', avatarUrl: portraits.barbara, handRaised: true },
          { id: '4', name: 'Alan', avatarUrl: portraits.alan },
          { id: '5', name: 'Margaret', avatarUrl: portraits.margaret, speaking: true },
          { id: '6', name: 'Ada', avatarUrl: portraits.ada, muted: true },
        ]}
      />
    </div>
  )
}
