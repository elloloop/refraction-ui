import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a question flow reads. A brand sets any of them; each falls back to the theme's tokens. */
export const questionFlowTokens: TokenContract = {
  name: 'question-flow',
  tokens: {
    bg: { variable: '--rfr-question-flow-bg', fallback: 'hsl(var(--background))', description: 'Behind a flow that fills the screen: a colour, a gradient or a picture' },
    width: { variable: '--rfr-question-flow-width', fallback: '36rem', description: 'Widest that the flow gets' },
    gap: { variable: '--rfr-question-flow-gap', fallback: '1.5rem', description: 'Room between progress, question and buttons' },
    'question-gap': { variable: '--rfr-question-flow-question-gap', fallback: '0.75rem', description: 'Room between title, description, field and error' },
    'title-fg': { variable: '--rfr-question-flow-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title' },
    'title-font-family': { variable: '--rfr-question-flow-title-font-family', fallback: 'var(--font-heading,inherit)', description: 'Typeface of the title' },
    'title-font-size': { variable: '--rfr-question-flow-title-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-question-flow-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-question-flow-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description, hints and notices' },
    'description-font-size': { variable: '--rfr-question-flow-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of them' },
    'choice-font-size': { variable: '--rfr-question-flow-choice-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of choices, yes and no' },
    'choice-radius': { variable: '--rfr-question-flow-choice-radius', fallback: 'var(--radius)', description: 'Corners of a choice' },
    'choice-border': { variable: '--rfr-question-flow-choice-border', fallback: 'color-mix(in srgb,hsl(var(--muted-foreground)) 35%,transparent)', description: 'Outline of a choice' },
    'choice-border-width': { variable: '--rfr-question-flow-choice-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a choice' },
    'choice-border-chosen': { variable: '--rfr-question-flow-choice-border-chosen', fallback: 'hsl(var(--primary))', description: 'Outline of a chosen choice, and under the pointer' },
    'choice-bg-chosen': { variable: '--rfr-question-flow-choice-bg-chosen', fallback: 'hsl(var(--primary)/0.1)', description: 'Fill of a chosen choice' },
    'error-fg': { variable: '--rfr-question-flow-error-fg', fallback: 'hsl(var(--destructive-text))', description: 'Error' },
  },
}

// The 4 px at each side are room for a focus ring, where a parent cuts off what is outside.
export const questionFlowClass =
  'mx-auto flex w-full px-1 max-w-[var(--rfr-question-flow-width,36rem)] flex-col gap-[var(--rfr-question-flow-gap,1.5rem)] text-start outline-none'

/**
 * `fullScreen`. The two variables are what an on-screen keyboard leaves free,
 * which the page's own height does not follow in every browser.
 */
export const questionFlowFullScreenClass =
  'fixed inset-x-0 top-[var(--question-flow-top,0px)] z-40 flex h-[var(--question-flow-height,100dvh)] flex-col text-start outline-none [background:var(--rfr-question-flow-bg,hsl(var(--background)))] pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)] pl-[env(safe-area-inset-left)] pr-[env(safe-area-inset-right)]'

/** The logo and the close button, over the progress. */
export const questionFlowTopClass = 'flex shrink-0 flex-col gap-3 px-4 pt-4 sm:px-6'

export const questionFlowBarClass = 'flex min-h-11 items-center justify-between gap-4'

/** What is between the progress and the buttons, which alone scrolls. */
export const questionFlowScrollClass = 'min-h-0 flex-1 overflow-y-auto overscroll-contain px-4 sm:px-6'

/** In the middle when it is short, from its top when it is long. */
export const questionFlowMiddleClass =
  'mx-auto flex min-h-full w-full max-w-[var(--rfr-question-flow-width,36rem)] flex-col justify-center gap-[var(--rfr-question-flow-gap,1.5rem)] px-1 py-6'

export const questionFlowBottomClass = 'shrink-0 border-t border-border px-4 py-4 sm:px-6'

/** Under the buttons, outside the form. */
export const questionFlowFooterClass = 'shrink-0 px-4 pb-4 sm:px-6'

export const questionFlowBottomInnerClass =
  'mx-auto flex w-full max-w-[var(--rfr-question-flow-width,36rem)] flex-col gap-3 px-1'

/** `align="center"`. */
export const questionFlowCenteredClass = 'text-center [&_[data-slot=actions]]:justify-center'

export const questionFlowStepClass = 'm-0 flex min-w-0 flex-col gap-[var(--rfr-question-flow-question-gap,0.75rem)] border-0 p-0'

