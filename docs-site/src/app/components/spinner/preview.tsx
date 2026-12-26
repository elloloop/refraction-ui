'use client'

import { useState } from 'react'
import { Spinner } from '@refraction-ui/react-spinner'

/** What the components page shows for Spinner. It turns under the pointer. */
export default function Preview() {
  const [turning, setTurning] = useState(false)
  return (
    <div
      onPointerEnter={() => setTurning(true)}
      onPointerLeave={() => setTurning(false)}
      className={`flex w-full max-w-[17.5rem] flex-col items-center gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground${turning ? '' : ' [&_svg]:[animation-play-state:paused]'}`}
    >
      <Spinner size="lg" label="" />
      <p className="text-sm text-muted-foreground">Looking for a table for two</p>
    </div>
  )
}
