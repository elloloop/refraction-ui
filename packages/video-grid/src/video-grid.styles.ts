import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a video grid reads. The tiles in it are VideoTile's and
 * read `--rfr-video-tile-*`; the two of those listed here also dress the place
 * of the large tile while nobody is in it.
 */
export const videoGridTokens: TokenContract = {
  name: 'video-grid',
  tokens: {
    gap: { variable: '--rfr-video-grid-gap', fallback: '0.5rem', description: 'Room between the tiles' },
    'filmstrip-width': { variable: '--rfr-video-grid-filmstrip-width', fallback: '9rem', description: 'Width of a tile in the row below the large one' },
    'tile-bg': { variable: '--rfr-video-tile-bg', fallback: 'hsl(var(--muted))', description: 'Fill of a tile' },
    'tile-radius': { variable: '--rfr-video-tile-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a tile' },
  },
}

/**
 * Grid container variants.
 *
 * - `layout: 'grid'`    — uniform CSS grid; column count is set inline by the
 *   adapter using `computeGridColumns` (gridTemplateColumns). Rows pack to the
 *   top (`content-start`): stretched rows shorter than a 16:9 tile would make
 *   the tiles of one row overlap the next. Under a parent with a height the
 *   tiles that do not fit scroll; without one the grid is as high as its tiles.
 * - `layout: 'speaker'` — two-row layout: large spotlight on top, filmstrip row
 *   below. The adapter renders the spotlight as the first child and a horizontal
 *   overflow row for remaining tiles.
 * - `rest` — how many tiles are left over for the last row. They stand in its
 *   middle, moved there by `--video-grid-shift` (see `videoGridRest`).
 */
export const videoGridVariants = cva({
  base: 'w-full h-full gap-[var(--rfr-video-grid-gap,0.5rem)]',
  variants: {
    layout: {
      grid: 'grid content-start overflow-y-auto',
      speaker: 'flex flex-col',
      auto: 'grid content-start overflow-y-auto',
    },
    rest: {
      '0': '',
      '1': '[--video-grid-side:1] rtl:[--video-grid-side:-1] [&>:nth-last-child(-n+1)]:[translate:calc(var(--video-grid-side)*var(--video-grid-shift)*(100%_+_var(--rfr-video-grid-gap,0.5rem)))]',
      '2': '[--video-grid-side:1] rtl:[--video-grid-side:-1] [&>:nth-last-child(-n+2)]:[translate:calc(var(--video-grid-side)*var(--video-grid-shift)*(100%_+_var(--rfr-video-grid-gap,0.5rem)))]',
      '3': '[--video-grid-side:1] rtl:[--video-grid-side:-1] [&>:nth-last-child(-n+3)]:[translate:calc(var(--video-grid-side)*var(--video-grid-shift)*(100%_+_var(--rfr-video-grid-gap,0.5rem)))]',
      '4': '[--video-grid-side:1] rtl:[--video-grid-side:-1] [&>:nth-last-child(-n+4)]:[translate:calc(var(--video-grid-side)*var(--video-grid-shift)*(100%_+_var(--rfr-video-grid-gap,0.5rem)))]',
      '5': '[--video-grid-side:1] rtl:[--video-grid-side:-1] [&>:nth-last-child(-n+5)]:[translate:calc(var(--video-grid-side)*var(--video-grid-shift)*(100%_+_var(--rfr-video-grid-gap,0.5rem)))]',
    },
  },
  defaultVariants: {
    layout: 'auto',
    rest: '0',
  },
})

/**
 * Spotlight area in speaker view. It takes up the remaining height; under a
 * parent that sets none it is as tall as a 16:9 picture.
 */
export const videoGridSpotlightClass =
  'relative aspect-video min-h-0 flex-1 overflow-hidden rounded-[var(--rfr-video-tile-radius,var(--card-radius,var(--radius)))] bg-[var(--rfr-video-tile-bg,hsl(var(--muted)))]'

/**
 * Horizontal filmstrip row used in speaker view.
 * Each tile in this row is constrained to a fixed width so the row scrolls
 * rather than wraps on large calls.
 */
export const videoGridFilmstripClass =
  'flex shrink-0 flex-row gap-[var(--rfr-video-grid-gap,0.5rem)] overflow-x-auto [scrollbar-width:thin]'

/** Individual filmstrip tile wrapper — fixed width so they don't collapse. */
export const videoGridFilmstripTileClass = 'w-[var(--rfr-video-grid-filmstrip-width,9rem)] shrink-0'
