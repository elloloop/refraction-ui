import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a checklist reads. A brand sets any of them; each falls back to the theme's tokens. */
export const checklistTokens: TokenContract = {
  name: 'checklist',
  tokens: {
    gap: { variable: '--rfr-checklist-gap', fallback: '0.125rem', description: 'Room between items' },
    'item-bg-hover': { variable: '--rfr-checklist-item-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of an item under the pointer' },
    'item-radius': { variable: '--rfr-checklist-item-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of an item' },
    'item-gap': { variable: '--rfr-checklist-item-gap', fallback: '0.625rem', description: 'Room between box and text' },
    'item-padding-x': { variable: '--rfr-checklist-item-padding-x', fallback: '0.5rem', description: 'Room left and right of an item' },
    'item-padding-y': { variable: '--rfr-checklist-item-padding-y', fallback: '0.5rem', description: 'Room above and below an item' },
    fg: { variable: '--rfr-checklist-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'fg-checked': { variable: '--rfr-checklist-fg-checked', fallback: 'hsl(var(--muted-foreground))', description: 'Label of a finished item' },
    'font-size': { variable: '--rfr-checklist-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a label' },
    'font-weight': { variable: '--rfr-checklist-font-weight', fallback: '500', description: 'Weight of a label' },
    'description-fg': { variable: '--rfr-checklist-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Descriptions and the progress line' },
    'description-font-size': { variable: '--rfr-checklist-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of descriptions and the progress line' },
    'box-size': { variable: '--rfr-checklist-box-size', fallback: '1rem', description: 'Width and height of a box' },
    'box-radius': { variable: '--rfr-checklist-box-radius', fallback: 'min(calc(var(--radius)-2px),0.25rem)', description: 'Corners of a box' },
    'box-bg': { variable: '--rfr-checklist-box-bg', fallback: 'hsl(var(--background))', description: 'Fill of an empty box' },
    'box-bg-checked': { variable: '--rfr-checklist-box-bg-checked', fallback: 'hsl(var(--primary))', description: 'Fill of a ticked box' },
    'box-fg': { variable: '--rfr-checklist-box-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Tick' },
    'box-border': { variable: '--rfr-checklist-box-border', fallback: 'hsl(var(--muted-foreground)/0.8)', description: 'Outline of an empty box' },
    'box-border-hover': { variable: '--rfr-checklist-box-border-hover', fallback: 'hsl(var(--primary))', description: 'Outline of an empty box under the pointer' },
    'box-border-width': { variable: '--rfr-checklist-box-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a box' },
    ring: { variable: '--rfr-checklist-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-checklist-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-checklist-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/** Outer container that wraps the list and optional progress summary. */
export const checklistContainerClass = 'flex flex-col gap-2'

/** The `role="list"` element holding all item rows. */
export const checklistListClass = 'flex flex-col gap-[var(--rfr-checklist-gap,0.125rem)]'

/**
 * A single item row — a button with checkbox semantics.
 *
 * The type is set here and not on the label, so that the box can stand in the
 * middle of the label's first line.
 */
export const checklistItemVariants = cva({
  // The focus ring lies inside the row: a list is often clipped at its edges.
  base: 'group/checklist-item flex w-full cursor-pointer items-start gap-[var(--rfr-checklist-item-gap,0.625rem)] rounded-[var(--rfr-checklist-item-radius,calc(var(--radius)-2px))] px-[var(--rfr-checklist-item-padding-x,0.5rem)] py-[var(--rfr-checklist-item-padding-y,0.5rem)] text-start text-[length:var(--rfr-checklist-font-size,var(--font-size-sm,0.875rem))] leading-5 transition-colors duration-[var(--rfr-checklist-duration,var(--transition-duration,150ms))] motion-reduce:transition-none enabled:hover:bg-[var(--rfr-checklist-item-bg-hover,hsl(var(--muted)))] enabled:active:bg-[var(--rfr-checklist-item-bg-hover,hsl(var(--muted)))] focus-visible:[outline:2px_solid_var(--rfr-checklist-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-checklist-disabled-opacity,var(--disabled-opacity,0.5))]',
  variants: {
    checked: {
      true: 'text-[color:var(--rfr-checklist-fg-checked,hsl(var(--muted-foreground)))]',
      false: 'text-[color:var(--rfr-checklist-fg,hsl(var(--foreground)))]',
    },
  },
  defaultVariants: {
    checked: 'false',
  },
})

/** The box beside the label: filled and ticked, or empty with an outline. */
export const checklistBoxVariants = cva({
  base: 'mt-[calc((1lh_-_var(--rfr-checklist-box-size,1rem))_/_2)] flex size-[var(--rfr-checklist-box-size,1rem)] shrink-0 items-center justify-center rounded-[var(--rfr-checklist-box-radius,min(calc(var(--radius)-2px),0.25rem))] border-[length:var(--rfr-checklist-box-border-width,max(1px,var(--border-width,1px)))] border-solid transition-colors duration-[var(--rfr-checklist-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    checked: {
      true: 'border-transparent bg-[var(--rfr-checklist-box-bg-checked,hsl(var(--primary)))] text-[color:var(--rfr-checklist-box-fg,hsl(var(--primary-foreground)))]',
      false: 'border-[color:var(--rfr-checklist-box-border,hsl(var(--muted-foreground)/0.8))] bg-[var(--rfr-checklist-box-bg,hsl(var(--background)))] group-enabled/checklist-item:group-hover/checklist-item:border-[color:var(--rfr-checklist-box-border-hover,hsl(var(--primary)))]',
    },
  },
  defaultVariants: {
    checked: 'false',
  },
})

/** Wrapper for label + optional description text. */
export const checklistLabelWrapClass = 'flex min-w-0 flex-col gap-0.5 break-words'

/** The item's primary label. Strikethrough is applied when the item is checked. */
export const checklistLabelVariants = cva({
  base: '[font-weight:var(--rfr-checklist-font-weight,500)]',
  variants: {
    checked: {
      true: 'line-through',
      false: '',
    },
  },
  defaultVariants: {
    checked: 'false',
  },
})

/** Optional description — always in muted text, smaller than the label. */
export const checklistDescriptionClass =
  'leading-4 text-[length:var(--rfr-checklist-description-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-checklist-description-fg,hsl(var(--muted-foreground)))]'

/** Progress summary line shown below the list, in line with the boxes, when `showProgress` is true. */
export const checklistProgressClass =
  'px-[var(--rfr-checklist-item-padding-x,0.5rem)] text-[length:var(--rfr-checklist-description-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-checklist-description-fg,hsl(var(--muted-foreground)))] tabular-nums'
