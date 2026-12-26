import { buttonVariants } from '@refraction-ui/button'
import { cn, cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { stepIndicatorVariants, stepTriggerVariants } from '@refraction-ui/steps'

/** Every custom property a wizard reads. A brand sets any of them; each falls back to the theme's tokens. Its buttons read Button's own. */
export const wizardTokens: TokenContract = {
  name: 'wizard',
  tokens: {
    gap: { variable: '--rfr-wizard-gap', fallback: '2rem', description: 'Room between the steps and the content' },
    'rail-width': { variable: '--rfr-wizard-rail-width', fallback: '16rem', description: 'Widest the steps get beside the content, vertical' },
    'content-min-width': { variable: '--rfr-wizard-content-min-width', fallback: '18rem', description: 'Narrowest the content gets before it moves below the steps, vertical' },
    'step-gap': { variable: '--rfr-wizard-step-gap', fallback: '2.25rem', description: 'Room between two indicators, vertical' },
    'step-min-width': { variable: '--rfr-wizard-step-min-width', fallback: '5.5rem', description: 'Narrowest a step gets before the steps scroll, horizontal' },
    'indicator-size': { variable: '--rfr-wizard-indicator-size', fallback: '2rem', description: 'Width and height of the indicator' },
    'indicator-radius': { variable: '--rfr-wizard-indicator-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the indicator' },
    'indicator-border-width': { variable: '--rfr-wizard-indicator-border-width', fallback: 'max(2px,var(--border-width,1px))', description: 'Outline width of the indicator' },
    'indicator-font-size': { variable: '--rfr-wizard-indicator-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size in the indicator' },
    'indicator-font-weight': { variable: '--rfr-wizard-indicator-font-weight', fallback: '600', description: 'Weight of the number in the indicator, as a number' },
    'indicator-bg': { variable: '--rfr-wizard-indicator-bg', fallback: 'transparent', description: 'Fill of the indicator, upcoming' },
    'indicator-fg': { variable: '--rfr-wizard-indicator-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Number in the indicator, upcoming' },
    'indicator-border': { variable: '--rfr-wizard-indicator-border', fallback: 'hsl(var(--input))', description: 'Outline of the indicator, upcoming' },
    'indicator-bg-current': { variable: '--rfr-wizard-indicator-bg-current', fallback: 'transparent', description: 'Fill of the indicator, current' },
    'indicator-fg-current': { variable: '--rfr-wizard-indicator-fg-current', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Number in the indicator, current' },
    'indicator-border-current': { variable: '--rfr-wizard-indicator-border-current', fallback: 'hsl(var(--primary))', description: 'Outline of the indicator, current' },
    'indicator-bg-complete': { variable: '--rfr-wizard-indicator-bg-complete', fallback: 'hsl(var(--primary))', description: 'Fill of the indicator, complete' },
    'indicator-bg-complete-hover': { variable: '--rfr-wizard-indicator-bg-complete-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the indicator under the pointer, complete, where the step can be opened' },
    'indicator-fg-complete': { variable: '--rfr-wizard-indicator-fg-complete', fallback: 'hsl(var(--primary-foreground))', description: 'Check mark in the indicator, complete' },
    'indicator-border-complete': { variable: '--rfr-wizard-indicator-border-complete', fallback: 'hsl(var(--primary))', description: 'Outline of the indicator, complete' },
    ring: { variable: '--rfr-wizard-ring', fallback: 'hsl(var(--ring))', description: 'Focus outline around the indicator of a step that can be opened' },
    'connector-width': { variable: '--rfr-wizard-connector-width', fallback: '2px', description: 'Thickness of the line between two steps' },
    'connector-gap': { variable: '--rfr-wizard-connector-gap', fallback: '0.375rem', description: 'Room between the line and an indicator' },
    'connector-bg': { variable: '--rfr-wizard-connector-bg', fallback: 'hsl(var(--border))', description: 'Line to the next step' },
    'connector-bg-complete': { variable: '--rfr-wizard-connector-bg-complete', fallback: 'hsl(var(--primary))', description: 'Line from a complete step to the next' },
    'label-font-size': { variable: '--rfr-wizard-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a label' },
    'label-font-weight': { variable: '--rfr-wizard-label-font-weight', fallback: '500', description: 'Weight of a label, as a number' },
    'label-fg': { variable: '--rfr-wizard-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label of an upcoming step' },
    'label-fg-current': { variable: '--rfr-wizard-label-fg-current', fallback: 'hsl(var(--foreground))', description: 'Label of the current step' },
    'label-fg-complete': { variable: '--rfr-wizard-label-fg-complete', fallback: 'hsl(var(--foreground))', description: 'Label of a complete step' },
    'optional-font-size': { variable: '--rfr-wizard-optional-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of "(Optional)"' },
    'optional-fg': { variable: '--rfr-wizard-optional-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of "(Optional)"' },
    'footer-margin': { variable: '--rfr-wizard-footer-margin', fallback: '1.5rem', description: 'Room above the buttons' },
    'footer-gap': { variable: '--rfr-wizard-footer-gap', fallback: '0.5rem', description: 'Room between two buttons' },
  },
}

/**
 * Root container that holds the step rail and the content/footer area
 * side-by-side (vertical) or stacked (horizontal).
 *
 * It wraps, so the content moves below a vertical rail where the two do not fit
 * side by side, whatever the width of the screen.
 */
export const wizardVariants = cva({
  base: 'flex flex-wrap gap-[var(--rfr-wizard-gap,2rem)]',
  variants: {
    orientation: {
      vertical: 'flex-row',
      horizontal: 'flex-row',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

/**
 * The step rail — the ordered list of step indicators.
 * Vertical: a narrow column on the left. Horizontal: a row across the top.
 */
export const wizardRailVariants = cva({
  base: 'flex shrink-0',
  variants: {
    orientation: {
      vertical: 'max-w-[min(100%,var(--rfr-wizard-rail-width,16rem))] flex-col',
      // What scrolls is cut at its edge: the room there is for a focus outline.
      horizontal: '-m-1 w-[calc(100%+0.5rem)] flex-row items-start overflow-x-auto p-1',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

/**
 * A single step item in the rail. The `status` variant drives colour so
 * adapters never inline these classes.
 */
export const wizardStepItemVariants = cva({
  base: 'relative flex',
  variants: {
    orientation: {
      vertical: 'min-h-[calc(var(--rfr-wizard-indicator-size,2rem)+var(--rfr-wizard-step-gap,2.25rem))] flex-row gap-3 last:min-h-0',
      horizontal: 'min-w-[var(--rfr-wizard-step-min-width,5.5rem)] flex-1 flex-col items-center gap-3 px-2 text-center',
    },
    status: {
      complete: '',
      current: '',
      upcoming: '',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
    status: 'upcoming',
  },
})

// The indicator of Steps, in the wizard's own properties.
const indicatorLook = cva({
  base: '[--rfr-steps-indicator-size:var(--rfr-wizard-indicator-size,2rem)] [--rfr-steps-indicator-radius:var(--rfr-wizard-indicator-radius,var(--radius-pill,9999px))] [--rfr-steps-indicator-border-width:var(--rfr-wizard-indicator-border-width,max(2px,var(--border-width,1px)))] [--rfr-steps-indicator-font-size:var(--rfr-wizard-indicator-font-size,var(--font-size-sm,0.875rem))] [--rfr-steps-indicator-font-weight:var(--rfr-wizard-indicator-font-weight,600)] [--rfr-steps-ring:var(--rfr-wizard-ring,hsl(var(--ring)))]',
  variants: {
    status: {
      complete: '[--rfr-steps-indicator-border-completed:var(--rfr-wizard-indicator-border-complete,hsl(var(--primary)))] [--rfr-steps-indicator-bg-completed:var(--rfr-wizard-indicator-bg-complete,hsl(var(--primary)))] [--rfr-steps-indicator-bg-completed-hover:var(--rfr-wizard-indicator-bg-complete-hover,hsl(var(--primary)/0.9))] [--rfr-steps-indicator-fg-completed:var(--rfr-wizard-indicator-fg-complete,hsl(var(--primary-foreground)))]',
      current: '[--rfr-steps-indicator-border-active:var(--rfr-wizard-indicator-border-current,hsl(var(--primary)))] [--rfr-steps-indicator-bg-active:var(--rfr-wizard-indicator-bg-current,transparent)] [--rfr-steps-indicator-bg-hover:var(--rfr-wizard-indicator-bg-current,transparent)] [--rfr-steps-indicator-fg-active:var(--rfr-wizard-indicator-fg-current,hsl(var(--primary-text,var(--primary))))]',
      upcoming: '[--rfr-steps-indicator-border:var(--rfr-wizard-indicator-border,hsl(var(--input)))] [--rfr-steps-indicator-bg:var(--rfr-wizard-indicator-bg,transparent)] [--rfr-steps-indicator-fg:var(--rfr-wizard-indicator-fg,hsl(var(--muted-foreground)))]',
    },
  },
})

/** The circular step indicator (the number/check badge on the rail). */
export const wizardStepIndicatorVariants = ({ status = 'upcoming' }: { status?: 'complete' | 'current' | 'upcoming' } = {}): string =>
  cn(
    stepIndicatorVariants({ status: ({ complete: 'completed', current: 'active', upcoming: 'upcoming' } as const)[status] }),
    indicatorLook({ status }),
  )

/** Holds the label and "(Optional)". Vertical, its first line sits level with the middle of the indicator. */
export const wizardStepTextVariants = cva({
  base: 'flex min-w-0 max-w-full flex-col break-words',
  variants: {
    orientation: {
      vertical: '[:not(:last-child)>&]:pb-4 pt-[max(0px,calc((var(--rfr-wizard-indicator-size,2rem)-1.25rem)/2))]',
      horizontal: '',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

/** The label text next to / below the step indicator. */
export const wizardStepLabelVariants = cva({
  base: 'text-[length:var(--rfr-wizard-label-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-wizard-label-font-weight,500)] transition-colors motion-reduce:transition-none',
  variants: {
    status: {
      complete: 'text-[color:var(--rfr-wizard-label-fg-complete,hsl(var(--foreground)))]',
      current: 'text-[color:var(--rfr-wizard-label-fg-current,hsl(var(--foreground)))]',
      upcoming: 'text-[color:var(--rfr-wizard-label-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    status: 'upcoming',
  },
})

/**
 * The button in the label of a step that can be opened. It looks like the label
 * and reaches over the whole step. The current step keeps its button, and with it
 * the focus of whoever just opened it, but a press does nothing.
 */
export const wizardStepTriggerVariants = cva({
  base: `${stepTriggerVariants()} aria-[current=step]:cursor-default`,
})

/** "(Optional)" sub-label shown beneath the step label. */
export const wizardStepOptionalClass =
  'mt-0.5 text-[length:var(--rfr-wizard-optional-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-wizard-optional-fg,hsl(var(--muted-foreground)))]'

/**
 * The connector line drawn between two adjacent step indicators.
 * Placed inside the step it starts from, from the centre of its indicator to
 * the centre of the next, less the room around each.
 */
export const wizardConnectorVariants = cva({
  base: 'absolute rounded-full transition-colors motion-reduce:transition-none',
  variants: {
    orientation: {
      vertical: 'bottom-[var(--rfr-wizard-connector-gap,0.375rem)] start-[calc((var(--rfr-wizard-indicator-size,2rem)-var(--rfr-wizard-connector-width,2px))/2)] top-[calc(var(--rfr-wizard-indicator-size,2rem)+var(--rfr-wizard-connector-gap,0.375rem))] w-[var(--rfr-wizard-connector-width,2px)]',
      horizontal: 'start-[calc(50%+var(--rfr-wizard-indicator-size,2rem)/2+var(--rfr-wizard-connector-gap,0.375rem))] top-[calc((var(--rfr-wizard-indicator-size,2rem)-var(--rfr-wizard-connector-width,2px))/2)] h-[var(--rfr-wizard-connector-width,2px)] w-[calc(100%-var(--rfr-wizard-indicator-size,2rem)-2*var(--rfr-wizard-connector-gap,0.375rem))]',
    },
    complete: {
      true: 'bg-[var(--rfr-wizard-connector-bg-complete,hsl(var(--primary)))]',
      false: 'bg-[var(--rfr-wizard-connector-bg,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
    complete: 'false',
  },
})

/** The main content area to the right (vertical) or below (horizontal) the rail. */
export const wizardContentClass =
  'flex min-w-0 flex-[1_1_min(100%,var(--rfr-wizard-content-min-width,18rem))] flex-col'

/** Footer row that holds the Back / Skip / Next-or-Complete buttons. */
export const wizardFooterClass =
  'mt-[var(--rfr-wizard-footer-margin,1.5rem)] flex flex-wrap items-center gap-[var(--rfr-wizard-footer-gap,0.5rem)]'

/** The primary action button (Next / Complete). */
export const wizardPrimaryButtonVariants = cva({ base: buttonVariants() })

/** The secondary action button (Back / Skip). */
export const wizardSecondaryButtonVariants = cva({ base: buttonVariants({ variant: 'outline' }) })
