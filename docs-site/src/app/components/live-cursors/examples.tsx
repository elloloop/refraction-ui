'use client'

import * as React from 'react'
import { assignCursorColor, CURSOR_COLORS, LiveCursors } from '@refraction-ui/react-live-cursors'
import type { CursorData } from '@refraction-ui/react-live-cursors'
import { StickyNote } from '@refraction-ui/react-sticky-note'
import { Scenery } from '../scenery'

interface LiveCursorsExamplesProps {
  section: 'labeled' | 'color-assignment' | 'canvas'
}

const frame = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card'

export function LiveCursorsExamples({ section }: LiveCursorsExamplesProps) {
  if (section === 'labeled') {
    return <PageExample />
  }

  if (section === 'color-assignment') {
    return <ColorExample />
  }

  if (section === 'canvas') {
    return <BoardExample />
  }

  return null
}

/** Three people on one page. */
function PageExample() {
  return (
    <div className={`relative grid h-80 sm:grid-cols-2 ${frame}`}>
      <div className="p-6 sm:p-8">
        <h3 className="text-lg font-semibold text-foreground">Three days by the water</h3>
        <p className="mt-3 text-sm leading-6 text-muted-foreground">
          Take the early ferry. The light is best before nine, and until noon the beach is still yours.
        </p>
        <p className="mt-3 text-sm leading-6 text-muted-foreground">
          On the second day walk up to the lighthouse. The path is steep, but the bakery at the top opens at seven.
        </p>
      </div>
      <Scenery scene="sea" className="size-full min-h-0" />
      <LiveCursors
        cursors={[
          { id: 'maya', name: 'Maya', x: 252, y: 34 },
          { id: 'kwame', name: 'Kwame', x: 156, y: 214 },
          { id: 'camille', name: 'Camille', x: 560, y: 148 },
        ]}
      />
    </div>
  )
}

const people = ['Maya', 'Kwame', 'Camille', 'Imani', 'Theo', 'Mina', 'Omar', 'Ines']

/** The colors, in the order they are given out. */
function ColorExample() {
  return (
    <div className={`grid grid-cols-2 gap-x-4 gap-y-3 p-6 sm:grid-cols-4 sm:p-8 ${frame}`}>
      {people.map((name, index) => (
        <div key={name} className="flex items-center gap-2.5 text-sm font-medium text-foreground">
          <span
            className="size-5 shrink-0 rounded-full"
            data-brand-colour
            style={{ backgroundColor: assignCursorColor(name, index) }}
          />
          {name}
        </div>
      ))}
    </div>
  )
}

const note = { width: '10rem' }

/** The reader moves one of the cursors. */
function BoardExample() {
  const [cursors, setCursors] = React.useState<CursorData[]>([
    { id: 'maya', name: 'Maya', x: 168, y: 176, color: CURSOR_COLORS[0] },
    { id: 'theo', name: 'Theo', x: 296, y: 44, color: CURSOR_COLORS[4] },
  ])

  const follow = (event: React.PointerEvent<HTMLDivElement>) => {
    const board = event.currentTarget
    const box = board.getBoundingClientRect()
    const x = Math.round(event.clientX - box.left - board.clientLeft)
    const y = Math.round(event.clientY - box.top - board.clientTop)
    setCursors(([maya, ...others]) => [{ ...maya, x, y }, ...others])
  }

  return (
    <div className={`relative h-72 cursor-none ${frame}`} onPointerMove={follow}>
      <StickyNote color="yellow" text="What did the guests miss last year?" author="Imani" x={32} y={40} style={note} />
      <StickyNote color="blue" text="Breakfast by the water" author="Theo" x={216} y={72} style={note} />
      <StickyNote color="green" text="A walk for those who wake early" author="Mina" x={400} y={40} style={note} />
      <StickyNote color="pink" text="Music on the last evening?" author="Omar" x={584} y={72} style={note} />
      <LiveCursors cursors={cursors} />
      <p className="pointer-events-none absolute bottom-4 left-8 select-none text-sm text-muted-foreground">
        Move over the board: you are Maya.
      </p>
    </div>
  )
}
