import { InfiniteCanvas } from '@refraction-ui/react-infinite-canvas'

/** The components page shows one that stays where it is. */
export const movable = (
  <InfiniteCanvas showGrid showControls className="h-40 w-72" aria-label="Sketches">
    <div className="absolute" style={{ left: 24, top: 24 }}>
      Research
    </div>
  </InfiniteCanvas>
)
