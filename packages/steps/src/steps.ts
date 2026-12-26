import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

export type StepsOrientation = 'vertical' | 'horizontal'
export type StepStatus = 'completed' | 'active' | 'upcoming'

/** What a step's title is in the page: a heading of its level, or a plain box where the steps are no part of its outline. */
export type StepTitleLevel = 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6' | 'div'

export interface StepsAPI {
  dataAttributes: Record<string, string>
}

export function createSteps(orientation: StepsOrientation = 'vertical'): StepsAPI {
  return { dataAttributes: { 'data-slot': 'steps', 'data-orientation': orientation } }
}

export function createStep(status: StepStatus = 'upcoming'): StepsAPI {
  return {
    dataAttributes: {
      'data-slot': 'step',
      'data-state': status,
      ...(status === 'active' ? { 'aria-current': 'step' } : {}),
    },
  }
}

export function createStepIndicator(status: StepStatus = 'upcoming'): StepsAPI {
  return { dataAttributes: { 'data-slot': 'step-indicator', 'data-state': status } }
}

export function createStepContent(): StepsAPI {
  return { dataAttributes: { 'data-slot': 'step-content' } }
}

export function createStepTitle(): StepsAPI {
  return { dataAttributes: { 'data-slot': 'step-title' } }
}

/** The button inside a title that makes the whole step one to press. */
export function createStepTrigger(): StepsAPI {
  return { dataAttributes: { 'data-slot': 'step-trigger' } }
}

export function createStepDescription(): StepsAPI {
  return { dataAttributes: { 'data-slot': 'step-description' } }
}

