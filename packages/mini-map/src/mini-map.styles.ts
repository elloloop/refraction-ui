import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a mini map, on any element around it. */
export const miniMapTokens = {
  name: 'mini-map',
  tokens: {
    bg: { variable: '--rfr-mini-map-bg', fallback: 'hsl(var(--card))', description: 'The box' },
    border: { variable: '--rfr-mini-map-border', fallback: 'hsl(var(--border))', description: 'Line around the box' },
    borderWidth: { variable: '--rfr-mini-map-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    radius: { variable: '--rfr-mini-map-radius', fallback: 'var(--radius)', description: 'Corners of the box' },
    shadow: { variable: '--rfr-mini-map-shadow', fallback: 'none', description: 'Shadow of the box, for one that lies over a canvas' },
    ring: { variable: '--rfr-mini-map-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a map that moves the viewport' },
    'ring-width': { variable: '--rfr-mini-map-ring-width', fallback: '2px', description: 'Width of that ring' },
    dotBg: { variable: '--rfr-mini-map-dot-bg', fallback: 'hsl(var(--muted-foreground)/0.4)', description: 'Fill of an item' },
    dotRadius: { variable: '--rfr-mini-map-dot-radius', fallback: 'min(2px,var(--radius))', description: 'Corners of an item' },
    viewportBg: { variable: '--rfr-mini-map-viewport-bg', fallback: 'hsl(var(--primary)/0.08)', description: 'Fill of the viewport' },
    viewportBorder: { variable: '--rfr-mini-map-viewport-border', fallback: 'hsl(var(--primary))', description: 'Line around the viewport' },
    viewportBorderWidth: { variable: '--rfr-mini-map-viewport-border-width', fallback: '1.5px', description: 'Width of that line' },
    viewportRadius: { variable: '--rfr-mini-map-viewport-radius', fallback: 'max(min(3px,var(--radius)),calc(var(--radius) - 3px))', description: 'Corners of the viewport, which follow those of the box' },
  },
} satisfies TokenContract

/**
 * The outer minimap box: small, rounded, bordered, card background.
 * The `interactive` variant switches to grab cursor for clickable minimaps.
 */
export const miniMapVariants = cva({
  base: [
    'relative box-border overflow-hidden select-none bg-[var(--rfr-mini-map-bg,hsl(var(--card)))]',
    'rounded-[var(--rfr-mini-map-radius,var(--radius))] border-[length:var(--rfr-mini-map-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-mini-map-border,hsl(var(--border)))]',
    '[box-shadow:var(--rfr-mini-map-shadow,none)]',
  ].join(' '),
  variants: {
    interactive: {
      true: [
        // The finger moves the viewport, not the page.
        'cursor-grab touch-none active:cursor-grabbing',
        'outline-none focus-visible:[outline:var(--rfr-mini-map-ring-width,2px)_solid_var(--rfr-mini-map-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    interactive: 'false',
  },
})

/**
 * Holds the dots and the viewport. It reaches under the line of the box, so
 * that places count from the outer edge and the content sits in the middle.
 */
export const miniMapContentClass =
  'pointer-events-none absolute inset-[calc(-1*var(--rfr-mini-map-border-width,max(1px,var(--border-width,1px))))]'

/** A single node dot in the minimap (represents one `MiniMapItem`). */
export const miniMapDotClass =
  'absolute rounded-[var(--rfr-mini-map-dot-radius,min(2px,var(--radius)))] bg-[var(--rfr-mini-map-dot-bg,hsl(var(--muted-foreground)/0.4))]'

/** The viewport indicator rectangle: a primary line and a trace of its fill. */
export const miniMapViewportClass = [
  'absolute box-border rounded-[var(--rfr-mini-map-viewport-radius,max(min(3px,var(--radius)),calc(var(--radius)_-_3px)))] bg-[var(--rfr-mini-map-viewport-bg,hsl(var(--primary)/0.08))]',
  'border-[length:var(--rfr-mini-map-viewport-border-width,1.5px)] border-solid border-[color:var(--rfr-mini-map-viewport-border,hsl(var(--primary)))]',
].join(' ')
