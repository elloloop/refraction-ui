import { LiveCursors } from '@refraction-ui/react-live-cursors'
import { Scenery } from '../scenery'

/** What the components page shows for Live Cursors: three people on one page. */
export default function Preview() {
  return (
    <div className="relative h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <Scenery wide scene="sea" className="h-20 w-full" />
      <div className="px-4 pt-3">
        <p className="text-sm font-semibold text-foreground">Three days by the water</p>
        <p className="mt-1 text-xs leading-5 text-muted-foreground">Take the early ferry. The light is best before nine, and the beach is still yours.</p>
      </div>
      <LiveCursors
        cursors={[
          { id: 'maya', name: 'Maya', x: 28, y: 18 },
          { id: 'kwame', name: 'Kwame', x: 208, y: 74 },
          { id: 'camille', name: 'Camille', x: 188, y: 132 },
        ]}
      />
    </div>
  )
}
