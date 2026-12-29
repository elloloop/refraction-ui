import { badgeVariants } from '@refraction-ui/badge'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a brand network cell reads. A brand sets any of them;
 * each falls back to the theme's tokens. Its badge follows `--rfr-badge-*` for
 * the rest.
 */
export const brandNetworkCellTokens: TokenContract = {
  name: 'brand-network-cell',
  tokens: {
    radius: { variable: '--rfr-brand-network-cell-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'border-width': { variable: '--rfr-brand-network-cell-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    border: { variable: '--rfr-brand-network-cell-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    bg: { variable: '--rfr-brand-network-cell-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    'bg-hover': { variable: '--rfr-brand-network-cell-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--foreground)) 4%,hsl(var(--card)))', description: 'Fill under the pointer, where the cell has a link' },
    fg: { variable: '--rfr-brand-network-cell-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text' },
    shadow: { variable: '--rfr-brand-network-cell-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    padding: { variable: '--rfr-brand-network-cell-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.5)', description: 'Room inside' },
    'current-border': { variable: '--rfr-brand-network-cell-current-border', fallback: 'hsl(var(--primary))', description: 'Outline of the current cell' },
    'glyph-size': { variable: '--rfr-brand-network-cell-glyph-size', fallback: '2.5rem', description: 'Height and width of the glyph box' },
    'glyph-radius': { variable: '--rfr-brand-network-cell-glyph-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the glyph box' },
    'glyph-bg': { variable: '--rfr-brand-network-cell-glyph-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill of the glyph box when the cell names none' },
    'glyph-fg': { variable: '--rfr-brand-network-cell-glyph-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'Text of the glyph when the cell names none' },
    'domain-font-size': { variable: '--rfr-brand-network-cell-domain-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the domain' },
    'domain-font-weight': { variable: '--rfr-brand-network-cell-domain-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the domain' },
    'body-fg': { variable: '--rfr-brand-network-cell-body-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the body' },
    'body-font-size': { variable: '--rfr-brand-network-cell-body-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the body and the link' },
    'link-fg': { variable: '--rfr-brand-network-cell-link-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of the link' },
    ring: { variable: '--rfr-brand-network-cell-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-brand-network-cell-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long the change under the pointer takes' },
    'badge-bg': { variable: '--rfr-brand-network-cell-badge-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill of the badge' },
    'badge-fg': { variable: '--rfr-brand-network-cell-badge-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'Text of the badge' },
    'badge-border': { variable: '--rfr-brand-network-cell-badge-border', fallback: 'transparent', description: 'Outline of the badge' },
  },
}

/**
 * The surface of Card. The current cell is outlined in the primary colour; the
 * second line lies outside the box, so its content sits where its neighbours'
 * does. The link of a cell covers all of it, so the pointer tints the whole cell.
 *
 * `[:where(&)]:` gives a class no specificity: a consumer's `p-0`, `border-0`
 * or `shadow-none` wins, whatever the order in the stylesheet, and a cell in a
 * consumer's own fill keeps it under the pointer.
 */
export const brandNetworkCellVariants = cva({
  base: [
    'relative flex flex-col rounded-[var(--rfr-brand-network-cell-radius,var(--card-radius,var(--radius)))] border-solid [:where(&)]:border-[length:var(--rfr-brand-network-cell-border-width,var(--border-width,1px))]',
    '[:where(&)]:bg-[var(--rfr-brand-network-cell-bg,hsl(var(--card)))] text-[color:var(--rfr-brand-network-cell-fg,hsl(var(--card-foreground)))] [:where(&)]:[box-shadow:var(--rfr-brand-network-cell-shadow,var(--card-shadow,var(--shadow-sm)))] [:where(&)]:p-[var(--rfr-brand-network-cell-padding,calc(var(--card-padding,1.5rem)/1.5))]',
    '[@media(hover:hover)]:[:where(&:has(a:hover))]:bg-[var(--rfr-brand-network-cell-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))]',
    'motion-safe:[:where(&)]:transition-[background-color] motion-safe:[:where(&)]:duration-[var(--rfr-brand-network-cell-duration,var(--transition-duration,150ms))]',
  ].join(' '),
  variants: {
    current: {
      true: 'border-[color:var(--rfr-brand-network-cell-current-border,hsl(var(--primary)))] [outline:1px_solid_var(--rfr-brand-network-cell-current-border,hsl(var(--primary)))]',
      false: 'border-[color:var(--rfr-brand-network-cell-border,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    current: 'false',
  },
})

/**
 * Square glyph box: the brand monogram or icon. The colours of a brand come
 * from the caller through inline `style`; without them the box takes the soft
 * tint of the theme.
 */
export const brandNetworkCellGlyphClass =
  'flex size-[var(--rfr-brand-network-cell-glyph-size,2.5rem)] shrink-0 items-center justify-center overflow-hidden p-1 rounded-[var(--rfr-brand-network-cell-glyph-radius,calc(var(--radius)-2px))] bg-[var(--rfr-brand-network-cell-glyph-bg,hsl(var(--primary-soft,var(--accent))))] text-sm font-bold leading-none text-[color:var(--rfr-brand-network-cell-glyph-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))]'

/** The glyph in its box, on one line, so that its width can be measured. */
export const brandNetworkCellGlyphTextClass = 'inline-block whitespace-nowrap'

/** Holds the domain and the badge beside it; the badge moves below a long domain. */
export const brandNetworkCellDomainRowClass = 'mt-3 flex flex-wrap items-center gap-x-2 gap-y-1'

/** Domain / product name row. */
export const brandNetworkCellDomainClass =
  'min-w-0 [overflow-wrap:anywhere] text-[length:var(--rfr-brand-network-cell-domain-font-size,var(--font-size-base,1rem))] [font-weight:var(--rfr-brand-network-cell-domain-font-weight,var(--heading-weight,600))] leading-snug'

/** "You are here", beside the domain when `current` is true: our Badge, in the soft tint. */
export const brandNetworkCellCurrentBadgeClass = `${badgeVariants()} shrink-0 whitespace-nowrap [--rfr-badge-bg:var(--rfr-brand-network-cell-badge-bg,hsl(var(--primary-soft,var(--accent))))] [--rfr-badge-fg:var(--rfr-brand-network-cell-badge-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))] [--rfr-badge-border:var(--rfr-brand-network-cell-badge-border,transparent)]`

/** Supporting body text below the domain. */
export const brandNetworkCellBodyClass =
  'mt-1 text-[length:var(--rfr-brand-network-cell-body-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-brand-network-cell-body-fg,hsl(var(--muted-foreground)))]'

/** Holds the link at the bottom of the cell, so links line up across a row. */
export const brandNetworkCellLinkRowClass =
  'mt-auto pt-3 text-[length:var(--rfr-brand-network-cell-body-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)]'

/**
 * The link at the bottom of the cell. It reaches over the whole cell, up to the
 * outer edge of its outline, and its focus ring goes around the cell.
 */
export const brandNetworkCellLinkClass =
  'after:absolute after:inset-[calc(-1*var(--rfr-brand-network-cell-border-width,var(--border-width,1px)))] after:rounded-[var(--rfr-brand-network-cell-radius,var(--card-radius,var(--radius)))] font-medium text-[color:var(--rfr-brand-network-cell-link-fg,hsl(var(--primary-text,var(--primary))))] underline-offset-4 hover:underline focus-visible:outline-none focus-visible:after:[outline:2px_solid_var(--rfr-brand-network-cell-ring,hsl(var(--ring)))] focus-visible:after:[outline-offset:2px]'

/** Names the product after the text of the link, for a screen reader that reads a list of links. */
export const brandNetworkCellLinkNameClass = 'sr-only'
