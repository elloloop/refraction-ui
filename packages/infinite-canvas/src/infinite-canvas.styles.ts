import { buttonVariants } from '@refraction-ui/button'
import { cva, type TokenContract } from '@refraction-ui/shared'
import type { CanvasTransform } from './infinite-canvas.js'

/** What a brand can set of an infinite canvas, on any element around it. */
export const infiniteCanvasTokens = {
  name: 'infinite-canvas',
  tokens: {
    bg: { variable: '--rfr-infinite-canvas-bg', fallback: 'hsl(var(--background))', description: 'The canvas' },
    ring: { variable: '--rfr-infinite-canvas-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the canvas and its buttons' },
    'ring-width': { variable: '--rfr-infinite-canvas-ring-width', fallback: '2px', description: 'Width of that ring' },
    gridFg: { variable: '--rfr-infinite-canvas-grid-fg', fallback: 'hsl(var(--muted-foreground)/0.35)', description: 'Dots of the grid' },
    gridSize: { variable: '--rfr-infinite-canvas-grid-size', fallback: '1px', description: 'Radius of a dot' },
    gridGap: { variable: '--rfr-infinite-canvas-grid-gap', fallback: '1.5rem', description: 'Room between dots at a zoom of 1' },
    controlsBg: { variable: '--rfr-infinite-canvas-controls-bg', fallback: 'hsl(var(--card))', description: 'Panel of the zoom buttons' },
    controlsBorder: { variable: '--rfr-infinite-canvas-controls-border', fallback: 'hsl(var(--border))', description: 'Line around that panel' },
    controlsRadius: { variable: '--rfr-infinite-canvas-controls-radius', fallback: 'var(--radius)', description: 'Corners of that panel' },
    controlsShadow: { variable: '--rfr-infinite-canvas-controls-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of that panel' },
    buttonFg: { variable: '--rfr-infinite-canvas-button-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a zoom button' },
    buttonFgHover: { variable: '--rfr-infinite-canvas-button-fg-hover', fallback: 'hsl(var(--foreground))', description: 'That icon under the pointer' },
    buttonBgHover: { variable: '--rfr-infinite-canvas-button-bg-hover', fallback: 'hsl(var(--muted))', description: 'Zoom button under the pointer' },
    buttonBgActive: { variable: '--rfr-infinite-canvas-button-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Zoom button being pressed' },
    buttonRadius: { variable: '--rfr-infinite-canvas-button-radius', fallback: 'max(0px,calc(var(--radius) - 3px))', description: 'Corners of a zoom button' },
    buttonSize: { variable: '--rfr-infinite-canvas-button-size', fallback: '1.75rem', description: 'Width and height of a zoom button' },
    buttonOpacityDisabled: { variable: '--rfr-infinite-canvas-button-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Zoom button at the end of its range' },
    duration: { variable: '--rfr-infinite-canvas-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover changes' },
  },
} satisfies TokenContract

/**
 * The outer viewport container. `overflow-hidden` clips panned content;
 * `relative` anchors the absolute controls overlay.
 *
 * The `grid` variant adds a dot grid; `canvasGridStyle` moves and scales it
 * with the content. The `pan` variant is a canvas that can be dragged.
 */
export const infiniteCanvasVariants = cva({
  base: [
    'relative overflow-hidden bg-[color:var(--rfr-infinite-canvas-bg,hsl(var(--background)))]',
    // Inside the edge: a frame around the canvas would cut an outer ring off.
    'outline-none focus-visible:[outline:var(--rfr-infinite-canvas-ring-width,2px)_solid_var(--rfr-infinite-canvas-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
  ].join(' '),
  variants: {
    grid: {
      'true':
        'bg-[radial-gradient(circle,var(--rfr-infinite-canvas-grid-fg,hsl(var(--muted-foreground)/0.35))_var(--rfr-infinite-canvas-grid-size,1px),transparent_calc(var(--rfr-infinite-canvas-grid-size,1px)+0.5px))]',
      'false': '',
    },
    pan: {
      // One finger moves the canvas and two zoom it, so the page takes neither.
      'true':
        'cursor-grab touch-none select-none data-[panning]:cursor-grabbing [&_:is(input,textarea,[contenteditable])]:select-text',
      'false': '',
    },
  },
  defaultVariants: {
    grid: 'false',
    pan: 'false',
  },
})

