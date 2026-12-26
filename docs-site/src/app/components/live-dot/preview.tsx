'use client'

import { useState } from 'react'
import { LiveDot } from '@refraction-ui/react-live-dot'

/** What the components page shows for Live Dot. It breathes under the pointer. */
export default function Preview() {
  const [live, setLive] = useState(false)
  return (
    <div
      onPointerEnter={() => setLive(true)}
      onPointerLeave={() => setLive(false)}
      className="w-full max-w-[17.5rem] rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground"
    >
      <div className="flex items-center justify-between text-sm">
        <span className="inline-flex items-center gap-2 font-medium">
          <LiveDot color="destructive" live={live} />
          Recording
        </span>
        <span className="tabular-nums text-muted-foreground">12:04</span>
      </div>
      <p className="mt-3 text-base font-semibold">Weekly planning</p>
      <p className="mt-1 inline-flex items-center gap-2 text-sm text-muted-foreground">
        <LiveDot size="xs" live={live} />
        5 people in the call
      </p>
    </div>
  )
}
