import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property an empty state reads. A brand sets any of them; each falls back to the theme's tokens. */
export const emptyStateTokens: TokenContract = {
  name: 'empty-state',
  tokens: {
    'padding-x': { variable: '--rfr-empty-state-padding-x', fallback: '1.5rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-empty-state-padding-y', fallback: '2.5rem', description: 'Room above and below' },
    bg: { variable: '--rfr-empty-state-bg', fallback: 'hsl(var(--card))', description: 'Fill, bordered' },
    border: { variable: '--rfr-empty-state-border', fallback: 'hsl(var(--border))', description: 'Outline, bordered' },
    'border-width': { variable: '--rfr-empty-state-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width, bordered' },
    radius: { variable: '--rfr-empty-state-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners, bordered' },
    shadow: { variable: '--rfr-empty-state-shadow', fallback: 'none', description: 'Shadow, bordered' },
    'icon-size': { variable: '--rfr-empty-state-icon-size', fallback: '3rem', description: 'Width and height of the chip around the icon' },
    'icon-radius': { variable: '--rfr-empty-state-icon-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the chip' },
    'glyph-size': { variable: '--rfr-empty-state-glyph-size', fallback: '1.5rem', description: 'Width and height of the icon in the chip, for an `svg` without a width of its own' },
    'icon-gap': { variable: '--rfr-empty-state-icon-gap', fallback: '1rem', description: 'Room between the chip and the title' },
    'icon-bg': { variable: '--rfr-empty-state-icon-bg', fallback: 'hsl(var(--muted))', description: 'Chip, neutral' },
    'icon-fg': { variable: '--rfr-empty-state-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon, neutral' },
    'success-icon-bg': { variable: '--rfr-empty-state-success-icon-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Chip, success' },
    'success-icon-fg': { variable: '--rfr-empty-state-success-icon-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Icon, success' },
    'warning-icon-bg': { variable: '--rfr-empty-state-warning-icon-bg', fallback: 'hsl(var(--warning)/0.08)', description: 'Chip, warning' },
    'warning-icon-fg': { variable: '--rfr-empty-state-warning-icon-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Icon, warning' },
    'danger-icon-bg': { variable: '--rfr-empty-state-danger-icon-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Chip, danger' },
    'danger-icon-fg': { variable: '--rfr-empty-state-danger-icon-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Icon, danger' },
    'title-fg': { variable: '--rfr-empty-state-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title' },
    'title-font-size': { variable: '--rfr-empty-state-title-font-size', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-empty-state-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-empty-state-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text under the title' },
    'description-font-size': { variable: '--rfr-empty-state-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the text under the title' },
    'description-gap': { variable: '--rfr-empty-state-description-gap', fallback: '0.25rem', description: 'Room between the title and the text under it' },
    'description-width': { variable: '--rfr-empty-state-description-width', fallback: '26rem', description: 'The widest a line of that text gets' },
    'actions-gap': { variable: '--rfr-empty-state-actions-gap', fallback: '1.25rem', description: 'Room between the text and the actions' },
  },
}

/**
 * Container for the EmptyState column. The `bordered` variant wraps the
 * content in a card surface.
 */
export const emptyStateVariants = cva({
  base: 'flex flex-col items-center px-[var(--rfr-empty-state-padding-x,1.5rem)] py-[var(--rfr-empty-state-padding-y,2.5rem)] text-center break-words',
  variants: {
    bordered: {
      true: 'rounded-[var(--rfr-empty-state-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-empty-state-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-empty-state-border,hsl(var(--border)))] bg-[var(--rfr-empty-state-bg,hsl(var(--card)))] [box-shadow:var(--rfr-empty-state-shadow,none)]',
      false: '',
    },
  },
  defaultVariants: {
    bordered: 'false',
  },
})

/**
 * Tone-tinted classes for the icon chip. Tone styling lives here as a single
 * source of truth (no scattered inline literals in the adapters).
 */
export const emptyStateIconChipVariants = cva({
  base: 'mb-[var(--rfr-empty-state-icon-gap,1rem)] flex size-[var(--rfr-empty-state-icon-size,3rem)] shrink-0 items-center justify-center rounded-[var(--rfr-empty-state-icon-radius,var(--radius-pill,9999px))] [:where(&>svg:not([width]))]:size-[var(--rfr-empty-state-glyph-size,1.5rem)]',
  variants: {
    tone: {
      neutral: 'bg-[var(--rfr-empty-state-icon-bg,hsl(var(--muted)))] text-[color:var(--rfr-empty-state-icon-fg,hsl(var(--muted-foreground)))]',
      success: 'bg-[var(--rfr-empty-state-success-icon-bg,hsl(var(--success)/0.08))] text-[color:var(--rfr-empty-state-success-icon-fg,hsl(var(--success-text,var(--success))))]',
      warning: 'bg-[var(--rfr-empty-state-warning-icon-bg,hsl(var(--warning)/0.08))] text-[color:var(--rfr-empty-state-warning-icon-fg,hsl(var(--warning-text,var(--warning))))]',
      danger: 'bg-[var(--rfr-empty-state-danger-icon-bg,hsl(var(--destructive-text,var(--destructive))/0.08))] text-[color:var(--rfr-empty-state-danger-icon-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/** Class helpers for the title/description/actions slots. */
export const emptyStateTitleClass =
  'max-w-full text-balance text-[length:var(--rfr-empty-state-title-font-size,var(--font-size-lg,1.125rem))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)] [font-weight:var(--rfr-empty-state-title-font-weight,var(--heading-weight,600))] text-[color:var(--rfr-empty-state-title-fg,hsl(var(--foreground)))]'
export const emptyStateDescriptionClass =
  'mt-[var(--rfr-empty-state-description-gap,0.25rem)] w-full max-w-[var(--rfr-empty-state-description-width,26rem)] text-pretty text-[length:var(--rfr-empty-state-description-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-empty-state-description-fg,hsl(var(--muted-foreground)))]'
export const emptyStateActionsClass =
  'mt-[var(--rfr-empty-state-actions-gap,1.25rem)] flex flex-wrap items-center justify-center gap-2'
