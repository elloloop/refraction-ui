'use client'

import * as React from 'react'
import { VoicePill } from '@refraction-ui/react-voice-pill'

/** What the components page shows for Voice Pill. */
export default function Preview() {
  const [muted, setMuted] = React.useState(false)
  return (
    <div className="flex flex-col items-center gap-3">
      <VoicePill
        label="Alex"
        sub={muted ? 'Muted' : 'Listening…'}
        muted={muted}
        onToggleMute={() => setMuted((value) => !value)}
        position="inline"
      />
      <VoicePill speaker="user" label="You" position="inline" />
    </div>
  )
}
