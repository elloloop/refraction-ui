'use client'

import * as React from 'react'
import { MiniMap } from '@refraction-ui/react-mini-map'
import type { Rect } from '@refraction-ui/react-mini-map'
import { StickyNote, type StickyNoteColor } from '@refraction-ui/react-sticky-note'

interface MiniMapExamplesProps {
  section: 'basic' | 'viewport' | 'interactive'
}

const NOTE = { width: 176, height: 128 }

interface Note extends Rect {
  id: string
  color: StickyNoteColor
  text: string
  author: string
}

/** A plan for a street party. The colours come in turn, so that the map can repeat them. */
const NOTES: Note[] = [
  { id: 'neighbours', x: 40, y: 32, color: 'yellow', text: 'Ask the neighbours before we fix the date', author: 'Imani', ...NOTE },
  { id: 'tables', x: 264, y: 96, color: 'blue', text: 'Borrow long tables from the school', author: 'Mateo', ...NOTE },
  { id: 'band', x: 640, y: 40, color: 'pink', text: 'The band can play from seven', author: 'Yuki', ...NOTE },
  { id: 'cakes', x: 120, y: 336, color: 'yellow', text: 'Three cakes so far. Who bakes more?', author: 'Camille', ...NOTE },
  { id: 'road', x: 496, y: 272, color: 'blue', text: 'The road closes at noon', author: 'Imani', ...NOTE },
  { id: 'lights', x: 984, y: 120, color: 'pink', text: 'Lights between the two lime trees', author: 'Kwame', ...NOTE },
  { id: 'rain', x: 824, y: 416, color: 'yellow', text: 'If it rains: the church hall', author: 'Mateo', ...NOTE },
  { id: 'games', x: 1184, y: 368, color: 'blue', text: 'Games for the small ones, by the fountain', author: 'Yuki', ...NOTE },
]

const BOARD = { width: 1400, height: 576 }

const VIEWPORT: Rect = { x: 0, y: 0, width: 640, height: 320 }

/** Three colours in turn, those of the notes. */
const COLOURS =
  '[&_:nth-child(3n+1)]:[--rfr-mini-map-dot-bg:hsl(var(--category-3))] [&_:nth-child(3n+2)]:[--rfr-mini-map-dot-bg:hsl(var(--category-5))] [&_:nth-child(3n)]:[--rfr-mini-map-dot-bg:hsl(var(--category-4))]'

export function MiniMapExamples({ section }: MiniMapExamplesProps) {
  if (section === 'basic') {
    return <MiniMap items={NOTES} height={104} aria-label="All notes" />
  }

  if (section === 'viewport') {
    return <MiniMap items={NOTES} height={104} viewport={VIEWPORT} aria-label="All notes and what is in view" />
  }

  if (section === 'interactive') {
    return <BoardExample />
  }

  return null
}

function BoardExample() {
  const board = React.useRef<HTMLDivElement>(null)
  const [viewport, setViewport] = React.useState<Rect>(VIEWPORT)

  // What is in view is where the board is scrolled to, and its size.
  const read = React.useCallback(() => {
    const el = board.current
    if (!el) return
    setViewport({ x: el.scrollLeft, y: el.scrollTop, width: el.clientWidth, height: el.clientHeight })
  }, [])

  React.useEffect(() => {
    read()
    window.addEventListener('resize', read)
    return () => window.removeEventListener('resize', read)
  }, [read])

  return (
    <div className="relative">
      <div
        ref={board}
        role="region"
        aria-label="Plan for the street party"
        tabIndex={0}
        onScroll={read}
        className="h-80 overflow-auto overscroll-contain rounded-[var(--card-radius,var(--radius))] border border-border bg-background outline-none focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px]"
      >
        <div
          className="relative bg-[image:radial-gradient(hsl(var(--muted-foreground)/0.35)_1px,transparent_1px)] bg-[size:1rem_1rem]"
          style={BOARD}
        >
          {NOTES.map(({ id, x, y, width, height, color, text, author }) => (
            <StickyNote key={id} x={x} y={y} color={color} text={text} author={author} style={{ width, height }} />
          ))}
        </div>
      </div>
      <MiniMap
        items={NOTES}
        viewport={viewport}
        onViewportChange={({ x, y }) =>
          board.current?.scrollTo({ left: x - viewport.width / 2, top: y - viewport.height / 2 })
        }
        width={176}
        height={88}
        aria-label="Move around the board"
        style={{ position: 'absolute' }}
        className={`bottom-5 end-5 [--rfr-mini-map-shadow:var(--shadow-lg)] ${COLOURS}`}
      />
    </div>
  )
}
