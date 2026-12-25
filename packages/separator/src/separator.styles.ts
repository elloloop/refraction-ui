import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a brand can set on a Separator. */
export const separatorTokens: TokenContract = {
  name: 'separator',
  tokens: {
    bg: { variable: '--rfr-separator-bg', fallback: 'hsl(var(--border))', description: 'Line' },
    'subtle-bg': { variable: '--rfr-separator-subtle-bg', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Line, subtle' },
    size: { variable: '--rfr-separator-size', fallback: 'max(1px,var(--border-width,1px))', description: 'Thickness of the line' },
    'label-fg': { variable: '--rfr-separator-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label' },
    'label-font-size': { variable: '--rfr-separator-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the label' },
    'label-font-weight': { variable: '--rfr-separator-label-font-weight', fallback: '500', description: 'Weight of the label' },
    'label-padding-x': { variable: '--rfr-separator-label-padding-x', fallback: '0.75rem', description: 'Room between label and lines' },
  },
}

/**
 * Visual variants for the separator rule.
 *
 * - `orientation: horizontal` → a full-width line.
 * - `orientation: vertical` → a full-height line. In a row of unknown height a
 *   full height is none, so it never gets shorter than small text.
 * - `labeled` → a row that holds a centred label between two lines. It draws
 *   no line of its own, which would run through the label.
 */
export const separatorVariants = cva({
  base: 'shrink-0',
  variants: {
    orientation: {
      horizontal: '',
      vertical: '',
    },
    tone: {
      default: '',
      subtle: '',
    },
    labeled: {
      true: 'flex items-center w-full',
      false: '',
    },
  },
  compoundVariants: [
    { labeled: 'false', orientation: 'horizontal', class: 'h-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))] w-full' },
    { labeled: 'false', orientation: 'vertical', class: 'w-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))] h-full [:where(&)]:min-h-3' },
    { labeled: 'false', tone: 'default', class: 'bg-[var(--rfr-separator-bg,hsl(var(--border)))]' },
    { labeled: 'false', tone: 'subtle', class: 'bg-[var(--rfr-separator-subtle-bg,hsl(var(--border-subtle,var(--border))))]' },
  ],
  defaultVariants: {
    orientation: 'horizontal',
    tone: 'default',
    labeled: 'false',
  },
})

/** Line tone for the separator rule and labeled-divider flanks. */
export type SeparatorTone = 'default' | 'subtle'

/** Class for each flanking line in the labeled-divider variant. */
export const separatorLineClass =
  'h-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))] min-w-4 flex-1 bg-[var(--rfr-separator-bg,hsl(var(--border)))]'

/** Hairline variant of {@link separatorLineClass}. */
export const separatorSubtleLineClass =
  'h-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))] min-w-4 flex-1 bg-[var(--rfr-separator-subtle-bg,hsl(var(--border-subtle,var(--border))))]'

/** Class for the centered label in the labeled-divider variant. */
export const separatorLabelClass =
  'min-w-0 px-[var(--rfr-separator-label-padding-x,0.75rem)] text-center text-[length:var(--rfr-separator-label-font-size,var(--font-size-xs,0.75rem))] uppercase leading-4 tracking-wide text-[color:var(--rfr-separator-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-separator-label-font-weight,500)]'
