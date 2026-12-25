'use client'

import { useState } from 'react'
import { Skeleton, SkeletonText } from '@refraction-ui/react-skeleton'

/** What the components page shows for Skeleton. It pulses under the pointer. */
export default function Preview() {
  const [animate, setAnimate] = useState(false)
  return (
    <div
      onPointerEnter={() => setAnimate(true)}
      onPointerLeave={() => setAnimate(false)}
      className="w-full max-w-[17.5rem] space-y-4 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4"
    >
      <div className="flex items-center gap-3">
        <Skeleton shape="circular" width={40} height={40} animate={animate} className="shrink-0" />
        <div className="flex-1 space-y-2">
          <Skeleton shape="text" width="55%" height={12} animate={animate} />
          <Skeleton shape="text" width="35%" height={12} animate={animate} />
        </div>
      </div>
      <Skeleton shape="rounded" height={44} animate={animate} />
      <SkeletonText lines={2} animate={animate} />
    </div>
  )
}
