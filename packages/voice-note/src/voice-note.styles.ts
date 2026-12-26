import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a voice note reads. A brand sets any of them; each
 * falls back to the theme's tokens. The play and speed buttons are Buttons and
 * read Button's (`--rfr-button-bg`, …).
 */
export const voiceNoteTokens: TokenContract = {
  name: 'voice-note',
  tokens: {
    bg: { variable: '--rfr-voice-note-bg', fallback: 'hsl(var(--card))', description: 'Surface' },
    fg: { variable: '--rfr-voice-note-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text on the surface' },
    border: { variable: '--rfr-voice-note-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'error-border': { variable: '--rfr-voice-note-error-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.5)', description: 'Outline when the audio cannot be played' },
    'border-width': { variable: '--rfr-voice-note-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-voice-note-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-voice-note-shadow', fallback: 'none', description: 'Shadow' },
    'padding-x': { variable: '--rfr-voice-note-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-voice-note-padding-y', fallback: '0.5rem', description: 'Room above and below' },
    gap: { variable: '--rfr-voice-note-gap', fallback: '0.75rem', description: 'Room between the buttons and the waveform' },
    'max-width': { variable: '--rfr-voice-note-max-width', fallback: '24rem', description: 'Width at which it stops growing' },
    'played-fg': { variable: '--rfr-voice-note-played-fg', fallback: 'hsl(var(--primary))', description: 'Bars already played' },
    'unplayed-fg': { variable: '--rfr-voice-note-unplayed-fg', fallback: 'hsl(var(--muted-foreground)/0.45)', description: 'Bars still to play' },
    'playhead-bg': { variable: '--rfr-voice-note-playhead-bg', fallback: 'hsl(var(--foreground))', description: 'The line at the current position' },
    'playhead-width': { variable: '--rfr-voice-note-playhead-width', fallback: '2px', description: 'Width of that line' },
    'meta-fg': { variable: '--rfr-voice-note-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Clock and loading text' },
    'speed-fg': { variable: '--rfr-voice-note-speed-fg', fallback: 'var(--rfr-voice-note-fg,var(--rfr-button-ghost-fg,hsl(var(--foreground))))', description: 'Speed button' },
    'error-fg': { variable: '--rfr-voice-note-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Error text' },
    'meta-font-size': { variable: '--rfr-voice-note-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the clock and the status' },
    ring: { variable: '--rfr-voice-note-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the waveform' },
  },
}

/** The player row: play button, scrubber + clock, speed control. */
export const voiceNoteVariants = cva({
  base: [
    'flex w-full max-w-[var(--rfr-voice-note-max-width,24rem)] items-start gap-[var(--rfr-voice-note-gap,0.75rem)]',
    'rounded-[var(--rfr-voice-note-radius,var(--card-radius,var(--radius)))]',
    'border-[length:var(--rfr-voice-note-border-width,max(1px,var(--border-width,1px)))] border-solid',
    'bg-[var(--rfr-voice-note-bg,hsl(var(--card)))] text-[color:var(--rfr-voice-note-fg,hsl(var(--card-foreground)))]',
    '[box-shadow:var(--rfr-voice-note-shadow,none)]',
    'px-[var(--rfr-voice-note-padding-x,0.75rem)] py-[var(--rfr-voice-note-padding-y,0.5rem)]',
  ].join(' '),
  variants: {
    // The error message and icon carry the meaning; the border only echoes it.
    error: {
      true: 'border-[color:var(--rfr-voice-note-error-border,hsl(var(--destructive-text,var(--destructive))/0.5))]',
      false: 'border-[color:var(--rfr-voice-note-border,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    error: 'false',
  },
})

/** Extra class on the play IconButton: it sits in the middle of the scrubber beside it. */
export const voiceNoteToggleClass = 'my-0.5'

/** Column holding the scrubber above the clock / status line. */
export const voiceNoteBodyClass = 'flex min-w-0 flex-1 flex-col'

/**
 * The focusable scrubber (`role="slider"`). `min-h-11` keeps a 44 px pointer
 * target around the short waveform; `touch-none` stops touch-drag from
 * scrolling the page while seeking.
 */
export const voiceNoteTrackVariants = cva({
  base: [
    'relative flex min-h-11 w-full touch-none select-none items-center rounded-[calc(var(--radius)-2px)]',
    'focus-visible:[outline:2px_solid_var(--rfr-voice-note-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  ].join(' '),
  variants: {
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--disabled-opacity,0.5)]',
      false: 'cursor-pointer',
    },
  },
  defaultVariants: {
    disabled: 'false',
  },
})

/** Wrapper for the two stacked waveform layers and the playhead. Time runs the way the text does. */
export const voiceNoteWaveformClass = 'pointer-events-none relative w-full rtl:-scale-x-100'

/** Bars not yet played (the waveform canvas draws in `currentColor`). */
export const voiceNoteUnplayedClass =
  'text-[color:var(--rfr-voice-note-unplayed-fg,hsl(var(--muted-foreground)/0.45))]'

/** Bars already played, clipped to the progress by an inline `clip-path`. */
export const voiceNotePlayedClass =
  'absolute inset-0 text-[color:var(--rfr-voice-note-played-fg,hsl(var(--primary)))]'

/**
 * The playhead: a position cue that does not rely on the played / unplayed
 * colour difference.
 */
export const voiceNotePlayheadClass =
  'absolute inset-y-0 w-[var(--rfr-voice-note-playhead-width,2px)] -translate-x-1/2 rounded-full bg-[var(--rfr-voice-note-playhead-bg,hsl(var(--foreground)))]'

/** Clock / status line under the scrubber. */
export const voiceNoteMetaClass =
  'flex min-h-4 items-center gap-1 text-[length:var(--rfr-voice-note-meta-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums'

/** Clock and status text, by tone. An icon stays on the first line of words that wrap. */
export const voiceNoteStatusVariants = cva({
  base: 'inline-flex items-start gap-1',
  variants: {
    tone: {
      muted: 'text-[color:var(--rfr-voice-note-meta-fg,hsl(var(--muted-foreground)))]',
      error: 'text-[color:var(--rfr-voice-note-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    tone: 'muted',
  },
})

/** Loading spinner; it stops under `prefers-reduced-motion`. */
export const voiceNoteSpinnerClass =
  'mt-0.5 size-3 shrink-0 rounded-full border-2 border-current border-t-transparent motion-safe:animate-spin motion-reduce:animate-none'

/** Small status icon (error glyph). */
export const voiceNoteStatusIconClass = 'mt-0.5 size-3 shrink-0'

/**
 * Extra classes on the speed Button: a 44 px target (min sizes win over
 * Button's height) and digits of one width, so the row does not shift. It sits
 * on the note's surface, so at rest it has the color of the text there.
 */
export const voiceNoteSpeedClass = [
  'min-h-11 min-w-11 -me-1 shrink-0 tabular-nums',
  'not-hover:!text-[color:var(--rfr-voice-note-speed-fg,var(--rfr-voice-note-fg,var(--rfr-button-ghost-fg,hsl(var(--foreground)))))]',
].join(' ')
