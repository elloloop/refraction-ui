import { Carousel } from '@refraction-ui/react-carousel'
import { Scenery, type Scene } from '../scenery'

const places: { name: string; line: string; scene: Scene }[] = [
  { name: 'North bay', line: '4 nights by the water', scene: 'sea' },
  { name: 'Red dunes', line: '2 nights under the stars', scene: 'dunes' },
  { name: 'Pine valley', line: '3 nights in the woods', scene: 'forest' },
]

/** What the components page shows for Carousel: places, one at a time. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <Carousel type="slides" aria-label="Places to stay">
        {places.map(({ name, line, scene }) => (
          <div key={name}>
            <div className="h-36 overflow-hidden">
              <Scenery wide scene={scene} />
            </div>
            <div className="px-12 pb-9 pt-3 text-center">
              <p className="text-sm font-semibold text-foreground">{name}</p>
              <p className="text-xs text-muted-foreground">{line}</p>
            </div>
          </div>
        ))}
      </Carousel>
    </div>
  )
}
