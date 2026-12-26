import type * as React from 'react'
import { StickyNote, STICKY_NOTE_COLORS } from '@refraction-ui/react-sticky-note'
import { StickyNoteExamples } from './examples'

const meta = { title: 'Layout/StickyNote' }
export default meta

export const Colors = { render: () => <StickyNoteExamples section="colors" /> }
export const Editable = { render: () => <StickyNoteExamples section="editable" /> }
export const Board = { render: () => <StickyNoteExamples section="board" /> }

const ignore = () => {}
const long = 'https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break-anywhere.pdf'

/** Every color, to read, to write in and still empty; then content of its own, long words, and two that overlap. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {STICKY_NOTE_COLORS.map((color) => (
        <div key={color} className="flex flex-wrap gap-4">
          <StickyNote color={color} text="Ship the small one first" author="Alice" />
          <StickyNote color={color} text="Edit me" author="Alice" onTextChange={ignore} />
          <StickyNote color={color} text="" author="Alice" onTextChange={ignore} />
        </div>
      ))}
      <div className="flex flex-wrap items-start gap-4">
        <StickyNote color="blue" author="Alice">
          <strong>Content</strong> of its own
        </StickyNote>
        <StickyNote className="w-48" color="green" text={long} author="Someone with a name that is longer than the note" />
      </div>
      <div className="relative h-48">
        <StickyNote color="yellow" text="Below" author="Alice" x={0} y={0} draggable onMove={ignore} />
        <StickyNote color="yellow" text="Above" author="Bob" x={110} y={48} draggable onMove={ignore} />
      </div>
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-sticky-note-yellow-bg': 'hsl(var(--card))',
        '--rfr-sticky-note-yellow-fg': 'hsl(var(--card-foreground))',
        '--rfr-sticky-note-border': 'hsl(var(--foreground))',
        '--rfr-sticky-note-border-width': '2px',
        '--rfr-sticky-note-radius': '0px',
        '--rfr-sticky-note-shadow': '4px 4px 0 hsl(var(--foreground))',
        '--rfr-sticky-note-padding': '1.25rem',
        '--rfr-sticky-note-font-size': '1rem',
        '--rfr-sticky-note-author-font-weight': '700',
      } as React.CSSProperties}
    >
      <StickyNote text="Ship the small one first" author="Alice" />
    </div>
  ),
}