/**
 * Where the dots of the grid are for a transform, so that they move and grow
 * with the content. Zoomed far out they would run together and far in be
 * miles apart, so every second one goes, or one more comes in between.
 */
export function canvasGridStyle({ zoom, x, y }: CanvasTransform): {
  backgroundSize: string
  backgroundPosition: string
} {
  const scale = zoom * 2 ** Math.round(-Math.log2(zoom))
  const gap = `var(--rfr-infinite-canvas-grid-gap, 1.5rem) * ${scale}`
  return {
    backgroundSize: `calc(${gap}) calc(${gap})`,
    // A dot is in the middle of its tile; half a tile back puts one on 0, 0.
    backgroundPosition: `calc(${x}px - ${gap} / 2) calc(${y}px - ${gap} / 2)`,
  }
}

/**
 * The transformed content layer that wraps children.
 * `origin-top-left` matches `transformOrigin: '0 0'` in the React adapter.
 *
 * No `will-change`: a browser then keeps the picture it drew at a zoom of 1,
 * and text zoomed in is blurred.
 */
export const canvasContentClass = 'absolute inset-0 origin-top-left'

/** Zoom-controls cluster — pinned to the bottom corner where a line of text ends. */
export const canvasControlsClass = [
  'absolute bottom-3 end-3 z-10 flex cursor-default items-center gap-0.5 p-0.5',
  // A finger gets 44 pixels for each button, and none of them overlap.
  '[@media(pointer:coarse)]:gap-4 [@media(pointer:coarse)]:p-2.5',
  'rounded-[var(--rfr-infinite-canvas-controls-radius,var(--radius))] border-[length:max(1px,var(--border-width,1px))] border-solid border-[color:var(--rfr-infinite-canvas-controls-border,hsl(var(--border)))]',
  'bg-[var(--rfr-infinite-canvas-controls-bg,hsl(var(--card)))] [box-shadow:var(--rfr-infinite-canvas-controls-shadow,var(--shadow-sm))]',
].join(' ')

/** Individual zoom button: Button's quiet variant with an icon alone. One at the end of its range is `aria-disabled`, and keeps the focus. */
export const canvasZoomButtonVariants = cva({
  base: [
    buttonVariants({ variant: 'ghost', size: 'icon-xs' }),
    'cursor-pointer duration-[var(--rfr-infinite-canvas-duration,var(--transition-duration,150ms))] focus-visible:[outline-offset:-2px]!',
    '[--rfr-button-height-xs:var(--rfr-infinite-canvas-button-size,1.75rem)] [--rfr-button-radius:var(--rfr-infinite-canvas-button-radius,max(0px,calc(var(--radius)-3px)))] [--rfr-button-ring:var(--rfr-infinite-canvas-ring,hsl(var(--ring)))]',
    '[--rfr-button-ghost-fg:var(--rfr-infinite-canvas-button-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-infinite-canvas-button-bg-hover,hsl(var(--muted)))] [--rfr-button-ghost-fg-hover:var(--rfr-infinite-canvas-button-fg-hover,hsl(var(--foreground)))]',
    'relative [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:-inset-2',
    '[&:not([aria-disabled=true])]:active:bg-[var(--rfr-infinite-canvas-button-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
    'aria-disabled:cursor-not-allowed aria-disabled:opacity-[var(--rfr-infinite-canvas-button-opacity-disabled,var(--disabled-opacity,0.5))] aria-disabled:[--rfr-button-ghost-bg-hover:transparent] aria-disabled:[--rfr-button-ghost-fg-hover:var(--rfr-infinite-canvas-button-fg,hsl(var(--muted-foreground)))]',
  ].join(' '),
  variants: {},
  defaultVariants: {},
})

/** The icon in a zoom button. */
export const canvasZoomIconClass = 'h-4 w-4'

/** The icons, each the path of a 24 × 24 drawing in 1.75 wide strokes. */
export const canvasIconPaths = {
  zoomIn: 'M12 5.5v13M5.5 12h13',
  zoomOut: 'M5.5 12h13',
  fit: 'M4 9V6a2 2 0 0 1 2-2h3M15 4h3a2 2 0 0 1 2 2v3M20 15v3a2 2 0 0 1-2 2h-3M9 20H6a2 2 0 0 1-2-2v-3',
} as const
