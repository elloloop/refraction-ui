import type * as React from 'react'
import { MiniMap } from '@refraction-ui/react-mini-map'
import { StickyNote } from '@refraction-ui/react-sticky-note'

const items = [
  { id: 'a', x: 14, y: 16, width: 110, height: 84 },
  { id: 'b', x: 250, y: 50, width: 100, height: 60 },
  { id: 'c', x: 70, y: 180, width: 90, height: 70 },
  { id: 'd', x: 350, y: 210, width: 80, height: 60 },
  { id: 'e', x: 390, y: 30, width: 70, height: 60 },
  { id: 'f', x: 220, y: 160, width: 70, height: 90 },
]

/** Three colours in turn, so the map reads like the board it stands for. */
const colours =
  '[&_:nth-child(3n+1)]:[--rfr-mini-map-dot-bg:hsl(var(--category-3))] [&_:nth-child(3n+2)]:[--rfr-mini-map-dot-bg:hsl(var(--category-5))] [&_:nth-child(3n)]:[--rfr-mini-map-dot-bg:hsl(var(--category-4))]'

const note = { '--rfr-sticky-note-min-width': '0', width: '8rem' } as React.CSSProperties

/** What the components page shows for Mini Map: in the corner of the board it is the map of. */
export default function Preview() {
  return (
    <div className="relative h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background bg-[image:radial-gradient(hsl(var(--muted-foreground)/0.35)_1px,transparent_1px)] bg-[size:1rem_1rem]">
      <StickyNote color="yellow" text="Ask the guests first" author="Imani" x={16} y={16} style={note} />
      <div className="absolute bottom-3 end-3 rounded-[var(--radius)] shadow-lg">
        <MiniMap
          items={items}
          viewport={{ x: 0, y: 0, width: 200, height: 130 }}
          width={150}
          height={104}
          className={colours}
          aria-label="All notes and what is in view"
        />
      </div>
    </div>
  )
}
