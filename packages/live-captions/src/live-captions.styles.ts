import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property live captions read. A brand sets any of them; each falls back to the theme's tokens. */
export const liveCaptionsTokens: TokenContract = {
  name: 'live-captions',
  tokens: {
    bg: { variable: '--rfr-live-captions-bg', fallback: 'hsl(var(--card)/0.92)', description: 'Surface. Slightly see-through, over a blur of what is behind it' },
    fg: { variable: '--rfr-live-captions-fg', fallback: 'hsl(var(--card-foreground))', description: 'Finished captions' },
    'interim-fg': { variable: '--rfr-live-captions-interim-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The line still being heard' },
    'speaker-fg': { variable: '--rfr-live-captions-speaker-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name of the speaker' },
    'speaker-font-weight': { variable: '--rfr-live-captions-speaker-font-weight', fallback: '500', description: 'Weight of the name' },
    border: { variable: '--rfr-live-captions-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-live-captions-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-live-captions-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-live-captions-shadow', fallback: 'var(--shadow-md)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-live-captions-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-live-captions-padding-y', fallback: '0.75rem', description: 'Room above and below' },
    'max-width': { variable: '--rfr-live-captions-max-width', fallback: '42rem', description: 'Width at which it stops growing' },
    gap: { variable: '--rfr-live-captions-gap', fallback: '0.25rem', description: 'Room between two captions' },
    'font-size': { variable: '--rfr-live-captions-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
  },
}

/**
 * Caption overlay container: a translucent surface centred over its positioned
 * ancestor (e.g. a video element).
 */
export const liveCaptionsVariants = cva({
  base: 'mx-auto max-w-[var(--rfr-live-captions-max-width,42rem)]',
  variants: {
    /** Controls how the container is positioned in the layout. */
    position: {
      /** Sits in normal document flow (default). */
      static: 'relative w-full',
      /**
       * Over a positioned ancestor, at its foot and 1rem in from it. Any class
       * that places it wins over these. It has no width of its own, which would
       * push it out on the right.
       */
      absolute: 'absolute [:where(&)]:inset-x-4 [:where(&)]:bottom-4',
    },
    /**
     * Before the first caption the log stays in the page, so a screen reader
     * announces what arrives, and draws no empty box.
     */
    empty: {
      true: '',
      false: [
        'flex flex-col gap-[var(--rfr-live-captions-gap,0.25rem)]',
        'rounded-[var(--rfr-live-captions-radius,var(--card-radius,var(--radius)))]',
        'border-[length:var(--rfr-live-captions-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-live-captions-border,hsl(var(--border)))]',
        'bg-[var(--rfr-live-captions-bg,hsl(var(--card)/0.92))] backdrop-blur-sm',
        '[box-shadow:var(--rfr-live-captions-shadow,var(--shadow-md))]',
        'px-[var(--rfr-live-captions-padding-x,1rem)] py-[var(--rfr-live-captions-padding-y,0.75rem)]',
      ].join(' '),
    },
  },
  defaultVariants: {
    position: 'static',
    empty: 'false',
  },
})

/**
 * A single cue line inside the overlay.
 * Non-final (interim) cues are muted and italic, to signal they may change.
 */
export const liveCaptionsCueVariants = cva({
  base: 'text-[length:var(--rfr-live-captions-font-size,var(--font-size-sm,0.875rem))] leading-snug [overflow-wrap:anywhere]',
  variants: {
    interim: {
      true: 'italic text-[color:var(--rfr-live-captions-interim-fg,hsl(var(--muted-foreground)))]',
      false: 'text-[color:var(--rfr-live-captions-fg,hsl(var(--card-foreground)))]',
    },
  },
  defaultVariants: {
    interim: 'false',
  },
})

/** Speaker-name prefix — quieter than the words, and heavier so it still reads as a name. */
export const liveCaptionsSpeakerClass =
  '[font-weight:var(--rfr-live-captions-speaker-font-weight,500)] text-[color:var(--rfr-live-captions-speaker-fg,hsl(var(--muted-foreground)))]'
