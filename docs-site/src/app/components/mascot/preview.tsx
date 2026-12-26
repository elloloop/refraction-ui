'use client'

import { useState } from 'react'
import { Mascot } from '@refraction-ui/react-mascot'

/** What the components page shows for Mascot. It greets the pointer. */
export default function Preview() {
  const [greeting, setGreeting] = useState(false)
  return (
    <div
      onPointerEnter={() => setGreeting(true)}
      onPointerLeave={() => setGreeting(false)}
      className="flex w-full max-w-[17.5rem] flex-col items-center gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground"
    >
      <Mascot mood={greeting ? 'wave' : 'happy'} animation={greeting ? 'float' : 'none'} animate={greeting} />
      <p className="text-sm text-muted-foreground">All caught up for today</p>
    </div>
  )
}