export const questionFlowTitleClass =
  'm-0 text-balance break-words leading-[var(--heading-line-height,1.2)] text-[length:var(--rfr-question-flow-title-font-size,var(--font-size-xl,1.25rem))] text-[color:var(--rfr-question-flow-title-fg,hsl(var(--foreground)))] [font-family:var(--rfr-question-flow-title-font-family,var(--font-heading,inherit))] [font-weight:var(--rfr-question-flow-title-font-weight,var(--heading-weight,600))] outline-none'

/** One question at a time, the question is the screen: larger from a small tablet up. */
export const questionFlowStepTitleClass =
  'sm:text-[length:var(--rfr-question-flow-title-font-size,var(--font-size-2xl,1.5rem))]'

export const questionFlowDescriptionClass =
  'm-0 break-words text-pretty leading-normal text-[length:var(--rfr-question-flow-description-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-question-flow-description-fg,hsl(var(--muted-foreground)))]'

export const questionFlowErrorClass =
  'm-0 text-[length:var(--rfr-question-flow-description-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-question-flow-error-fg,hsl(var(--destructive-text)))]'

export const questionFlowActionsClass = 'flex flex-wrap items-center gap-3'

/** A key hint: for a pointer that can hover, so not on touch. */
export const questionFlowHintClass = 'hidden [@media(hover:hover)]:inline-flex'

/** The choices of one question, 8 px apart. */
export const questionFlowChoiceListClass = 'flex flex-col gap-2'

// A radio's own label says its text size, gap and alignment, so these are set
// where they win over it: single and multiple choice look the same.
const choiceText =
  '[&]:items-center gap-3 [--rfr-radio-gap:0.75rem] text-start leading-6 text-[length:var(--rfr-question-flow-choice-font-size,var(--font-size-base,1rem))] [--rfr-radio-font-size:var(--rfr-question-flow-choice-font-size,var(--font-size-base,1rem))]'

/** A choice on a page: a plain circle or box, and the whole line answers a press. */
export const questionFlowChoiceClass = `flex min-h-8 ${choiceText} [@media(pointer:coarse)]:min-h-11`

/** The label of a radio inside such a line. */
export const questionFlowChoiceRadioClass = `w-full ${choiceText} [&>[role=radio]]:mt-0`

/**
 * A choice, one question at a time: a bordered row. Its radio or checkbox covers
 * it unseen, so that a press anywhere chooses, and the row shows the state and
 * the focus. The ring lies on the row, so nothing around the flow cuts it off.
 */
export const questionFlowRowClass = [
  `relative flex w-full min-h-11 cursor-pointer px-3 py-2 ${choiceText}`,
  'rounded-[var(--rfr-question-flow-choice-radius,var(--radius))] border-solid',
  'border-[length:var(--rfr-question-flow-choice-border-width,max(1px,var(--border-width,1px)))]',
  'border-[color:var(--rfr-question-flow-choice-border,color-mix(in_srgb,hsl(var(--muted-foreground))_35%,transparent))]',
  'hover:border-[color:var(--rfr-question-flow-choice-border-chosen,hsl(var(--primary)))]',
  'data-[state=checked]:border-[color:var(--rfr-question-flow-choice-border-chosen,hsl(var(--primary)))]',
  'data-[state=checked]:bg-[var(--rfr-question-flow-choice-bg-chosen,hsl(var(--primary)/0.1))]',
  '[[aria-invalid=true]_&]:border-[color:var(--rfr-question-flow-error-fg,hsl(var(--destructive-text)))]',
  '[&:has([aria-invalid=true])]:border-[color:var(--rfr-question-flow-error-fg,hsl(var(--destructive-text)))]',
  '[&:has(:focus-visible)]:[outline:2px_solid_hsl(var(--ring))] [&:has(:focus-visible)]:[outline-offset:1px]',
  '[&>[role=radio]]:absolute [&>[role=radio]]:inset-0 [&>[role=radio]]:m-0 [&>[role=radio]]:size-full [&>[role=radio]]:opacity-0',
  '[&>[role=checkbox]]:absolute [&>[role=checkbox]]:inset-0 [&>[role=checkbox]]:size-full [&>[role=checkbox]]:opacity-0',
  '[&>span]:min-w-0 [&>span]:flex-1',
].join(' ')

/** The key of a choice, at its start. */
export const questionFlowKeyClass = `${questionFlowHintClass} shrink-0`

/** The tick at the end of a chosen row. */
export const questionFlowCheckClass =
  'size-4 shrink-0 text-[color:var(--rfr-question-flow-choice-border-chosen,hsl(var(--primary)))]'

export const questionFlowFieldClass = '[@media(pointer:coarse)]:min-h-11'

/** A select with nothing chosen reads as a placeholder. */
export const questionFlowEmptySelectClass = 'text-muted-foreground'
