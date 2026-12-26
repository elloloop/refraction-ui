'use client'

import * as React from 'react'
import { AdaptiveTabNav } from '@refraction-ui/react-adaptive-tab-nav'
import { Letter } from '../cast'
import { ITEMS, type Section } from './examples'

/** What the components page shows for Adaptive Tab Nav: the row of tabs, which stays here on a phone too. */
export default function Preview() {
  const [active, setActive] = React.useState<Section>('inbox')
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <div className="border-b border-border bg-card py-2">
        <AdaptiveTabNav
          items={ITEMS}
          active={active}
          onSelect={setActive}
          aria-label="Sections"
          className="w-full justify-center"
          style={{ position: 'static', '--rfr-adaptive-tab-nav-padding-x': '0.75rem' } as React.CSSProperties}
        />
      </div>
      <div className="divide-y divide-border px-4 py-1">
        <Letter who="grace" line="The parts have arrived" meta="09:41" />
        <Letter who="margaret" line="See you at the launch" meta="Mon" />
      </div>
    </div>
  )
}
