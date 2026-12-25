import type * as React from 'react'
import { CURSOR_COLORS, LiveCursors, type CursorData } from '@refraction-ui/react-live-cursors'
import { LiveCursorsExamples } from './examples'

const meta = { title: 'Calls & Media/LiveCursors' }
export default meta

export const WithLabels = { render: () => <LiveCursorsExamples section="labeled" /> }
export const ColorAssignment = {
  render: () => <LiveCursorsExamples section="color-assignment" />,
}
export const OnACanvas = {
  render: () => <LiveCursorsExamples section="canvas" />,
}

const names = ['Maya', 'Kwame', 'Camille', 'Ana', 'Liu', 'Omar', 'Ines', 'A name that is too long for a label']

const cursors: CursorData[] = CURSOR_COLORS.map((color, i) => ({
  id: String(i),
  name: names[i],
  x: 24 + (i % 4) * 150,
  y: 16 + Math.floor(i / 4) * 70,
  color,
}))

/** Every color of the palette, on the page and on a dark and a light surface. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      {['bg-background', 'bg-muted', 'bg-foreground'].map((surface) => (
        <div key={surface} className={`relative h-40 rounded-lg border border-border ${surface}`}>
          <LiveCursors cursors={cursors} />
        </div>
      ))}
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-live-cursors-radius': '0px',
        '--rfr-live-cursors-padding-x': '0.75rem',
        '--rfr-live-cursors-padding-y': '0.25rem',
        '--rfr-live-cursors-font-weight': '700',
        '--rfr-live-cursors-shadow': 'none',
        '--rfr-live-cursors-arrow-border': 'hsl(var(--foreground))',
        '--rfr-live-cursors-size': '1.75rem',
      } as React.CSSProperties}
    >
      <div className="relative h-32">
        <LiveCursors cursors={cursors.slice(0, 3)} />
      </div>
    </div>
  ),
}
