import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a question flow reads. A brand sets any of them; each falls back to the theme's tokens. */
export const questionFlowTokens: TokenContract = {
  name: 'question-flow',
  tokens: {
    width: { variable: '--rfr-question-flow-width', fallback: '36rem', description: 'Widest that the flow gets' },
    gap: { variable: '--rfr-question-flow-gap', fallback: '1.5rem', description: 'Room between progress, question and buttons' },
    'question-gap': { variable: '--rfr-question-flow-question-gap', fallback: '0.75rem', description: 'Room between title, description, field and error' },
    'title-fg': { variable: '--rfr-question-flow-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title' },
    'title-font-family': { variable: '--rfr-question-flow-title-font-family', fallback: 'var(--font-heading,inherit)', description: 'Typeface of the title' },
    'title-font-size': { variable: '--rfr-question-flow-title-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-question-flow-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-question-flow-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description, hints and notices' },
    'description-font-size': { variable: '--rfr-question-flow-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of them' },
    'error-fg': { variable: '--rfr-question-flow-error-fg', fallback: 'hsl(var(--destructive-text))', description: 'Error' },
  },
}

export const questionFlowClass =
  'mx-auto flex w-full max-w-[var(--rfr-question-flow-width,36rem)] flex-col gap-[var(--rfr-question-flow-gap,1.5rem)] text-start outline-none'

/** `align="center"`. */
export const questionFlowCenteredClass = 'text-center [&_[data-slot=actions]]:justify-center'

export const questionFlowStepClass = 'm-0 flex min-w-0 flex-col gap-[var(--rfr-question-flow-question-gap,0.75rem)] border-0 p-0'

export const questionFlowTitleClass =
  'm-0 text-balance break-words leading-[var(--heading-line-height,1.2)] text-[length:var(--rfr-question-flow-title-font-size,var(--font-size-xl,1.25rem))] text-[color:var(--rfr-question-flow-title-fg,hsl(var(--foreground)))] [font-family:var(--rfr-question-flow-title-font-family,var(--font-heading,inherit))] [font-weight:var(--rfr-question-flow-title-font-weight,var(--heading-weight,600))] outline-none'

export const questionFlowDescriptionClass =
  'm-0 break-words text-pretty leading-normal text-[length:var(--rfr-question-flow-description-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-question-flow-description-fg,hsl(var(--muted-foreground)))]'

export const questionFlowErrorClass =
  'm-0 text-[length:var(--rfr-question-flow-description-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-question-flow-error-fg,hsl(var(--destructive-text)))]'

export const questionFlowActionsClass = 'flex flex-wrap items-center gap-3'

/** A key hint: for a pointer that can hover, so not on touch. */
export const questionFlowHintClass = 'hidden [@media(hover:hover)]:inline-flex'

/** A choice: the whole line answers a press, 44 px of it for a finger. */
export const questionFlowChoiceClass = 'flex min-h-8 items-center gap-3 text-start [@media(pointer:coarse)]:min-h-11'

export const questionFlowFieldClass = '[@media(pointer:coarse)]:min-h-11'
