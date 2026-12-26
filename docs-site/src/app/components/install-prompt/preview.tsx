'use client'

import type * as React from 'react'
import { Scenery } from '../scenery'
import { ShownInstallPrompt } from './examples'

/** What the components page shows for Install Prompt: the foot of a page with the banner on it. */
export default function Preview() {
  return (
    <div className="relative h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background [transform:translateZ(0)]">
      <Scenery wide scene="forest" className="h-28 w-full" />
      <ShownInstallPrompt
        message="Read offline"
        dismissLabel="Later"
        style={{
          '--rfr-install-prompt-duration': '0s',
          '--rfr-button-height': '2rem',
          '--rfr-button-padding-x': '0.75rem',
          '--rfr-button-font-size': '0.75rem',
        } as React.CSSProperties}
      />
    </div>
  )
}
