import type * as React from 'react'
import { InfiniteCanvas } from '@refraction-ui/react-infinite-canvas'
import { StickyNote } from '@refraction-ui/react-sticky-note'
import { Scenery } from '../scenery'

const note = { '--rfr-sticky-note-min-width': '0', width: '8.75rem' } as React.CSSProperties

/** What the components page shows for Infinite Canvas: notes, a picture and the line between them. */
export default function Preview() {
  return (
    <div className="h-[11.5rem] w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <div className="hidden size-full @md:block">
        <InfiniteCanvas showGrid showControls pan={false} className="size-full">
          <Lines width={560}>
            <path d="M156 70 C182 70 174 92 200 92" />
            <path d="M356 92 C382 92 374 62 400 62" />
          </Lines>
          <StickyNote color="yellow" text="What did the guests miss?" author="Imani" x={16} y={16} style={note} />
          <Picture left={200} width="9.75rem" />
          <StickyNote color="blue" text="Breakfast by the water" author="Theo" x={400} y={12} style={note} />
        </InfiniteCanvas>
      </div>
      {/* Two things and no buttons, where there is no room for more. */}
      <div className="size-full @md:hidden">
        <InfiniteCanvas showGrid pan={false} className="size-full">
          <Lines width={320}>
            <path d="M152 70 C166 70 156 92 170 92" />
          </Lines>
          <StickyNote color="yellow" text="What did the guests miss?" author="Imani" x={12} y={16} style={note} />
          <Picture left={170} width="8.5rem" />
        </InfiniteCanvas>
      </div>
    </div>
  )
}

function Lines({ width, children }: { width: number; children: React.ReactNode }) {
  return (
    <svg
      width={width}
      height="184"
      className="absolute left-0 top-0 fill-none stroke-muted-foreground/60"
      strokeWidth={1.5}
      strokeDasharray="4 4"
      aria-hidden="true"
    >
      {children}
    </svg>
  )
}

function Picture({ left, width }: { left: number; width: string }) {
  return (
    <div className="absolute rounded-[var(--radius)] border border-border bg-card p-1.5 [box-shadow:var(--shadow-md)]" style={{ left, top: 30, width }}>
      <div className="h-20 overflow-hidden rounded-[calc(var(--radius)-3px)]">
        <Scenery scene="dawn" />
      </div>
      <p className="px-1 pb-0.5 pt-1.5 text-xs font-medium text-foreground">First morning</p>
    </div>
  )
}
