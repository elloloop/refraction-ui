import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonVariants } from '@refraction-ui/button'

/**
 * Every custom property a payment reads. Each falls back to the theme's tokens.
 * The button that pays is a Button and reads Button's (`--rfr-button-*`).
 */
export const paymentTokens: TokenContract = {
  name: 'payment',
  tokens: {
    bg: { variable: '--rfr-payment-bg', fallback: 'hsl(var(--card))', description: 'Fill of the card' },
    fg: { variable: '--rfr-payment-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of the card' },
    border: { variable: '--rfr-payment-border', fallback: 'hsl(var(--border))', description: 'Outline of the card' },
    'border-width': { variable: '--rfr-payment-border-width', fallback: 'var(--border-width,1px)', description: 'Width of the outline' },
    radius: { variable: '--rfr-payment-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corner radius of the card' },
    shadow: { variable: '--rfr-payment-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of the card' },
    padding: { variable: '--rfr-payment-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside the card' },
    width: { variable: '--rfr-payment-width', fallback: '28rem', description: 'Width the card grows to' },
    gap: { variable: '--rfr-payment-gap', fallback: '1.5rem', description: 'Room under the header and above the footer' },
    'header-gap': { variable: '--rfr-payment-header-gap', fallback: '0.375rem', description: 'Room between title and description' },
    'title-font-size': { variable: '--rfr-payment-title-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-payment-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'description-font-size': { variable: '--rfr-payment-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'description-fg': { variable: '--rfr-payment-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the description' },
    'content-gap': { variable: '--rfr-payment-content-gap', fallback: '1rem', description: 'Room between two fields' },
    'footer-gap': { variable: '--rfr-payment-footer-gap', fallback: '0.75rem', description: 'Room between what stands in the footer' },
    'element-bg': { variable: '--rfr-payment-element-bg', fallback: 'hsl(var(--muted))', description: 'Fill where the fields of the payment provider are still to come' },
    'element-height': { variable: '--rfr-payment-element-height', fallback: '12rem', description: 'Height kept for the fields of the payment provider' },
    'element-radius': { variable: '--rfr-payment-element-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corner radius where the fields of the payment provider are still to come' },
    'disabled-opacity': { variable: '--rfr-payment-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity when disabled' },
  },
}

/** The card. `[:where(&)]:` lets a class of the consumer win, whatever the order in the stylesheet. */
export const paymentVariants = cva({
  base: [
    '[:where(&)]:mx-auto [:where(&)]:w-full [:where(&)]:max-w-[var(--rfr-payment-width,28rem)] [:where(&)]:p-[var(--rfr-payment-padding,var(--card-padding,1.5rem))] break-words rounded-[var(--rfr-payment-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-payment-border-width,var(--border-width,1px))] border-[color:var(--rfr-payment-border,hsl(var(--border)))]',
    'bg-[var(--rfr-payment-bg,hsl(var(--card)))] text-[color:var(--rfr-payment-fg,hsl(var(--card-foreground)))] [:where(&)]:[box-shadow:var(--rfr-payment-shadow,var(--card-shadow,var(--shadow-sm)))] transition-opacity motion-reduce:transition-none',
  ].join(' '),
  variants: {
    disabled: {
      true: 'pointer-events-none opacity-[var(--rfr-payment-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: '',
    },
  },
  defaultVariants: {
    disabled: 'false',
  },
})

/** Title and description, above the fields. */
export const paymentHeaderClass = 'flex flex-col gap-[var(--rfr-payment-header-gap,0.375rem)] [:where(&)]:mb-[var(--rfr-payment-gap,1.5rem)]'

export const paymentTitleClass =
  'text-[length:var(--rfr-payment-title-font-size,var(--font-size-xl,1.25rem))] [font-weight:var(--rfr-payment-title-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)]'

export const paymentDescriptionClass =
  'text-[length:var(--rfr-payment-description-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-payment-description-fg,hsl(var(--muted-foreground)))]'

/** The fields. */
export const paymentContentClass = 'flex flex-col gap-[var(--rfr-payment-content-gap,1rem)]'

/** The button that pays, and what stands under it. */
export const paymentFooterClass = 'flex flex-col gap-[var(--rfr-payment-footer-gap,0.75rem)] [:where(&)]:mt-[var(--rfr-payment-gap,1.5rem)]'

/** The button that pays: our button, as wide as the card. */
export const paymentButtonClass = `${buttonVariants()} w-full tabular-nums`

/** Where a payment provider puts its own fields. It keeps their room until they are there. */
export const paymentElementClass =
  'empty:min-h-[var(--rfr-payment-element-height,12rem)] empty:rounded-[var(--rfr-payment-element-radius,calc(var(--radius)-2px))] empty:bg-[var(--rfr-payment-element-bg,hsl(var(--muted)))] motion-safe:empty:animate-pulse'
