import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { menuLabelClass } from '@refraction-ui/dropdown-menu'
import {
  selectContentVariants,
  selectIconClass,
  selectItemCheckClass,
  selectItemVariants,
  selectTriggerVariants,
  selectValueClass,
} from '@refraction-ui/select'

/**
 * What a brand can set on a language selector alone. Its list and rows read what
 * every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so a
 * brand sets those once. Each falls back to the theme's tokens.
 */
export const languageSelectorTokens: TokenContract = {
  name: 'language-selector',
  tokens: {
    bg: { variable: '--rfr-language-selector-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-language-selector-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-language-selector-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-language-selector-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-language-selector-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-language-selector-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-language-selector-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-language-selector-ring', fallback: 'hsl(var(--ring))', description: 'Ring while focused or open' },
    radius: { variable: '--rfr-language-selector-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-language-selector-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-language-selector-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-language-selector-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-language-selector-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-language-selector-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-language-selector-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-language-selector-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-language-selector-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-language-selector-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-language-selector-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
  },
}

/** The trigger is a select's, and takes this field's own properties for it. */
const triggerLook =
  '[--rfr-select-bg:var(--rfr-language-selector-bg,hsl(var(--background)))] [--rfr-select-fg:var(--rfr-language-selector-fg,hsl(var(--foreground)))] [--rfr-select-placeholder:var(--rfr-language-selector-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [--rfr-select-border:var(--rfr-language-selector-border,hsl(var(--input)))] [--rfr-select-border-hover:var(--rfr-language-selector-border-hover,hsl(var(--foreground)/0.25))] [--rfr-select-border-invalid:var(--rfr-language-selector-border-invalid,hsl(var(--destructive-text,var(--destructive))))] [--rfr-select-border-width:var(--rfr-language-selector-border-width,max(1px,var(--border-width,1px)))] [--rfr-select-ring:var(--rfr-language-selector-ring,hsl(var(--ring)))] [--rfr-select-radius:var(--rfr-language-selector-radius,calc(var(--radius)-2px))] [--rfr-select-shadow:var(--rfr-language-selector-shadow,var(--shadow-sm))] [--rfr-select-padding-x:var(--rfr-language-selector-padding-x,0.75rem)] [--rfr-select-icon-fg:var(--rfr-language-selector-icon-fg,hsl(var(--muted-foreground)))] [--rfr-select-disabled-opacity:var(--rfr-language-selector-disabled-opacity,var(--disabled-opacity,0.5))] [--rfr-select-height-sm:var(--rfr-language-selector-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] [--rfr-select-font-size-sm:var(--rfr-language-selector-font-size-sm,var(--font-size-xs,0.75rem))] [--rfr-select-height:var(--rfr-language-selector-height,var(--input-height,2.5rem))] [--rfr-select-font-size:var(--rfr-language-selector-font-size,var(--font-size-sm,0.875rem))] [--rfr-select-height-lg:var(--rfr-language-selector-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] [--rfr-select-font-size-lg:var(--rfr-language-selector-font-size-lg,var(--font-size-base,1rem))]'

const defaultSize = `${selectTriggerVariants()} min-w-[10rem]`

/**
 * The trigger, no narrower than its size says and as wide as the wrapper once that has a width. `md` is
 * the first name of `default`.
 */
export const selectorVariants = cva({
  base: triggerLook,
  variants: {
    size: {
      sm: `${selectTriggerVariants({ size: 'sm' })} min-w-[7.5rem]`,
      default: defaultSize,
      md: defaultSize,
      lg: `${selectTriggerVariants({ size: 'lg' })} min-w-[12.5rem]`,
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/** Positioning context: the list floats under the trigger. */
export const languageSelectorRootClass = 'relative inline-block max-w-full'

/** The text of the trigger; ends in an ellipsis, and is dimmed while nothing is picked. */
export const languageSelectorValueClass = selectValueClass

/** The chevron at the end of the trigger. */
export const languageSelectorIconClass = selectIconClass

/** The list: a select's, and shorter. */
export const languageSelectorListClass = `${selectContentVariants()} [--list-max-height:15rem]`

/** The heading of a group of languages, as written. */
export const languageSelectorGroupClass = menuLabelClass

/** A row, as in a select. */
export const optionVariants = selectItemVariants

/** The check at the end of a chosen row. Rows that always hold one show it by their `aria-selected`. */
export const languageSelectorCheckClass = selectItemCheckClass
