import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonLoadingClass, buttonVariants } from '@refraction-ui/button'

/**
 * Every custom property a payment reads. Each falls back to the theme's tokens.
 * The button that pays is a Button and reads Button's (`--rfr-button-*`), and
 * the circle of a payment method is a Radio's and reads those (`--rfr-radio-*`).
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
    'section-gap': { variable: '--rfr-payment-section-gap', fallback: '1.5rem', description: 'Room between the summary and the payment methods' },
    'line-gap': { variable: '--rfr-payment-line-gap', fallback: '0.75rem', description: 'Room between two items of the summary' },
    'item-font-size': { variable: '--rfr-payment-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of an item and of the sums' },
    'item-font-weight': { variable: '--rfr-payment-item-font-weight', fallback: '500', description: 'Weight of an item and its price' },
    'detail-font-size': { variable: '--rfr-payment-detail-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of what is said under an item or a payment method' },
    'detail-fg': { variable: '--rfr-payment-detail-fg', fallback: 'hsl(var(--muted-foreground))', description: 'What is said under an item or a payment method, and the names of the sums' },
    'total-font-size': { variable: '--rfr-payment-total-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the total' },
    'total-font-weight': { variable: '--rfr-payment-total-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the total' },
    'separator': { variable: '--rfr-payment-separator', fallback: 'hsl(var(--border))', description: 'Lines around the sums' },
    'method-bg': { variable: '--rfr-payment-method-bg', fallback: 'hsl(var(--background))', description: 'Fill of a payment method' },
    'method-bg-hover': { variable: '--rfr-payment-method-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--background)),hsl(var(--foreground)) 4%)', description: 'Fill of a payment method under the pointer' },
    'method-bg-selected': { variable: '--rfr-payment-method-bg-selected', fallback: 'color-mix(in srgb,hsl(var(--background)),hsl(var(--primary)) 5%)', description: 'Fill of the chosen payment method' },
    'method-border': { variable: '--rfr-payment-method-border', fallback: 'hsl(var(--border))', description: 'Outline of a payment method' },
    'method-border-hover': { variable: '--rfr-payment-method-border-hover', fallback: 'var(--rfr-payment-method-border,hsl(var(--border)))', description: 'Outline of a payment method under the pointer' },
    'method-border-selected': { variable: '--rfr-payment-method-border-selected', fallback: 'hsl(var(--primary))', description: 'Outline of the chosen payment method' },
    'method-border-width': { variable: '--rfr-payment-method-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline of a payment method' },
    'method-border-width-selected': { variable: '--rfr-payment-method-border-width-selected', fallback: '2px', description: 'Width of the outline of the chosen payment method, which takes no room' },
    'method-radius': { variable: '--rfr-payment-method-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a payment method' },
    'method-padding': { variable: '--rfr-payment-method-padding', fallback: '1rem', description: 'Room inside a payment method' },
    'method-gap': { variable: '--rfr-payment-method-gap', fallback: '0.5rem', description: 'Room between two payment methods' },
    'method-shadow': { variable: '--rfr-payment-method-shadow', fallback: '0 0 transparent', description: 'Shadow of a payment method' },
    'method-font-size': { variable: '--rfr-payment-method-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name of a payment method' },
    'method-font-weight': { variable: '--rfr-payment-method-font-weight', fallback: '500', description: 'Weight of the name of a payment method' },
    'method-icon-fg': { variable: '--rfr-payment-method-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a payment method' },
    'ring': { variable: '--rfr-payment-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring around a payment method' },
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

/** The fields, or the summary and the payment methods, which stand further apart. */
export const paymentContentClass =
  'flex flex-col text-[length:var(--font-size-sm,0.875rem)] leading-[var(--line-height-normal,1.5)] gap-[var(--rfr-payment-content-gap,1rem)] has-[>[data-slot^=payment]]:gap-[var(--rfr-payment-section-gap,1.5rem)]'

/** The button that pays, and what stands under it. */
export const paymentFooterClass = 'flex flex-col gap-[var(--rfr-payment-footer-gap,0.75rem)] [:where(&)]:mt-[var(--rfr-payment-gap,1.5rem)]'

/** The button that pays: our button, as wide as the card. */
export const paymentButtonClass = `${buttonVariants()} w-full tabular-nums`

/** The button that pays while it pays: the spinner in the place of its words, and no hover. */
export const paymentButtonLoadingClass = `${buttonVariants({ pressable: 'false' })} relative w-full tabular-nums ${buttonLoadingClass}`

/** What is bought and what it costs. */
export const paymentSummaryClass =
  'flex min-w-0 flex-col gap-4 text-[length:var(--rfr-payment-item-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] tabular-nums'

/** The items, and the sums under them. */
export const paymentItemsClass = 'm-0 flex list-none flex-col gap-[var(--rfr-payment-line-gap,0.75rem)] p-0'
export const paymentSumsClass = 'm-0 flex flex-col gap-2'

/** What something costs, at the end of its line. */
export const paymentLineClass = 'flex items-start justify-between gap-4'
export const paymentLineTextClass = 'm-0 min-w-0 flex-1'
export const paymentAmountClass = 'm-0 shrink-0'

