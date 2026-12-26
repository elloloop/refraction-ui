import type * as React from 'react'
import { MiniMap } from '@refraction-ui/react-mini-map'
import { MiniMapExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Layout/MiniMap' }
export default meta

export const BasicOverview = { render: () => <MiniMapExamples section="basic" /> }
export const WithViewport = {
  render: () => <MiniMapExamples section="viewport" />,
}
export const Interactive = {
  render: () => <MiniMapExamples section="interactive" />,
}

const items = [
  { id: 'a', x: 0, y: 0, width: 120, height: 80 },
  { id: 'b', x: 250, y: 50, width: 100, height: 60 },
  { id: 'c', x: 80, y: 180, width: 90, height: 70 },
  { id: 'd', x: 350, y: 220, width: 80, height: 50 },
]
const viewport = { x: 60, y: 30, width: 200, height: 150 }

export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <MiniMap items={items} aria-label="Items only" />
      <MiniMap items={items} viewport={viewport} aria-label="With what is in view" />
      <MiniMap items={items} viewport={viewport} onViewportChange={() => {}} aria-label="To move the view" />
      <MiniMap items={items} viewport={{ x: 240, y: 160, width: 400, height: 300 }} aria-label="A view beyond the items" />
      <MiniMap items={items} viewport={{ x: -500, y: -500, width: 2000, height: 2000 }} aria-label="A view of everything" />
      <MiniMap
        items={Array.from({ length: 9 }, (_, i) => ({ id: String(i), x: i * 200, y: 0 }))}
        aria-label="Points in one line"
      />
      <MiniMap items={[]} aria-label="Empty" />
      <MiniMap items={items} viewport={viewport} width={120} height={84} padding={6} aria-label="Small" />
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      style={
        {
          '--rfr-mini-map-bg': 'hsl(var(--muted))',
          '--rfr-mini-map-border': 'transparent',
          '--rfr-mini-map-radius': '1rem',
          '--rfr-mini-map-dot-bg': 'hsl(var(--primary) / 0.5)',
          '--rfr-mini-map-dot-radius': '999px',
          '--rfr-mini-map-viewport-bg': 'transparent',
          '--rfr-mini-map-viewport-border': 'hsl(var(--foreground))',
          '--rfr-mini-map-viewport-border-width': '2px',
          '--rfr-mini-map-viewport-radius': '0.5rem',
        } as React.CSSProperties
      }
    >
      <MiniMap items={items} viewport={viewport} padding={16} aria-label="In a brand’s look" />
    </div>
  ),
}
