import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property an audience feature card reads. A brand sets any of them; each falls back to the theme's tokens. */
export const audienceFeatureCardTokens: TokenContract = {
  name: 'audience-feature-card',
  tokens: {
    radius: { variable: '--rfr-audience-feature-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'border-width': { variable: '--rfr-audience-feature-card-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    border: { variable: '--rfr-audience-feature-card-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    bg: { variable: '--rfr-audience-feature-card-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-audience-feature-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text' },
    shadow: { variable: '--rfr-audience-feature-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    padding: { variable: '--rfr-audience-feature-card-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside' },
    'kicker-fg': { variable: '--rfr-audience-feature-card-kicker-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of the kicker' },
    'kicker-font-size': { variable: '--rfr-audience-feature-card-kicker-font-size', fallback: '0.6875rem', description: 'Text size of the kicker' },
    'kicker-letter-spacing': { variable: '--rfr-audience-feature-card-kicker-letter-spacing', fallback: '0.08em', description: 'Letter spacing of the kicker' },
    'title-font-size': { variable: '--rfr-audience-feature-card-title-font-size', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-audience-feature-card-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'body-fg': { variable: '--rfr-audience-feature-card-body-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the body' },
    'body-font-size': { variable: '--rfr-audience-feature-card-body-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the body' },
    'footer-font-size': { variable: '--rfr-audience-feature-card-footer-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the footer' },
    'footer-fg': { variable: '--rfr-audience-feature-card-footer-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the footer' },
  },
}

/**
 * The surface of Card, in a column as tall as its row, so footers line up.
 *
 * `[:where(&)]:` gives a class no specificity: a consumer's `p-0`, `border-0`
 * or `shadow-none` wins, whatever the order in the stylesheet.
 */
export const audienceFeatureCardVariants = cva({
  base: [
    'flex h-full flex-col break-words rounded-[var(--rfr-audience-feature-card-radius,var(--card-radius,var(--radius)))] border-solid [:where(&)]:border-[length:var(--rfr-audience-feature-card-border-width,var(--border-width,1px))] border-[color:var(--rfr-audience-feature-card-border,hsl(var(--border)))]',
    'bg-[var(--rfr-audience-feature-card-bg,hsl(var(--card)))] text-[color:var(--rfr-audience-feature-card-fg,hsl(var(--card-foreground)))] [:where(&)]:[box-shadow:var(--rfr-audience-feature-card-shadow,var(--card-shadow,var(--shadow-sm)))] [:where(&)]:p-[var(--rfr-audience-feature-card-padding,var(--card-padding,1.5rem))]',
  ].join(' '),
  variants: {},
  defaultVariants: {},
})

/** Kicker text above the title. */
export const audienceFeatureCardKickerClass =
  'mb-2 text-[length:var(--rfr-audience-feature-card-kicker-font-size,0.6875rem)] font-semibold uppercase leading-4 tracking-[var(--rfr-audience-feature-card-kicker-letter-spacing,0.08em)] text-[color:var(--rfr-audience-feature-card-kicker-fg,hsl(var(--primary-text,var(--primary))))]'

/** Main title. */
export const audienceFeatureCardTitleClass =
  'm-0 text-[length:var(--rfr-audience-feature-card-title-font-size,var(--font-size-lg,1.125rem))] [font-weight:var(--rfr-audience-feature-card-title-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.25)] tracking-[var(--heading-letter-spacing,-0.02em)]'

/** Body copy. */
export const audienceFeatureCardBodyClass =
  'mt-1.5 text-[length:var(--rfr-audience-feature-card-body-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-audience-feature-card-body-fg,hsl(var(--muted-foreground)))]'

/** Footer area, pushed to the bottom via mt-auto. */
export const audienceFeatureCardFooterClass = 'mt-auto pt-4 text-[length:var(--rfr-audience-feature-card-footer-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-audience-feature-card-footer-fg,hsl(var(--muted-foreground)))]'