/** Every custom property the steps read. A brand sets any of them; each falls back to the theme's tokens. */
export const stepsTokens: TokenContract = {
  name: 'steps',
  tokens: {
    gap: { variable: '--rfr-steps-gap', fallback: '2rem', description: 'Room between two steps, vertical' },
    fg: { variable: '--rfr-steps-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of an upcoming step' },
    'fg-active': { variable: '--rfr-steps-fg-active', fallback: 'hsl(var(--foreground))', description: 'Text of the active step' },
    'fg-completed': { variable: '--rfr-steps-fg-completed', fallback: 'hsl(var(--foreground))', description: 'Text of a completed step' },
    'indicator-size': { variable: '--rfr-steps-indicator-size', fallback: '2rem', description: 'Width and height of the indicator' },
    'indicator-radius': { variable: '--rfr-steps-indicator-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the indicator' },
    'indicator-gap': { variable: '--rfr-steps-indicator-gap', fallback: '0.75rem', description: 'Room between indicator and text' },
    'indicator-border-width': { variable: '--rfr-steps-indicator-border-width', fallback: 'max(2px,var(--border-width,1px))', description: 'Outline width of the indicator' },
    'indicator-font-size': { variable: '--rfr-steps-indicator-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size in the indicator' },
    'indicator-font-weight': { variable: '--rfr-steps-indicator-font-weight', fallback: '600', description: 'Weight of the text in the indicator, as a number' },
    'indicator-bg': { variable: '--rfr-steps-indicator-bg', fallback: 'transparent', description: 'Fill of the indicator, upcoming' },
    'indicator-fg': { variable: '--rfr-steps-indicator-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icon in the indicator, upcoming' },
    'indicator-border': { variable: '--rfr-steps-indicator-border', fallback: 'hsl(var(--input))', description: 'Outline of the indicator, upcoming' },
    'indicator-bg-active': { variable: '--rfr-steps-indicator-bg-active', fallback: 'transparent', description: 'Fill of the indicator, active' },
    'indicator-fg-active': { variable: '--rfr-steps-indicator-fg-active', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text and icon in the indicator, active' },
    'indicator-border-active': { variable: '--rfr-steps-indicator-border-active', fallback: 'hsl(var(--primary))', description: 'Outline of the indicator, active' },
    'indicator-bg-completed': { variable: '--rfr-steps-indicator-bg-completed', fallback: 'hsl(var(--primary))', description: 'Fill of the indicator, completed' },
    'indicator-fg-completed': { variable: '--rfr-steps-indicator-fg-completed', fallback: 'hsl(var(--primary-foreground))', description: 'Text and icon in the indicator, completed' },
    'indicator-border-completed': { variable: '--rfr-steps-indicator-border-completed', fallback: 'hsl(var(--primary))', description: 'Outline of the indicator, completed' },
    'indicator-bg-hover': { variable: '--rfr-steps-indicator-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of the indicator under the pointer, where a step can be pressed' },
    'indicator-bg-completed-hover': { variable: '--rfr-steps-indicator-bg-completed-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'The same for a completed step' },
    ring: { variable: '--rfr-steps-ring', fallback: 'hsl(var(--ring))', description: 'Focus outline around the indicator of a step that can be pressed' },
    'connector-width': { variable: '--rfr-steps-connector-width', fallback: '2px', description: 'Thickness of the line between two steps. `0px` takes the line away' },
    'connector-gap': { variable: '--rfr-steps-connector-gap', fallback: '0.375rem', description: 'Room between the line and an indicator' },
    'connector-bg': { variable: '--rfr-steps-connector-bg', fallback: 'hsl(var(--border))', description: 'Line to the next step' },
    'connector-bg-completed': { variable: '--rfr-steps-connector-bg-completed', fallback: 'hsl(var(--primary))', description: 'Line from a completed step to the next' },
    'title-font-size': { variable: '--rfr-steps-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a title' },
    'title-font-weight': { variable: '--rfr-steps-title-font-weight', fallback: '600', description: 'Weight of a title, as a number' },
    'description-font-size': { variable: '--rfr-steps-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a description' },
    'description-fg': { variable: '--rfr-steps-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a description' },
  },
}

export const stepsVariants = cva({
  base: 'flex',
  variants: {
    orientation: {
      vertical: 'flex-col',
      horizontal: 'flex-row',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

// A step finds its layout from the `data-orientation` around it, so that it has
// no orientation of its own to keep in step. `:where()` keeps that layout weaker
// than any class a consumer adds.
//
// The line to the next step is the step's own `::before`: from the centre of
// this indicator to the centre of the next, less the room around each.
export const stepVariants = cva({
  base: "relative flex gap-[var(--rfr-steps-indicator-gap,0.75rem)] [:where([data-slot=steps][data-orientation=horizontal]>&)]:min-w-0 [:where([data-slot=steps][data-orientation=horizontal]>&)]:flex-1 [:where([data-slot=steps][data-orientation=horizontal]>&)]:flex-col [:where([data-slot=steps][data-orientation=horizontal]>&)]:items-center [:where([data-slot=steps][data-orientation=horizontal]>&)]:text-center before:absolute before:rounded-full before:content-[''] last:before:hidden [[data-orientation=vertical]>&]:before:start-[calc((var(--rfr-steps-indicator-size,2rem)-var(--rfr-steps-connector-width,2px))/2)] [[data-orientation=vertical]>&]:before:top-[calc(var(--rfr-steps-indicator-size,2rem)+var(--rfr-steps-connector-gap,0.375rem))] [[data-orientation=vertical]>&]:before:bottom-[var(--rfr-steps-connector-gap,0.375rem)] [[data-orientation=vertical]>&]:before:w-[var(--rfr-steps-connector-width,2px)] [[data-orientation=horizontal]>&]:before:start-[calc(50%+var(--rfr-steps-indicator-size,2rem)/2+var(--rfr-steps-connector-gap,0.375rem))] [[data-orientation=horizontal]>&]:before:top-[calc((var(--rfr-steps-indicator-size,2rem)-var(--rfr-steps-connector-width,2px))/2)] [[data-orientation=horizontal]>&]:before:h-[var(--rfr-steps-connector-width,2px)] [[data-orientation=horizontal]>&]:before:w-[calc(100%-var(--rfr-steps-indicator-size,2rem)-2*var(--rfr-steps-connector-gap,0.375rem))]",
  variants: {
    status: {
      completed: 'text-[color:var(--rfr-steps-fg-completed,hsl(var(--foreground)))] before:bg-[var(--rfr-steps-connector-bg-completed,hsl(var(--primary)))]',
      active: 'text-[color:var(--rfr-steps-fg-active,hsl(var(--foreground)))] before:bg-[var(--rfr-steps-connector-bg,hsl(var(--border)))]',
      upcoming: 'text-[color:var(--rfr-steps-fg,hsl(var(--muted-foreground)))] before:bg-[var(--rfr-steps-connector-bg,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    status: 'upcoming',
  },
})

export const stepIndicatorVariants = cva({
  base: 'flex size-[var(--rfr-steps-indicator-size,2rem)] shrink-0 items-center justify-center rounded-[var(--rfr-steps-indicator-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-steps-indicator-border-width,max(2px,var(--border-width,1px)))] border-solid text-[length:var(--rfr-steps-indicator-font-size,var(--font-size-sm,0.875rem))] leading-none [font-weight:var(--rfr-steps-indicator-font-weight,600)] tabular-nums transition-colors motion-reduce:transition-none [[data-slot=step]:has([data-slot=step-trigger]:focus-visible)>&]:[outline:2px_solid_var(--rfr-steps-ring,hsl(var(--ring)))] [[data-slot=step]:has([data-slot=step-trigger]:focus-visible)>&]:outline-offset-2',
  variants: {
    status: {
      completed: 'border-[color:var(--rfr-steps-indicator-border-completed,hsl(var(--primary)))] bg-[var(--rfr-steps-indicator-bg-completed,hsl(var(--primary)))] text-[color:var(--rfr-steps-indicator-fg-completed,hsl(var(--primary-foreground)))] [[data-slot=step]:has([data-slot=step-trigger]:hover:enabled)>&]:bg-[var(--rfr-steps-indicator-bg-completed-hover,hsl(var(--primary)/0.9))]',
      active: 'border-[color:var(--rfr-steps-indicator-border-active,hsl(var(--primary)))] bg-[var(--rfr-steps-indicator-bg-active,transparent)] text-[color:var(--rfr-steps-indicator-fg-active,hsl(var(--primary-text,var(--primary))))] [[data-slot=step]:has([data-slot=step-trigger]:hover:enabled)>&]:bg-[var(--rfr-steps-indicator-bg-hover,hsl(var(--muted)))]',
      upcoming: 'border-[color:var(--rfr-steps-indicator-border,hsl(var(--input)))] bg-[var(--rfr-steps-indicator-bg,transparent)] text-[color:var(--rfr-steps-indicator-fg,hsl(var(--muted-foreground)))] [[data-slot=step]:has([data-slot=step-trigger]:hover:enabled)>&]:bg-[var(--rfr-steps-indicator-bg-hover,hsl(var(--muted)))]',
    },
  },
  defaultVariants: {
    status: 'upcoming',
  },
})

// Vertical, the first line of the text sits level with the middle of the
// indicator, and the room below it is what the line to the next step runs through.
export const stepContentVariants = cva({
  base: 'min-w-0 flex-1 break-words [:where([data-orientation=vertical]>[data-slot=step]>&)]:pt-[calc((var(--rfr-steps-indicator-size,2rem)-1.25rem)/2)] [:where([data-orientation=vertical]>[data-slot=step]:not(:last-child)>&)]:pb-[var(--rfr-steps-gap,2rem)] [:where([data-orientation=horizontal]>[data-slot=step]>&)]:max-w-full [:where([data-orientation=horizontal]>[data-slot=step]>&)]:px-2',
})

export const stepTitleVariants = cva({
  base: 'text-[length:var(--rfr-steps-title-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-steps-title-font-weight,600)]',
})

// A button that looks like the title it stands in. Its `::after` lies over the
// whole step, so that the indicator and the description can be pressed too, and
// the focus outline goes around the indicator; without one it keeps its own.
export const stepTriggerVariants = cva({
  base: "cursor-pointer border-0 bg-transparent p-0 [font:inherit] text-inherit [text-align:inherit] after:absolute after:inset-0 after:content-[''] disabled:cursor-default focus-visible:[outline:2px_solid_var(--rfr-steps-ring,hsl(var(--ring)))] focus-visible:outline-offset-2 [[data-slot=step]:has(>[data-slot=step-indicator])_&]:focus-visible:outline-none",
})

export const stepDescriptionVariants = cva({
  base: 'mt-0.5 text-[length:var(--rfr-steps-description-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-steps-description-fg,hsl(var(--muted-foreground)))]',
})