/** The weight of an item and its price, and of the total. */
export const paymentItemClass = '[font-weight:var(--rfr-payment-item-font-weight,500)]'
export const paymentTotalClass =
  'text-[length:var(--rfr-payment-total-font-size,var(--font-size-xl,1.25rem))] [font-weight:var(--rfr-payment-total-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)]'

/** What is said under an item or a payment method. */
export const paymentDetailClass =
  'block font-normal text-[length:var(--rfr-payment-detail-font-size,var(--font-size-xs,0.75rem))] leading-snug text-[color:var(--rfr-payment-detail-fg,hsl(var(--muted-foreground)))]'

/** The name of a sum. */
export const paymentSumLabelClass = 'text-[color:var(--rfr-payment-detail-fg,hsl(var(--muted-foreground)))]'

/** A line above and below the sums. */
export const paymentSeparatorClass =
  'm-0 h-0 border-0 border-t border-solid border-[color:var(--rfr-payment-separator,hsl(var(--border)))]'

/** The ways to pay, under their heading. */
export const paymentMethodsClass = 'm-0 flex min-w-0 flex-col gap-3 border-0 p-0'
export const paymentMethodListClass =
  'flex flex-col gap-[var(--rfr-payment-method-gap,0.5rem)] [fieldset:disabled_&]:pointer-events-none [fieldset:disabled_&]:opacity-[var(--rfr-payment-disabled-opacity,var(--disabled-opacity,0.5))]'

/** One way to pay: a card around a radio button of the browser, which says whether it is chosen. */
export const paymentMethodClass = [
  'flex cursor-pointer items-center gap-3 border-solid break-words p-[var(--rfr-payment-method-padding,1rem)]',
  'rounded-[var(--rfr-payment-method-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-payment-method-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-payment-method-border,hsl(var(--border)))]',
  'bg-[var(--rfr-payment-method-bg,hsl(var(--background)))] [box-shadow:var(--rfr-payment-method-shadow,0_0_transparent)]',
  'transition-[background-color,border-color,box-shadow] duration-[var(--transition-duration,150ms)] motion-reduce:transition-none',
  'hover:border-[color:var(--rfr-payment-method-border-hover,var(--rfr-payment-method-border,hsl(var(--border))))] hover:bg-[var(--rfr-payment-method-bg-hover,color-mix(in_srgb,hsl(var(--background)),hsl(var(--foreground))_4%))]',
  'has-[:checked]:border-[color:var(--rfr-payment-method-border-selected,hsl(var(--primary)))] has-[:checked]:bg-[var(--rfr-payment-method-bg-selected,color-mix(in_srgb,hsl(var(--background)),hsl(var(--primary))_5%))]',
  // The rest of the wider outline lies inside, so nothing moves.
  'has-[:checked]:[box-shadow:var(--rfr-payment-method-shadow,0_0_transparent),inset_0_0_0_calc(var(--rfr-payment-method-border-width-selected,2px)_-_var(--rfr-payment-method-border-width,max(1px,var(--border-width,1px))))_var(--rfr-payment-method-border-selected,hsl(var(--primary)))]',
  'has-[:focus-visible]:[outline:2px_solid_var(--rfr-payment-ring,hsl(var(--ring)))] has-[:focus-visible]:[outline-offset:2px]',
].join(' ')

/** The icon in front of a payment method. */
export const paymentMethodIconClass =
  'inline-flex size-5 shrink-0 items-center justify-center text-[color:var(--rfr-payment-method-icon-fg,hsl(var(--muted-foreground)))] [&>svg]:size-full'

/** The name of a payment method. */
export const paymentMethodTextClass =
  'min-w-0 flex-1 text-[length:var(--rfr-payment-method-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-payment-method-font-weight,500)] leading-[var(--line-height-normal,1.5)]'

/** The circle at the end: a radio button of the browser that looks like our Radio. */
export const paymentMethodMarkClass = [
  'm-0 size-[var(--rfr-radio-size,1rem)] shrink-0 cursor-[inherit] appearance-none rounded-full border-solid outline-none forced-colors:appearance-auto',
  'border-[length:var(--rfr-radio-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-radio-border,hsl(var(--muted-foreground)/0.8))] bg-[var(--rfr-radio-bg,hsl(var(--background)))]',
  'checked:border-[color:transparent] checked:bg-[var(--rfr-radio-bg-checked,hsl(var(--primary)))] checked:[background-origin:border-box]',
  'checked:[background-image:radial-gradient(circle,var(--rfr-radio-dot-bg,hsl(var(--primary-foreground)))_calc(var(--rfr-radio-dot-size,0.375rem)/2),transparent_calc(var(--rfr-radio-dot-size,0.375rem)/2_+_0.5px))]',
].join(' ')

/** Where a payment provider puts its own fields. It keeps their room until they are there. */
export const paymentElementClass =
  'empty:min-h-[var(--rfr-payment-element-height,12rem)] empty:rounded-[var(--rfr-payment-element-radius,calc(var(--radius)-2px))] empty:bg-[var(--rfr-payment-element-bg,hsl(var(--muted)))] motion-safe:empty:animate-pulse'
