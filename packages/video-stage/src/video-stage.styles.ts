import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a video stage reads. The tiles on it are VideoTile's
 * and read `--rfr-video-tile-*`. A button on a tile lies on a picture of
 * unknown brightness, so it has a nearly solid fill and an edge of its own.
 */
export const videoStageTokens: TokenContract = {
  name: 'video-stage',
  tokens: {
    bg: { variable: '--rfr-video-stage-bg', fallback: 'hsl(var(--background))', description: 'Behind a tile that fills the whole stage' },
    gap: { variable: '--rfr-video-stage-gap', fallback: '0.5rem', description: 'Room between the tiles' },
    'rail-width': { variable: '--rfr-video-stage-rail-width', fallback: '12rem', description: 'Width of the row of people beside the large tile' },
    'control-bg': { variable: '--rfr-video-stage-control-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of a button on a tile' },
    'control-bg-hover': { variable: '--rfr-video-stage-control-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a button under the pointer, and of the options button while its options are open' },
    'control-fg': { variable: '--rfr-video-stage-control-fg', fallback: 'hsl(var(--foreground))', description: 'Icon and words of a button on a tile' },
    'control-fg-hover': { variable: '--rfr-video-stage-control-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Those under the pointer' },
    'control-border': { variable: '--rfr-video-stage-control-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Edge of a button on a tile, which sets it off from a picture of its own colour' },
    'control-border-width': { variable: '--rfr-video-stage-control-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge of a button' },
    'control-radius': { variable: '--rfr-video-stage-control-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a button' },
    'control-shadow': { variable: '--rfr-video-stage-control-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a button on a tile' },
    'control-size': { variable: '--rfr-video-stage-control-size', fallback: '1.75rem', description: 'Width and height of a button on a tile' },
    'exit-height': { variable: '--rfr-video-stage-exit-height', fallback: '2.25rem', description: 'Height of the button that makes a tile small again' },
    'exit-font-size': { variable: '--rfr-video-stage-exit-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of that button' },
    'scroll-bg': { variable: '--rfr-video-stage-scroll-bg', fallback: 'hsl(var(--background))', description: 'Fill of the buttons that turn the page' },
    'scroll-fg': { variable: '--rfr-video-stage-scroll-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of those buttons' },
    'scroll-border': { variable: '--rfr-video-stage-scroll-border', fallback: 'hsl(var(--border))', description: 'Edge of those buttons' },
    'scroll-size': { variable: '--rfr-video-stage-scroll-size', fallback: '1.5rem', description: 'Width and height of those buttons' },
    'scroll-track-bg': { variable: '--rfr-video-stage-scroll-track-bg', fallback: 'hsl(var(--border))', description: 'Line between those buttons' },
    'scroll-thumb-bg': { variable: '--rfr-video-stage-scroll-thumb-bg', fallback: 'hsl(var(--muted-foreground))', description: 'Part of the line that stands for what is in view' },
    ring: { variable: '--rfr-video-stage-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'ring-gap': { variable: '--rfr-video-stage-ring-gap', fallback: 'hsl(var(--background))', description: 'Line between a button and its focus ring, which keeps the ring clear of the picture' },
    duration: { variable: '--rfr-video-stage-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a button takes to change colour' },
  },
}

/**
 * Stage root. It fills its parent, which sets the stage's size; the layouts
 * below scroll inside it instead of growing the page.
 */
export const videoStageRootClass =
  'relative flex h-full min-h-0 w-full min-w-0 flex-col overflow-hidden'

/** The layout under the zoom overlay; made inert while a tile is maximized. */
export const videoStageLayoutClass = 'flex min-h-0 min-w-0 flex-1'

/** Native scrollbars are hidden where the stage draws its own scroll control. */
const hiddenScrollbar = '[scrollbar-width:none] [&::-webkit-scrollbar]:hidden'

/**
 * A scrolling region and its scroll control: the control sits below a
 * horizontal scroller and beside a vertical one.
 */
export const videoStageScrollAreaVariants = cva({
  base: 'flex min-h-0 min-w-0',
  variants: {
    axis: {
      none: 'flex-1',
      horizontal: 'flex-1 flex-col gap-1',
      vertical: 'flex-1 flex-row gap-1',
    },
  },
  defaultVariants: {
    axis: 'none',
  },
})

/**
 * Grid of tiles. Up to four fill the stage; from five the grid pages, two
 * tiles per row or column (each a half of the visible area less the gap), and
 * scroll-snaps so a page lands whole.
 */
export const videoStageGridVariants = cva({
  base: 'grid min-h-0 min-w-0 flex-1 gap-[var(--rfr-video-stage-gap,0.5rem)]',
  variants: {
    shape: {
      single: 'grid-cols-1 grid-rows-1',
      'pair-stacked': 'grid-cols-1 grid-rows-2',
      'pair-side': 'grid-cols-2 grid-rows-1',
      quad: 'grid-cols-2 grid-rows-2',
      'paged-vertical': `grid-cols-2 auto-rows-[calc((100%_-_var(--rfr-video-stage-gap,0.5rem))/2)] snap-y snap-mandatory overflow-y-auto overflow-x-hidden ${hiddenScrollbar}`,
      'paged-horizontal': `grid-flow-col grid-rows-2 auto-cols-[calc((100%_-_var(--rfr-video-stage-gap,0.5rem))/2)] snap-x snap-mandatory overflow-x-auto overflow-y-hidden ${hiddenScrollbar}`,
      'paged-strip': `grid-flow-col grid-rows-1 auto-cols-[calc((100%_-_var(--rfr-video-stage-gap,0.5rem))/2)] snap-x snap-mandatory overflow-x-auto overflow-y-hidden ${hiddenScrollbar}`,
    },
  },
  defaultVariants: {
    shape: 'single',
  },
})

/** One grid cell; the tile inside fills it. */
export const videoStageCellClass = 'relative min-h-0 min-w-0 snap-start'

/**
 * Presentation layout: the stage beside the rail on a wide landscape stage,
 * above it otherwise.
 */
export const videoStageSpotlightVariants = cva({
  base: 'flex min-h-0 min-w-0 flex-1 gap-[var(--rfr-video-stage-gap,0.5rem)]',
  variants: {
    placement: {
      side: 'flex-row',
      bottom: 'flex-col',
    },
  },
  defaultVariants: {
    placement: 'side',
  },
})

/** The stage frame — the focused tile fills it. */
export const videoStageFrameClass = 'relative flex min-h-0 min-w-0 flex-1'

/** Rail of the other participants plus its scroll control. */
export const videoStageRailSectionVariants = cva({
  base: 'flex min-h-0 min-w-0 shrink-0',
  variants: {
    placement: {
      side: 'flex-row gap-1',
      bottom: 'flex-col gap-1',
    },
  },
  defaultVariants: {
    placement: 'side',
  },
})

/**
 * The participant rail: a column of 16:9 tiles beside the stage, or a row of
 * them below it (shorter on a narrow stage). On a short stage the adapter
 * holds that row to `getVideoStageRailMaxHeight`.
 */
export const videoStageRailVariants = cva({
  base: `flex min-h-0 min-w-0 gap-[var(--rfr-video-stage-gap,0.5rem)] ${hiddenScrollbar}`,
  variants: {
    placement: {
      side: 'w-[var(--rfr-video-stage-rail-width,12rem)] flex-col snap-y snap-mandatory overflow-y-auto overflow-x-hidden',
      bottom: 'flex-row snap-x snap-mandatory overflow-x-auto overflow-y-hidden',
    },
    density: {
      compact: '',
      regular: '',
    },
  },
  compoundVariants: [
    { placement: 'bottom', density: 'compact', class: 'h-20' },
    { placement: 'bottom', density: 'regular', class: 'h-24' },
  ],
  defaultVariants: {
    placement: 'side',
    density: 'regular',
  },
})

/** A rail tile: full rail width in a column, full rail height in a row. */
export const videoStageRailTileVariants = cva({
  base: 'relative aspect-video shrink-0 snap-start',
  variants: {
    placement: {
      side: 'w-full',
      bottom: 'h-full',
    },
  },
  defaultVariants: {
    placement: 'side',
  },
})

const button =
  'cursor-pointer rounded-[var(--rfr-video-stage-control-radius,var(--radius-pill,9999px))] border-solid border-[length:var(--rfr-video-stage-control-border-width,max(1px,var(--border-width,1px)))] transition-[color,background-color] duration-[var(--rfr-video-stage-duration,var(--transition-duration,150ms))] motion-reduce:transition-none hover:bg-[var(--rfr-video-stage-control-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-video-stage-control-fg-hover,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-video-stage-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] [&_svg]:pointer-events-none [&_svg]:shrink-0'

/** A button that lies on a picture. The gap to its focus ring is filled, so the ring stays clear of the picture. */
const pictureButton = `${button} text-[color:var(--rfr-video-stage-control-fg,hsl(var(--foreground)))] border-[color:var(--rfr-video-stage-control-border,hsl(var(--foreground)/0.2))] bg-[var(--rfr-video-stage-control-bg,hsl(var(--background)/0.9))] [box-shadow:var(--rfr-video-stage-control-shadow,var(--shadow-sm))] backdrop-blur-sm focus-visible:[box-shadow:0_0_0_2px_var(--rfr-video-stage-ring-gap,hsl(var(--background)))]`

/**
 * Scroll control: previous and next buttons around a thin track whose thumb
 * shows the visible part.
 */
export const videoStageScrollerVariants = cva({
  // The room around the buttons is where their focus ring shows; the stage cuts off the rest.
  base: 'flex shrink-0 items-center p-1',
  variants: {
    axis: {
      horizontal: 'flex-row gap-2',
      vertical: 'flex-col gap-2',
    },
  },
  defaultVariants: {
    axis: 'horizontal',
  },
})

/** One of those buttons. Its arrow points the other way in a right-to-left language. */
export const videoStageScrollButtonClass = `relative grid size-[var(--rfr-video-stage-scroll-size,1.5rem)] shrink-0 place-items-center border-[color:var(--rfr-video-stage-scroll-border,hsl(var(--border)))] bg-[var(--rfr-video-stage-scroll-bg,hsl(var(--background)))] text-[color:var(--rfr-video-stage-scroll-fg,hsl(var(--foreground)))] disabled:pointer-events-none disabled:opacity-[var(--disabled-opacity,0.5)] [&_svg]:size-[calc(var(--rfr-video-stage-scroll-size,1.5rem)*0.58)] rtl:[&_svg]:-scale-x-100 ${button}`

export const videoStageScrollTrackVariants = cva({
  base: 'relative min-h-0 min-w-0 flex-1 overflow-hidden rounded-full bg-[var(--rfr-video-stage-scroll-track-bg,hsl(var(--border)))]',
  variants: {
    axis: {
      horizontal: 'h-[3px]',
      vertical: 'w-[3px]',
    },
  },
  defaultVariants: {
    axis: 'horizontal',
  },
})

/** Thumb; its offset and length along the axis are set inline from the scroll metrics. */
export const videoStageScrollThumbVariants = cva({
  base: 'absolute rounded-full bg-[var(--rfr-video-stage-scroll-thumb-bg,hsl(var(--muted-foreground)))] transition-[inset-inline-start,top,width,height] duration-[calc(var(--rfr-video-stage-duration,var(--transition-duration,150ms))/2)] ease-out motion-reduce:transition-none',
  variants: {
    axis: {
      horizontal: 'inset-y-0',
      vertical: 'inset-x-0',
    },
  },
  defaultVariants: {
    axis: 'horizontal',
  },
})

/**
 * Tile options: the trigger stays at the tile's corner and the actions open
 * inline towards the start of the line. The trigger comes first in the DOM
 * (laid out in reverse), so Tab moves from it straight into the actions.
 */
export const videoStageTileOptionsClass = 'flex min-w-0 flex-row-reverse items-start gap-2'

/** The opened actions, nearest the trigger first; they wrap downward on a small tile. */
export const videoStageTileActionsClass =
  'flex min-w-0 flex-row-reverse flex-wrap items-center gap-2'

/** Round icon button for the options trigger and each action. */
export const videoStageTileButtonClass = `grid size-[var(--rfr-video-stage-control-size,1.75rem)] shrink-0 place-items-center aria-expanded:bg-[var(--rfr-video-stage-control-bg-hover,hsl(var(--accent)))] aria-expanded:text-[color:var(--rfr-video-stage-control-fg-hover,hsl(var(--accent-foreground)))] [&_svg]:size-[calc(var(--rfr-video-stage-control-size,1.75rem)*4/7)] ${pictureButton}`

/** Maximized tile: covers the whole stage, above the layout. */
export const videoStageZoomClass =
  'absolute inset-0 z-30 flex bg-[var(--rfr-video-stage-bg,hsl(var(--background)))]'

/** Minimize button over the maximized tile. */
export const videoStageZoomExitClass = `absolute bottom-3 end-3 z-40 inline-flex h-[var(--rfr-video-stage-exit-height,2.25rem)] items-center gap-2 ps-3 pe-4 text-[length:var(--rfr-video-stage-exit-font-size,var(--font-size-sm,0.875rem))] leading-5 font-medium [&_svg]:size-4 ${pictureButton}`
