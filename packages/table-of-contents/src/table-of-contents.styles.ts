import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a table of contents reads. A brand sets any of them; each falls back to the theme's tokens. */
export const tableOfContentsTokens: TokenContract = {
  name: 'table-of-contents',
  tokens: {
    fg: { variable: '--rfr-table-of-contents-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Entries' },
    'fg-hover': { variable: '--rfr-table-of-contents-fg-hover', fallback: 'hsl(var(--foreground))', description: 'An entry under the pointer' },
    'fg-current': { variable: '--rfr-table-of-contents-fg-current', fallback: 'hsl(var(--foreground))', description: 'The section being read' },
    'font-size': { variable: '--rfr-table-of-contents-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-table-of-contents-font-weight', fallback: '400', description: 'Weight of the entries' },
    'font-weight-current': { variable: '--rfr-table-of-contents-font-weight-current', fallback: '500', description: 'Weight of the section being read' },
    'padding-x': { variable: '--rfr-table-of-contents-padding-x', fallback: '0.75rem', description: 'Room between the line and the entries' },
    'padding-y': { variable: '--rfr-table-of-contents-padding-y', fallback: '0.25rem', description: 'Room above and below an entry' },
    indent: { variable: '--rfr-table-of-contents-indent', fallback: '1rem', description: 'How far each deeper level moves in' },
    border: { variable: '--rfr-table-of-contents-border', fallback: 'hsl(var(--border))', description: 'Line along the entries' },
    'border-current': { variable: '--rfr-table-of-contents-border-current', fallback: 'hsl(var(--primary))', description: 'Line beside the section being read' },
    'border-width': { variable: '--rfr-table-of-contents-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the line' },
    'border-current-width': { variable: '--rfr-table-of-contents-border-current-width', fallback: '2px', description: 'Width of the line beside the section being read' },
    radius: { variable: '--rfr-table-of-contents-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the focus ring' },
    ring: { variable: '--rfr-table-of-contents-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-table-of-contents-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time an entry takes to change' },
  },
}

export const tableOfContentsStyles =
  'min-w-0 text-[length:var(--rfr-table-of-contents-font-size,var(--font-size-sm,0.875rem))]'

/** The entries, with one line along their start. */
export const tableOfContentsListStyles =
  'm-0 list-none p-0 border-s-[length:var(--rfr-table-of-contents-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-table-of-contents-border,hsl(var(--border)))]'

export type TableOfContentsDepth = '0' | '1' | '2'

/** How deep a heading level sits: h1 and h2 are at the start, h3 one step in, everything below two. */
export function getTableOfContentsDepth(level = 2): TableOfContentsDepth {
  if (level <= 2) return '0'
  return level === 3 ? '1' : '2'
}

/**
 * One entry. The whole row is the link. The piece of the line beside the
 * section being read takes another colour, so that it is told by more than the
 * colour of its text.
 */
export const tableOfContentsLinkVariants = cva({
  base: [
    'relative block break-words py-[var(--rfr-table-of-contents-padding-y,0.25rem)] pe-1 leading-snug',
    'rounded-e-[var(--rfr-table-of-contents-radius,calc(var(--radius)-2px))] focus-visible:[outline:2px_solid_var(--rfr-table-of-contents-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
    'transition-colors duration-[var(--rfr-table-of-contents-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  ].join(' '),
  variants: {
    active: {
      true: "text-[color:var(--rfr-table-of-contents-fg-current,hsl(var(--foreground)))] [font-weight:var(--rfr-table-of-contents-font-weight-current,500)] before:absolute before:inset-y-0 before:[inset-inline-start:calc(-1*var(--rfr-table-of-contents-border-width,max(1px,var(--border-width,1px))))] before:w-[var(--rfr-table-of-contents-border-current-width,2px)] before:bg-[var(--rfr-table-of-contents-border-current,hsl(var(--primary)))] before:content-['']",
      false:
        'text-[color:var(--rfr-table-of-contents-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-table-of-contents-font-weight,400)] hover:text-[color:var(--rfr-table-of-contents-fg-hover,hsl(var(--foreground)))]',
    },
    depth: {
      '0': 'ps-[var(--rfr-table-of-contents-padding-x,0.75rem)]',
      '1': 'ps-[calc(var(--rfr-table-of-contents-padding-x,0.75rem)+var(--rfr-table-of-contents-indent,1rem))]',
      '2': 'ps-[calc(var(--rfr-table-of-contents-padding-x,0.75rem)+2*var(--rfr-table-of-contents-indent,1rem))]',
    },
  },
  defaultVariants: {
    active: 'false',
    depth: '0',
  },
})
