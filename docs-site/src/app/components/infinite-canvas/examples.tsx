'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { InfiniteCanvas, type InfiniteCanvasProps } from '@refraction-ui/react-infinite-canvas'
import { StickyNote } from '@refraction-ui/react-sticky-note'
import { Glyph, type GlyphName } from '../cast'
import { Scenery } from '../scenery'

interface InfiniteCanvasExamplesProps {
  section: 'basic' | 'controls' | 'fit'
}

const frame = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border'
const note = { width: '10rem' }

function Frame(props: InfiniteCanvasProps) {
  return (
    <div className={`h-80 ${frame}`}>
      <InfiniteCanvas showGrid showControls className="size-full" {...props} />
    </div>
  )
}

function Lines({ width, children }: { width: number; children: React.ReactNode }) {
  return (
    <svg
      width={width}
      height="320"
      className="absolute left-0 top-0 fill-none stroke-muted-foreground/70"
      strokeWidth={1.5}
      aria-hidden="true"
    >
      {children}
    </svg>
  )
}

interface PictureProps {
  x: number
  y: number
  scene: React.ComponentProps<typeof Scenery>['scene']
  children: React.ReactNode
}

function Picture({ x, y, scene, children }: PictureProps) {
  return (
    <div
      className="absolute w-48 rounded-[var(--radius)] border border-border bg-card p-1.5 [box-shadow:var(--shadow-md)]"
      style={{ left: x, top: y }}
    >
      <div className="h-28 overflow-hidden rounded-[calc(var(--radius)-3px)]">
        <Scenery scene={scene} />
      </div>
      <p className="px-1 pb-0.5 pt-1.5 text-xs font-medium text-foreground">{children}</p>
    </div>
  )
}

function Step({ x, y, icon, children }: { x: number; y: number; icon: GlyphName; children: React.ReactNode }) {
  return (
    <div
      className="absolute flex h-14 w-44 items-center gap-3 rounded-[var(--radius)] border border-border bg-card px-3 text-sm font-medium text-foreground [box-shadow:var(--shadow-sm)]"
      style={{ left: x, top: y }}
    >
      <span className="flex size-8 shrink-0 items-center justify-center rounded-md bg-category-1-wash text-category-1-foreground">
        <Glyph name={icon} />
      </span>
      {children}
    </div>
  )
}

const days = ['Friday', 'Saturday', 'Sunday']

function PlacesExample() {
  const [view, setView] = React.useState({ zoom: 1, x: 0, y: 0 })
  return (
    <div className={`bg-card ${frame}`}>
      <div className="flex flex-wrap items-center gap-2 border-b border-border p-2">
        {days.map((day, i) => (
          <Button key={day} size="sm" variant="ghost" onClick={() => setView({ zoom: 1, x: i * -480, y: 0 })}>
            {day}
          </Button>
        ))}
        <span className="ms-auto px-2 text-xs tabular-nums text-muted-foreground">{Math.round(view.zoom * 100)}%</span>
      </div>
      <div className="h-72">
        <InfiniteCanvas {...view} onTransformChange={setView} showGrid className="size-full">
          <Picture x={32} y={40} scene="sea">
            The early ferry
          </Picture>
          <StickyNote color="yellow" text="Tickets are in the blue folder" author="Imani" x={248} y={64} style={note} />
          <Picture x={512} y={40} scene="forest">
            Up to the old mill
          </Picture>
          <StickyNote color="green" text="Six miles. Bring water." author="Theo" x={728} y={64} style={note} />
          <Picture x={992} y={40} scene="dunes">
            One last swim
          </Picture>
          <StickyNote color="pink" text="The bus leaves at four" author="Imani" x={1208} y={64} style={note} />
        </InfiniteCanvas>
      </div>
    </div>
  )
}

export function InfiniteCanvasExamples({ section }: InfiniteCanvasExamplesProps) {
  if (section === 'basic') {
    return (
      <Frame>
        <Lines width={840}>
          <g strokeDasharray="4 4">
            <path d="M200 96 C240 96 232 128 272 128" />
            <path d="M464 128 C504 128 500 88 544 88" />
            <path d="M464 160 C510 160 500 216 560 216" />
          </g>
        </Lines>
        <StickyNote color="yellow" text="What did the guests miss last year?" author="Imani" x={40} y={48} style={note} />
        <Picture x={272} y={56} scene="dawn">
          First morning
        </Picture>
        <StickyNote color="blue" text="Breakfast by the water" author="Theo" x={544} y={32} style={note} />
        <StickyNote color="green" text="A walk for those who wake early" author="Mina" x={560} y={168} style={note} />
      </Frame>
    )
  }

  if (section === 'controls') {
    return <PlacesExample />
  }

  if (section === 'fit') {
    return (
      <Frame contentBounds={{ minX: 40, minY: 52, maxX: 936, maxY: 268 }}>
        <Lines width={976}>
          <path d="M216 160H280" />
          <path d="M456 160C488 160 488 80 520 80" />
          <path d="M456 160C488 160 488 240 520 240" />
          <path d="M696 80H760" />
          <path d="M696 240H760" />
        </Lines>
        <Step x={40} y={132} icon="bell">
          Order placed
        </Step>
        <Step x={280} y={132} icon="check">
          Paid
        </Step>
        <Step x={520} y={52} icon="gift">
          Packed
        </Step>
        <Step x={760} y={52} icon="home">
          Delivered
        </Step>
        <Step x={520} y={212} icon="folder">
          Kept in the shop
        </Step>
        <Step x={760} y={212} icon="people">
          Picked up
        </Step>
      </Frame>
    )
  }

  return null
}
