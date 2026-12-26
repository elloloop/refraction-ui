import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { ColorChipCategory } from './color-chip.js'

/** Every custom property a brand can set on a ColorChip. */
export const colorChipTokens: TokenContract = {
  name: 'color-chip',
  tokens: {
    radius: { variable: '--rfr-color-chip-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners' },
    'padding-x': { variable: '--rfr-color-chip-padding-x', fallback: '0.625rem', description: 'Side padding' },
    'padding-y': { variable: '--rfr-color-chip-padding-y', fallback: '0.125rem', description: 'Top and bottom padding' },
    gap: { variable: '--rfr-color-chip-gap', fallback: '0.375rem', description: 'Room between dot, label, hint and pencil' },
    'font-size': { variable: '--rfr-color-chip-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-color-chip-font-weight', fallback: '500', description: 'Weight of the label' },
    'hint-font-weight': { variable: '--rfr-color-chip-hint-font-weight', fallback: '400', description: 'Weight of the hint' },
    border: { variable: '--rfr-color-chip-border', fallback: 'transparent', description: 'Outline' },
    'border-hover': { variable: '--rfr-color-chip-border-hover', fallback: 'color-mix(in srgb,currentColor 40%,transparent)', description: 'Outline of an editable chip under the pointer' },
    'border-width': { variable: '--rfr-color-chip-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-color-chip-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of an editable chip' },
    'dot-size': { variable: '--rfr-color-chip-dot-size', fallback: '0.5rem', description: 'Dot' },
    'dot-radius': { variable: '--rfr-color-chip-dot-radius', fallback: '9999px', description: 'Corners of the dot' },
    'icon-size': { variable: '--rfr-color-chip-icon-size', fallback: '0.75rem', description: 'Pencil of an editable chip' },
    '1-bg': { variable: '--rfr-color-chip-1-bg', fallback: 'hsl(var(--category-1-wash,var(--muted)))', description: 'Fill, category 1' },
    '1-fg': { variable: '--rfr-color-chip-1-fg', fallback: 'hsl(var(--category-1-foreground,var(--foreground)))', description: 'Text, category 1' },
    'dot-1-bg': { variable: '--rfr-color-chip-dot-1-bg', fallback: 'hsl(var(--category-1,var(--muted-foreground)))', description: 'Dot, category 1' },
    '2-bg': { variable: '--rfr-color-chip-2-bg', fallback: 'hsl(var(--category-2-wash,var(--muted)))', description: 'Fill, category 2' },
    '2-fg': { variable: '--rfr-color-chip-2-fg', fallback: 'hsl(var(--category-2-foreground,var(--foreground)))', description: 'Text, category 2' },
    'dot-2-bg': { variable: '--rfr-color-chip-dot-2-bg', fallback: 'hsl(var(--category-2,var(--muted-foreground)))', description: 'Dot, category 2' },
    '3-bg': { variable: '--rfr-color-chip-3-bg', fallback: 'hsl(var(--category-3-wash,var(--muted)))', description: 'Fill, category 3' },
    '3-fg': { variable: '--rfr-color-chip-3-fg', fallback: 'hsl(var(--category-3-foreground,var(--foreground)))', description: 'Text, category 3' },
    'dot-3-bg': { variable: '--rfr-color-chip-dot-3-bg', fallback: 'hsl(var(--category-3,var(--muted-foreground)))', description: 'Dot, category 3' },
    '4-bg': { variable: '--rfr-color-chip-4-bg', fallback: 'hsl(var(--category-4-wash,var(--muted)))', description: 'Fill, category 4' },
    '4-fg': { variable: '--rfr-color-chip-4-fg', fallback: 'hsl(var(--category-4-foreground,var(--foreground)))', description: 'Text, category 4' },
    'dot-4-bg': { variable: '--rfr-color-chip-dot-4-bg', fallback: 'hsl(var(--category-4,var(--muted-foreground)))', description: 'Dot, category 4' },
    '5-bg': { variable: '--rfr-color-chip-5-bg', fallback: 'hsl(var(--category-5-wash,var(--muted)))', description: 'Fill, category 5' },
    '5-fg': { variable: '--rfr-color-chip-5-fg', fallback: 'hsl(var(--category-5-foreground,var(--foreground)))', description: 'Text, category 5' },
    'dot-5-bg': { variable: '--rfr-color-chip-dot-5-bg', fallback: 'hsl(var(--category-5,var(--muted-foreground)))', description: 'Dot, category 5' },
    '6-bg': { variable: '--rfr-color-chip-6-bg', fallback: 'hsl(var(--category-6-wash,var(--muted)))', description: 'Fill, category 6' },
    '6-fg': { variable: '--rfr-color-chip-6-fg', fallback: 'hsl(var(--category-6-foreground,var(--foreground)))', description: 'Text, category 6' },
    'dot-6-bg': { variable: '--rfr-color-chip-dot-6-bg', fallback: 'hsl(var(--category-6,var(--muted-foreground)))', description: 'Dot, category 6' },
    '7-bg': { variable: '--rfr-color-chip-7-bg', fallback: 'hsl(var(--category-7-wash,var(--muted)))', description: 'Fill, category 7' },
    '7-fg': { variable: '--rfr-color-chip-7-fg', fallback: 'hsl(var(--category-7-foreground,var(--foreground)))', description: 'Text, category 7' },
    'dot-7-bg': { variable: '--rfr-color-chip-dot-7-bg', fallback: 'hsl(var(--category-7,var(--muted-foreground)))', description: 'Dot, category 7' },
    '8-bg': { variable: '--rfr-color-chip-8-bg', fallback: 'hsl(var(--category-8-wash,var(--muted)))', description: 'Fill, category 8' },
    '8-fg': { variable: '--rfr-color-chip-8-fg', fallback: 'hsl(var(--category-8-foreground,var(--foreground)))', description: 'Text, category 8' },
    'dot-8-bg': { variable: '--rfr-color-chip-dot-8-bg', fallback: 'hsl(var(--category-8,var(--muted-foreground)))', description: 'Dot, category 8' },
  },
}

