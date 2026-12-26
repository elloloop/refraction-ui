import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonVariants } from '@refraction-ui/button'

/**
 * Every custom property a live transcript reads. A brand sets any of them; each
 * falls back to the theme's tokens. The jump-to-live control is an outline
 * Button and reads Button's (`--rfr-button-outline-bg`, …).
 */
export const liveTranscriptTokens: TokenContract = {
  name: 'live-transcript',
  tokens: {
    padding: { variable: '--rfr-live-transcript-padding', fallback: '1rem', description: 'Room around the transcript' },
    gap: { variable: '--rfr-live-transcript-gap', fallback: '1rem', description: 'Room between two speakers' },
    'padding-compact': { variable: '--rfr-live-transcript-padding-compact', fallback: '0.75rem', description: 'Room around the transcript, compact' },
    'gap-compact': { variable: '--rfr-live-transcript-gap-compact', fallback: '0.5rem', description: 'Room between two speakers, compact' },
    ring: { variable: '--rfr-live-transcript-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the scrolling panel' },
    'me-bg': { variable: '--rfr-live-transcript-me-bg', fallback: 'hsl(var(--primary-soft,var(--accent))/0.9)', description: 'Bubble of your own side' },
    'them-bg': { variable: '--rfr-live-transcript-them-bg', fallback: 'hsl(var(--muted))', description: 'Bubble of the other side' },
    'bubble-radius': { variable: '--rfr-live-transcript-bubble-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a bubble' },
    'bubble-padding-x': { variable: '--rfr-live-transcript-bubble-padding-x', fallback: '0.75rem', description: 'Room left and right in a bubble' },
    'bubble-padding-y': { variable: '--rfr-live-transcript-bubble-padding-y', fallback: '0.5rem', description: 'Room above and below in a bubble' },
    'speaker-fg': { variable: '--rfr-live-transcript-speaker-fg', fallback: 'hsl(var(--foreground))', description: 'Name of the speaker, unless the entry brings a colour' },
    'speaker-font-size': { variable: '--rfr-live-transcript-speaker-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name' },
    'speaker-font-weight': { variable: '--rfr-live-transcript-speaker-font-weight', fallback: '600', description: 'Weight of the name' },
    'timestamp-fg': { variable: '--rfr-live-transcript-timestamp-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Time beside the name' },
    'timestamp-font-size': { variable: '--rfr-live-transcript-timestamp-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time' },
    fg: { variable: '--rfr-live-transcript-fg', fallback: 'hsl(var(--foreground)/0.85)', description: 'What was said' },
    'interim-fg': { variable: '--rfr-live-transcript-interim-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The line still being heard' },
    'interim-decoration': { variable: '--rfr-live-transcript-interim-decoration', fallback: 'hsl(var(--primary)/0.6)', description: 'Dots under that line' },
    'font-size': { variable: '--rfr-live-transcript-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of what was said' },
  },
}

/**
 * Scroll container that wraps all speaker blocks.
 * The `compact` variant tightens the gap between blocks. The focus ring is
 * inside the edge, where a clipping parent cannot cut it off.
 */
export const liveTranscriptVariants = cva({
  base: 'flex flex-col overflow-y-auto focus-visible:[outline:2px_solid_var(--rfr-live-transcript-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
  variants: {
    compact: {
      true: 'gap-[var(--rfr-live-transcript-gap-compact,0.5rem)] p-[var(--rfr-live-transcript-padding-compact,0.75rem)]',
      false: 'gap-[var(--rfr-live-transcript-gap,1rem)] p-[var(--rfr-live-transcript-padding,1rem)]',
    },
  },
  defaultVariants: {
    compact: 'false',
  },
})

const bubbleClass =
  'max-w-[85%] rounded-[var(--rfr-live-transcript-bubble-radius,var(--card-radius,var(--radius)))] px-[var(--rfr-live-transcript-bubble-padding-x,0.75rem)] py-[var(--rfr-live-transcript-bubble-padding-y,0.5rem)]'

/**
 * A single grouped speaker block (header + text lines). On a two-sided
 * transcript, "me" sits at the end edge and "them" at the start edge, each in
 * its own bubble, so the sides read by position as well as by colour. The
 * "me" tint stays light enough for muted text (timestamps, interim lines) to
 * keep 4.5:1 contrast in every built-in theme.
 */
export const transcriptBlockVariants = cva({
  base: 'flex flex-col',
  variants: {
    compact: {
      true: 'gap-0.5',
      false: 'gap-1',
    },
    side: {
      me: `self-end bg-[var(--rfr-live-transcript-me-bg,hsl(var(--primary-soft,var(--accent))/0.9))] ${bubbleClass}`,
      them: `self-start bg-[var(--rfr-live-transcript-them-bg,hsl(var(--muted)))] ${bubbleClass}`,
      none: '',
    },
  },
  defaultVariants: {
    compact: 'false',
    side: 'none',
  },
})

/** The row containing the speaker name and optional timestamp. */
export const transcriptSpeakerRowClass =
  'flex items-baseline gap-2'

/** Speaker name badge / label. */
export const transcriptSpeakerNameClass =
  'min-w-0 text-[length:var(--rfr-live-transcript-speaker-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-live-transcript-speaker-font-weight,600)] text-[color:var(--rfr-live-transcript-speaker-fg,hsl(var(--foreground)))]'

/** Timestamp displayed beside the speaker name. */
export const transcriptTimestampClass =
  'shrink-0 text-[length:var(--rfr-live-transcript-timestamp-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-live-transcript-timestamp-fg,hsl(var(--muted-foreground)))] tabular-nums'

/**
 * A single line of transcript text. An interim line (still being heard) is
 * muted with a dotted underline, so "not final yet" does not rest on colour.
 */
export const transcriptTextLineVariants = cva({
  base: 'text-[length:var(--rfr-live-transcript-font-size,var(--font-size-sm,0.875rem))] leading-relaxed [overflow-wrap:anywhere]',
  variants: {
    interim: {
      true: 'text-[color:var(--rfr-live-transcript-interim-fg,hsl(var(--muted-foreground)))] underline decoration-dotted decoration-2 underline-offset-4 decoration-[color:var(--rfr-live-transcript-interim-decoration,hsl(var(--primary)/0.6))]',
      false: 'text-[color:var(--rfr-live-transcript-fg,hsl(var(--foreground)/0.85))]',
    },
  },
  defaultVariants: {
    interim: 'false',
  },
})

/**
 * Holds the jump-to-live control at the bottom of the visible area while the
 * reader is scrolled back. It takes no height, so showing or hiding the
 * control never shifts the lines, and lets clicks through beside it.
 */
export const transcriptJumpToLiveBarClass =
  'pointer-events-none sticky bottom-0 flex h-0 items-end justify-center overflow-visible'

/** The jump-to-live control: a small outline Button, lifted off the lines it floats over. */
export const transcriptJumpToLiveButtonClass = `${buttonVariants({ variant: 'outline', size: 'sm' })} [--rfr-button-shadow:var(--dropdown-shadow)] pointer-events-auto mb-2 shrink-0 gap-1.5`
