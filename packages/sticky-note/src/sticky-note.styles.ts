import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a sticky note reads. A brand sets any of them; each falls back to the theme's tokens. */
export const stickyNoteTokens: TokenContract = {
  name: 'sticky-note',
  tokens: {
    'yellow-bg': { variable: '--rfr-sticky-note-yellow-bg', fallback: 'hsl(var(--category-3-wash,var(--muted)))', description: 'Paper, yellow' },
    'yellow-fg': { variable: '--rfr-sticky-note-yellow-fg', fallback: 'hsl(var(--category-3-foreground,var(--foreground)))', description: 'Text on yellow' },
    'pink-bg': { variable: '--rfr-sticky-note-pink-bg', fallback: 'hsl(var(--category-4-wash,var(--muted)))', description: 'Paper, pink' },
    'pink-fg': { variable: '--rfr-sticky-note-pink-fg', fallback: 'hsl(var(--category-4-foreground,var(--foreground)))', description: 'Text on pink' },
    'blue-bg': { variable: '--rfr-sticky-note-blue-bg', fallback: 'hsl(var(--category-5-wash,var(--muted)))', description: 'Paper, blue' },
    'blue-fg': { variable: '--rfr-sticky-note-blue-fg', fallback: 'hsl(var(--category-5-foreground,var(--foreground)))', description: 'Text on blue' },
    'green-bg': { variable: '--rfr-sticky-note-green-bg', fallback: 'hsl(var(--category-6-wash,var(--muted)))', description: 'Paper, green' },
    'green-fg': { variable: '--rfr-sticky-note-green-fg', fallback: 'hsl(var(--category-6-foreground,var(--foreground)))', description: 'Text on green' },
    'purple-bg': { variable: '--rfr-sticky-note-purple-bg', fallback: 'hsl(var(--category-8-wash,var(--muted)))', description: 'Paper, purple' },
    'purple-fg': { variable: '--rfr-sticky-note-purple-fg', fallback: 'hsl(var(--category-8-foreground,var(--foreground)))', description: 'Text on purple' },
    'orange-bg': { variable: '--rfr-sticky-note-orange-bg', fallback: 'hsl(var(--category-7-wash,var(--muted)))', description: 'Paper, orange' },
    'orange-fg': { variable: '--rfr-sticky-note-orange-fg', fallback: 'hsl(var(--category-7-foreground,var(--foreground)))', description: 'Text on orange' },
    border: { variable: '--rfr-sticky-note-border', fallback: 'hsl(var(--foreground)/0.08)', description: 'Hairline at the edge, which parts notes that overlap' },
    'border-width': { variable: '--rfr-sticky-note-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that hairline' },
    radius: { variable: '--rfr-sticky-note-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-sticky-note-shadow', fallback: 'var(--shadow-md)', description: 'Shadow' },
    'shadow-active': { variable: '--rfr-sticky-note-shadow-active', fallback: 'var(--shadow-lg)', description: 'Shadow while it is dragged' },
    padding: { variable: '--rfr-sticky-note-padding', fallback: '1rem', description: 'Room around the text' },
    gap: { variable: '--rfr-sticky-note-gap', fallback: '0.5rem', description: 'Room between text and author' },
    'min-width': { variable: '--rfr-sticky-note-min-width', fallback: '10rem', description: 'Narrowest a note gets' },
    'min-height': { variable: '--rfr-sticky-note-min-height', fallback: '7.5rem', description: 'Shortest a note gets' },
    'max-width': { variable: '--rfr-sticky-note-max-width', fallback: 'none', description: 'Widest a note gets. One placed by its x and y stops at 15rem when this is not set' },
    'font-size': { variable: '--rfr-sticky-note-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the note' },
    'author-font-size': { variable: '--rfr-sticky-note-author-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the author' },
    'author-font-weight': { variable: '--rfr-sticky-note-author-font-weight', fallback: '500', description: 'Weight of the author' },
    ring: { variable: '--rfr-sticky-note-ring', fallback: 'hsl(var(--ring))', description: 'Ring around the note while its text is edited' },
  },
}

