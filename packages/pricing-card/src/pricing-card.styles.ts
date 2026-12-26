import { badgeVariants } from '@refraction-ui/badge'
import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a pricing card reads. A brand sets any of them; each
 * falls back to the theme's tokens. Its badge and its button follow
 * `--rfr-badge-*` and `--rfr-button-*` for the rest.
 */
export const pricingCardTokens: TokenContract = {
  name: 'pricing-card',
  tokens: {
    radius: { variable: '--rfr-pricing-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'border-width': { variable: '--rfr-pricing-card-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    border: { variable: '--rfr-pricing-card-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    bg: { variable: '--rfr-pricing-card-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-pricing-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text' },
    shadow: { variable: '--rfr-pricing-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    padding: { variable: '--rfr-pricing-card-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside' },
    'featured-border': { variable: '--rfr-pricing-card-featured-border', fallback: 'hsl(var(--primary))', description: 'Outline, featured' },
    'featured-bg': { variable: '--rfr-pricing-card-featured-bg', fallback: 'var(--rfr-pricing-card-bg,hsl(var(--card)))', description: 'Fill, featured' },
    'featured-shadow': { variable: '--rfr-pricing-card-featured-shadow', fallback: 'var(--shadow-md)', description: 'Shadow, featured' },
    'name-font-size': { variable: '--rfr-pricing-card-name-font-size', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size of the name' },
    'name-font-weight': { variable: '--rfr-pricing-card-name-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the name' },
    'price-font-size': { variable: '--rfr-pricing-card-price-font-size', fallback: '2.25rem', description: 'Text size of the price' },
    'price-font-weight': { variable: '--rfr-pricing-card-price-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the price' },
    'description-fg': { variable: '--rfr-pricing-card-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the period and the description' },
    'font-size': { variable: '--rfr-pricing-card-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the period, the description and the features' },
    'tick-fg': { variable: '--rfr-pricing-card-tick-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Tick before a feature' },
    gap: { variable: '--rfr-pricing-card-gap', fallback: '1.5rem', description: 'Room above the features and above the button' },
    'badge-bg': { variable: '--rfr-pricing-card-badge-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill of the badge' },
    'badge-fg': { variable: '--rfr-pricing-card-badge-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'Text of the badge' },
    'badge-border': { variable: '--rfr-pricing-card-badge-border', fallback: 'transparent', description: 'Outline of the badge' },
  },
}

/**
 * The surface of Card. The `featured` one is raised and outlined in the primary
 * colour; the second line lies outside the box, so its content sits where its
 * neighbours' does.
 *
 * `[:where(&)]:` gives a class no specificity: a consumer's `p-0`, `border-0`
 * or `shadow-none` wins, whatever the order in the stylesheet.
 */
export const pricingCardVariants = cva({
  base: 'relative flex flex-col break-words rounded-[var(--rfr-pricing-card-radius,var(--card-radius,var(--radius)))] border-solid [:where(&)]:border-[length:var(--rfr-pricing-card-border-width,var(--border-width,1px))] text-[color:var(--rfr-pricing-card-fg,hsl(var(--card-foreground)))] [:where(&)]:p-[var(--rfr-pricing-card-padding,var(--card-padding,1.5rem))]',
  variants: {
    featured: {
      true: 'border-[color:var(--rfr-pricing-card-featured-border,hsl(var(--primary)))] [outline:1px_solid_var(--rfr-pricing-card-featured-border,hsl(var(--primary)))] bg-[var(--rfr-pricing-card-featured-bg,var(--rfr-pricing-card-bg,hsl(var(--card))))] [:where(&)]:[box-shadow:var(--rfr-pricing-card-featured-shadow,var(--shadow-md))]',
      false: 'border-[color:var(--rfr-pricing-card-border,hsl(var(--border)))] bg-[var(--rfr-pricing-card-bg,hsl(var(--card)))] [:where(&)]:[box-shadow:var(--rfr-pricing-card-shadow,var(--card-shadow,var(--shadow-sm)))]',
    },
  },
  defaultVariants: {
    featured: 'false',
  },
})

/**
 * Holds the badge and the plan name. The badge stands at the end of the name's
 * line, so names and prices line up across a row of plans; a long name sends it
 * to a line of its own above.
 */
export const pricingCardHeadClass = 'flex flex-row-reverse flex-wrap items-center justify-end gap-x-3 gap-y-2'

/** "Best value" / "Most popular": our Badge, in the soft tint. */
export const pricingCardBadgeClass = `${badgeVariants()} shrink-0 whitespace-nowrap [--rfr-badge-bg:var(--rfr-pricing-card-badge-bg,hsl(var(--primary-soft,var(--accent))))] [--rfr-badge-fg:var(--rfr-pricing-card-badge-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))] [--rfr-badge-border:var(--rfr-pricing-card-badge-border,transparent)]`

/** Plan name (e.g. "Pro", "Starter"). */
export const pricingCardNameClass =
  'grow text-[length:var(--rfr-pricing-card-name-font-size,var(--font-size-lg,1.125rem))] [font-weight:var(--rfr-pricing-card-name-font-weight,var(--heading-weight,600))] leading-snug tracking-[var(--heading-letter-spacing,-0.02em)]'

/** Holds the price and what it is for; a long one takes a second line. */
export const pricingCardPriceRowClass = 'mt-3 flex flex-wrap items-baseline gap-x-1.5'

/** Main price figure (e.g. "$29", "Free"). */
export const pricingCardPriceClass =
  'text-[length:var(--rfr-pricing-card-price-font-size,2.25rem)] [font-weight:var(--rfr-pricing-card-price-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)] tabular-nums'

/** Billing period or qualifier (e.g. "/ month", "forever"). */
export const pricingCardPeriodClass =
  'text-[length:var(--rfr-pricing-card-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-pricing-card-description-fg,hsl(var(--muted-foreground)))]'

/** Short marketing description beneath the price. */
export const pricingCardDescriptionClass =
  'text-[length:var(--rfr-pricing-card-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-pricing-card-description-fg,hsl(var(--muted-foreground)))]'

/** Unordered list of included features. */
export const pricingCardFeatureListClass = 'mt-[var(--rfr-pricing-card-gap,1.5rem)] flex flex-col gap-2.5'

/** A single feature row: tick icon + text. */
export const pricingCardFeatureRowClass =
  'flex items-start gap-2.5 text-[length:var(--rfr-pricing-card-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)]'

/** Inline check SVG before each feature, one line high so it sits in the middle of the first. */
export const pricingCardFeatureTickClass =
  'h-[calc(1em*var(--line-height-normal,1.5))] w-4 shrink-0 text-[color:var(--rfr-pricing-card-tick-fg,hsl(var(--primary-text,var(--primary))))]'

/** Holds the button at the bottom of the card, so buttons line up across a row. */
export const pricingCardCtaRowClass = 'mt-auto pt-[var(--rfr-pricing-card-gap,1.5rem)]'

/**
 * CTA button/link that appears at the bottom of the card: our Button at full
 * width. A long label takes a second line instead of leaving the card.
 *
 * `default`: filled primary style (call to action on featured plans).
 * `outline`: bordered secondary style (for non-featured plans).
 */
export const pricingCtaVariants = cva({
  base: 'h-auto min-h-[var(--rfr-button-height,var(--input-height,2.5rem))] w-full whitespace-normal! py-2 text-center leading-tight',
  variants: {
    variant: {
      default: buttonVariants(),
      outline: buttonVariants({ variant: 'outline' }),
    },
  },
  defaultVariants: {
    variant: 'default',
  },
})