/**
 * The chip itself. Its outline is invisible until a brand or the pointer
 * colours it, and becomes a real one under Windows forced-colours mode, where
 * the wash disappears.
 */
export const colorChipVariants = cva({
  base: [
    'inline-flex max-w-full items-center gap-[var(--rfr-color-chip-gap,0.375rem)] rounded-[var(--rfr-color-chip-radius,var(--radius-pill,9999px))]',
    'border-[length:var(--rfr-color-chip-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-color-chip-border,transparent)]',
    'px-[var(--rfr-color-chip-padding-x,0.625rem)] py-[var(--rfr-color-chip-padding-y,0.125rem)] align-middle',
    'text-[length:var(--rfr-color-chip-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-color-chip-font-weight,500)]',
  ].join(' '),
  variants: {
    editable: {
      true: [
        // `relative` anchors the invisible hit-area extender.
        'group/color-chip relative cursor-pointer select-none transition-colors motion-reduce:transition-none',
        'hover:border-[color:var(--rfr-color-chip-border-hover,color-mix(in_srgb,currentColor_40%,transparent))] active:border-current',
        'focus-visible:[outline:2px_solid_var(--rfr-color-chip-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    editable: 'false',
  },
})

/**
 * Wash + text colour per category. Written out literally (not built from a
 * template) so Tailwind's content scanner finds every class.
 */
export const colorChipWashClasses: Record<ColorChipCategory, string> = {
  1: 'bg-[var(--rfr-color-chip-1-bg,hsl(var(--category-1-wash,var(--muted))))] text-[color:var(--rfr-color-chip-1-fg,hsl(var(--category-1-foreground,var(--foreground))))]',
  2: 'bg-[var(--rfr-color-chip-2-bg,hsl(var(--category-2-wash,var(--muted))))] text-[color:var(--rfr-color-chip-2-fg,hsl(var(--category-2-foreground,var(--foreground))))]',
  3: 'bg-[var(--rfr-color-chip-3-bg,hsl(var(--category-3-wash,var(--muted))))] text-[color:var(--rfr-color-chip-3-fg,hsl(var(--category-3-foreground,var(--foreground))))]',
  4: 'bg-[var(--rfr-color-chip-4-bg,hsl(var(--category-4-wash,var(--muted))))] text-[color:var(--rfr-color-chip-4-fg,hsl(var(--category-4-foreground,var(--foreground))))]',
  5: 'bg-[var(--rfr-color-chip-5-bg,hsl(var(--category-5-wash,var(--muted))))] text-[color:var(--rfr-color-chip-5-fg,hsl(var(--category-5-foreground,var(--foreground))))]',
  6: 'bg-[var(--rfr-color-chip-6-bg,hsl(var(--category-6-wash,var(--muted))))] text-[color:var(--rfr-color-chip-6-fg,hsl(var(--category-6-foreground,var(--foreground))))]',
  7: 'bg-[var(--rfr-color-chip-7-bg,hsl(var(--category-7-wash,var(--muted))))] text-[color:var(--rfr-color-chip-7-fg,hsl(var(--category-7-foreground,var(--foreground))))]',
  8: 'bg-[var(--rfr-color-chip-8-bg,hsl(var(--category-8-wash,var(--muted))))] text-[color:var(--rfr-color-chip-8-fg,hsl(var(--category-8-foreground,var(--foreground))))]',
}

/** Dot fill per category (literal for the same reason as the washes). */
export const colorChipDotClasses: Record<ColorChipCategory, string> = {
  1: 'bg-[var(--rfr-color-chip-dot-1-bg,hsl(var(--category-1,var(--muted-foreground))))]',
  2: 'bg-[var(--rfr-color-chip-dot-2-bg,hsl(var(--category-2,var(--muted-foreground))))]',
  3: 'bg-[var(--rfr-color-chip-dot-3-bg,hsl(var(--category-3,var(--muted-foreground))))]',
  4: 'bg-[var(--rfr-color-chip-dot-4-bg,hsl(var(--category-4,var(--muted-foreground))))]',
  5: 'bg-[var(--rfr-color-chip-dot-5-bg,hsl(var(--category-5,var(--muted-foreground))))]',
  6: 'bg-[var(--rfr-color-chip-dot-6-bg,hsl(var(--category-6,var(--muted-foreground))))]',
  7: 'bg-[var(--rfr-color-chip-dot-7-bg,hsl(var(--category-7,var(--muted-foreground))))]',
  8: 'bg-[var(--rfr-color-chip-dot-8-bg,hsl(var(--category-8,var(--muted-foreground))))]',
}

/** The dot's shape; combine with `colorChipDotClasses[dot]`. */
export const colorChipDotClass =
  'size-[var(--rfr-color-chip-dot-size,0.5rem)] shrink-0 rounded-[var(--rfr-color-chip-dot-radius,9999px)]'

/**
 * The label, and the hint after it, on one line. Too long a line ends in an
 * ellipsis, the hint going first.
 */
export const colorChipLabelClass = 'min-w-0 truncate'

/** The middle-dot between label and hint (decorative). */
export const colorChipSeparatorClass =
  'mx-[calc(var(--rfr-color-chip-gap,0.375rem)-0.125rem)] opacity-60'

/** Hint text: lighter weight, same colour so it keeps the wash contrast. */
export const colorChipHintClass = '[font-weight:var(--rfr-color-chip-hint-font-weight,400)]'

/** Edit glyph shown on editable chips. Quiet until the chip is pointed at or focused. */
export const colorChipEditIconClass =
  'size-[var(--rfr-color-chip-icon-size,0.75rem)] shrink-0 opacity-70 transition-opacity group-hover/color-chip:opacity-100 group-focus-visible/color-chip:opacity-100 motion-reduce:transition-none'

/** Screen-reader-only copy of the tooltip text. */
export const colorChipSrOnlyClass = 'sr-only'
