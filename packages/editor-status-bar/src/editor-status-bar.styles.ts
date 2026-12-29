import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the editor status bar reads. A brand sets any of them; each falls back to the theme's tokens. */
export const editorStatusBarTokens: TokenContract = {
  name: 'editor-status-bar',
  tokens: {
    bg: { variable: '--rfr-editor-status-bar-bg', fallback: 'hsl(var(--muted))', description: 'The bar' },
    height: { variable: '--rfr-editor-status-bar-height', fallback: '1.5rem', description: 'Height of the bar' },
    'padding-x': { variable: '--rfr-editor-status-bar-padding-x', fallback: '0.75rem', description: 'Room at the left and right end' },
    gap: { variable: '--rfr-editor-status-bar-gap', fallback: '1.5rem', description: 'Least room between the left and the right group' },
    border: { variable: '--rfr-editor-status-bar-border', fallback: 'hsl(var(--border))', description: 'Line along the top' },
    'border-width': { variable: '--rfr-editor-status-bar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    'segment-gap': { variable: '--rfr-editor-status-bar-segment-gap', fallback: '1rem', description: 'Room between segments' },
    'segment-font-size': { variable: '--rfr-editor-status-bar-segment-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
    'segment-fg': { variable: '--rfr-editor-status-bar-segment-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a segment' },
    'segment-muted-fg': { variable: '--rfr-editor-status-bar-segment-muted-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a muted segment' },
    'segment-accent-fg': { variable: '--rfr-editor-status-bar-segment-accent-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of an accent segment' },
  },
}

/**
 * The outer bar — a thin, full-width strip that sits at the bottom of an IDE
 * pane. Uses a monospace font stack so numeric values (line, col) don't shift
 * width as they update.
 */
export const editorStatusBarVariants = cva({
  base: 'flex h-[var(--rfr-editor-status-bar-height,1.5rem)] w-full min-w-0 select-none items-stretch justify-between gap-[var(--rfr-editor-status-bar-gap,1.5rem)] overflow-hidden bg-[var(--rfr-editor-status-bar-bg,hsl(var(--muted)))] px-[var(--rfr-editor-status-bar-padding-x,0.75rem)] font-mono text-[length:var(--rfr-editor-status-bar-segment-font-size,var(--font-size-xs,0.75rem))] [box-shadow:inset_0_var(--rfr-editor-status-bar-border-width,max(1px,var(--border-width,1px)))_var(--rfr-editor-status-bar-border,hsl(var(--border)))]',
  variants: {},
  defaultVariants: {},
})

/**
 * The left or right group that holds a cluster of segments. A segment that no
 * longer fits wraps below the bar, out of sight, so none is ever cut in half.
 */
export const statusBarGroupClass =
  'flex min-w-0 flex-wrap content-start gap-x-[var(--rfr-editor-status-bar-segment-gap,1rem)] overflow-hidden'

/**
 * Added to the left group. It does not give way: shrunk by a fraction of a
 * pixel it would wrap its last segment out of sight.
 */
export const statusBarGroupStartClass =
  'shrink-0 max-w-[calc(100%_-_var(--rfr-editor-status-bar-gap,1.5rem))]'

/** Added to the right group. It is the first to give way where both do not fit. */
export const statusBarGroupEndClass = 'shrink-[100] justify-end'

/**
 * A single segment. The `tone` variant maps to custom properties so adapters
 * never inline colour values.
 */
export const statusBarSegmentVariants = cva({
  base: 'block min-w-0 max-w-full truncate leading-[var(--rfr-editor-status-bar-height,1.5rem)]',
  variants: {
    tone: {
      default: 'text-[color:var(--rfr-editor-status-bar-segment-fg,hsl(var(--foreground)))]',
      muted: 'text-[color:var(--rfr-editor-status-bar-segment-muted-fg,hsl(var(--muted-foreground)))]',
      accent: 'text-[color:var(--rfr-editor-status-bar-segment-accent-fg,hsl(var(--primary-text,var(--primary))))]',
    },
  },
  defaultVariants: {
    tone: 'default',
  },
})