/**
 * Note container with color variant.
 *
 * The papers are the theme's category colors: a soft tint with text that reads
 * on it, dark paper in a dark theme. A note being edited shows the focus ring
 * itself, as its text field has no edge of its own.
 */
export const stickyNoteVariants = cva({
  base: [
    'relative inline-flex flex-col gap-[var(--rfr-sticky-note-gap,0.5rem)]',
    'rounded-[var(--rfr-sticky-note-radius,calc(var(--radius)-2px))] p-[var(--rfr-sticky-note-padding,1rem)]',
    'border-[length:var(--rfr-sticky-note-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-sticky-note-border,hsl(var(--foreground)/0.08))]',
    'min-w-[var(--rfr-sticky-note-min-width,10rem)] min-h-[var(--rfr-sticky-note-min-height,7.5rem)]',
    '[box-shadow:var(--rfr-sticky-note-shadow,var(--shadow-md))]',
    'has-[textarea:focus-visible]:[outline:2px_solid_var(--rfr-sticky-note-ring,hsl(var(--ring)))] has-[textarea:focus-visible]:[outline-offset:2px]',
  ].join(' '),
  variants: {
    color: {
      yellow: 'bg-[var(--rfr-sticky-note-yellow-bg,hsl(var(--category-3-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-yellow-fg,hsl(var(--category-3-foreground,var(--foreground))))]',
      pink: 'bg-[var(--rfr-sticky-note-pink-bg,hsl(var(--category-4-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-pink-fg,hsl(var(--category-4-foreground,var(--foreground))))]',
      blue: 'bg-[var(--rfr-sticky-note-blue-bg,hsl(var(--category-5-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-blue-fg,hsl(var(--category-5-foreground,var(--foreground))))]',
      green: 'bg-[var(--rfr-sticky-note-green-bg,hsl(var(--category-6-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-green-fg,hsl(var(--category-6-foreground,var(--foreground))))]',
      purple: 'bg-[var(--rfr-sticky-note-purple-bg,hsl(var(--category-8-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-purple-fg,hsl(var(--category-8-foreground,var(--foreground))))]',
      orange: 'bg-[var(--rfr-sticky-note-orange-bg,hsl(var(--category-7-wash,var(--muted))))] text-[color:var(--rfr-sticky-note-orange-fg,hsl(var(--category-7-foreground,var(--foreground))))]',
    },
    /** A finger on a note that can be dragged moves the note, not the page. */
    draggable: {
      true: 'cursor-grab touch-none select-none [&_textarea]:select-text active:cursor-grabbing active:[box-shadow:var(--rfr-sticky-note-shadow-active,var(--shadow-lg))]',
      false: '',
    },
    /** A note placed by its x and y: on a board nothing else keeps a long line from running on. */
    placed: {
      true: '[:where(&)]:max-w-[var(--rfr-sticky-note-max-width,15rem)]',
      false: '[:where(&)]:max-w-[var(--rfr-sticky-note-max-width,none)]',
    },
  },
  defaultVariants: {
    color: 'yellow',
    draggable: 'false',
    placed: 'false',
  },
})

/** Class for the editable/static text area inside the note. */
export const stickyNoteTextClass =
  `grow w-full bg-transparent text-[length:var(--rfr-sticky-note-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-sticky-note-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] outline-none [overflow-wrap:anywhere]`

/**
 * Added to the text field: it grows with its text, and on a touch screen its
 * letters are large enough that a phone does not zoom in to it.
 */
export const stickyNoteFieldClass = `resize-none overflow-hidden placeholder:text-current placeholder:opacity-75 ${touchTextClass}`

/** Class for the author rendered in the note footer: smaller, never fainter, so it stays readable on the paper. */
export const stickyNoteAuthorClass =
  'mt-auto max-w-full truncate text-[length:var(--rfr-sticky-note-author-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-sticky-note-author-font-weight,500)]'
