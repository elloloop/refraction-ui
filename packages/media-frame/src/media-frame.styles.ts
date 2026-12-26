import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a media frame reads. */
export const mediaFrameTokens: TokenContract = {
  name: 'media-frame',
  tokens: {
    bg: { variable: '--rfr-media-frame-bg', fallback: 'hsl(var(--muted))', description: 'Surface behind the media' },
    'bg-tertiary': { variable: '--rfr-media-frame-bg-tertiary', fallback: 'hsl(var(--tertiary))', description: 'The same, in the tertiary tone' },
    border: { variable: '--rfr-media-frame-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Edge' },
    'border-width': { variable: '--rfr-media-frame-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Its width' },
    radius: { variable: '--rfr-media-frame-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    'label-bg': { variable: '--rfr-media-frame-label-bg', fallback: 'hsl(var(--background)/0.85)', description: 'Caption' },
    'label-fg': { variable: '--rfr-media-frame-label-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the caption' },
    'label-tertiary-bg': { variable: '--rfr-media-frame-label-tertiary-bg', fallback: 'hsl(var(--tertiary)/0.85)', description: 'Caption in the tertiary tone' },
    'label-tertiary-fg': { variable: '--rfr-media-frame-label-tertiary-fg', fallback: 'hsl(var(--tertiary-foreground))', description: 'Its text' },
    'label-radius': { variable: '--rfr-media-frame-label-radius', fallback: 'calc(var(--radius)-4px)', description: 'Corners of the caption' },
    'label-font-size': { variable: '--rfr-media-frame-label-font-size', fallback: '0.6875rem', description: 'Text size of the caption' },
    'label-font-weight': { variable: '--rfr-media-frame-label-font-weight', fallback: '500', description: 'Weight of the caption' },
  },
}

/**
 * Frame root. The media inside keeps its own colours; only the letterbox
 * behind it (visible while media loads, or where it does not cover the box)
 * follows the tone.
 */
export const mediaFrameVariants = cva({
  base: 'relative overflow-hidden rounded-[var(--rfr-media-frame-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-media-frame-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-media-frame-border,hsl(var(--border-subtle,var(--border))))]',
  variants: {
    tone: {
      default: 'bg-[var(--rfr-media-frame-bg,hsl(var(--muted)))]',
      tertiary: 'bg-[var(--rfr-media-frame-bg-tertiary,hsl(var(--tertiary)))]',
    },
  },
  defaultVariants: {
    tone: 'default',
  },
})

/**
 * Corner caption, on one line and never wider than the frame. Positions are
 * logical, so `start` and `end` follow the writing direction.
 */
export const mediaFrameLabelVariants = cva({
  base: 'pointer-events-none absolute z-10 max-w-[calc(100%-0.75rem)] truncate rounded-[var(--rfr-media-frame-label-radius,calc(var(--radius)-4px))] px-1.5 py-0.5 font-mono leading-tight tabular-nums text-[length:var(--rfr-media-frame-label-font-size,0.6875rem)] [font-weight:var(--rfr-media-frame-label-font-weight,500)]',
  variants: {
    tone: {
      default:
        'bg-[var(--rfr-media-frame-label-bg,hsl(var(--background)/0.85))] text-[color:var(--rfr-media-frame-label-fg,hsl(var(--foreground)))]',
      tertiary:
        'bg-[var(--rfr-media-frame-label-tertiary-bg,hsl(var(--tertiary)/0.85))] text-[color:var(--rfr-media-frame-label-tertiary-fg,hsl(var(--tertiary-foreground)))]',
    },
    position: {
      'top-start': 'start-1.5 top-1.5',
      'top-end': 'end-1.5 top-1.5',
      'bottom-start': 'bottom-1.5 start-1.5',
      'bottom-end': 'bottom-1.5 end-1.5',
    },
  },
  defaultVariants: {
    tone: 'default',
    position: 'top-start',
  },
})
