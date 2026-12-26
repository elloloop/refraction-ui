import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { badgeVariants } from '@refraction-ui/badge'
import {
  selectContentVariants,
  selectIconClass,
  selectItemCheckClass,
  selectItemVariants,
  selectTriggerVariants,
  selectValueClass,
} from '@refraction-ui/select'

/**
 * What a brand can set on a version selector alone. Its list and rows read what
 * every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so a
 * brand sets those once. Each falls back to the theme's tokens.
 */
export const versionSelectorTokens: TokenContract = {
  name: 'version-selector',
  tokens: {
    bg: { variable: '--rfr-version-selector-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-version-selector-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-version-selector-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-version-selector-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-version-selector-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-version-selector-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-version-selector-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-version-selector-ring', fallback: 'hsl(var(--ring))', description: 'Ring while focused or open' },
    radius: { variable: '--rfr-version-selector-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-version-selector-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-version-selector-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-version-selector-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-version-selector-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-version-selector-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-version-selector-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-version-selector-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-version-selector-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-version-selector-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-version-selector-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
    'badge-bg': { variable: '--rfr-version-selector-badge-bg', fallback: 'hsl(var(--primary)/0.08)', description: 'Fill of the Latest badge' },
    'badge-fg': { variable: '--rfr-version-selector-badge-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of the Latest badge' },
    'badge-radius': { variable: '--rfr-version-selector-badge-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners of the Latest badge' },
  },
}

/** The trigger is a select's, and takes this field's own properties for it. */
const triggerLook =
  '[--rfr-select-bg:var(--rfr-version-selector-bg,hsl(var(--background)))] [--rfr-select-fg:var(--rfr-version-selector-fg,hsl(var(--foreground)))] [--rfr-select-placeholder:var(--rfr-version-selector-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [--rfr-select-border:var(--rfr-version-selector-border,hsl(var(--input)))] [--rfr-select-border-hover:var(--rfr-version-selector-border-hover,hsl(var(--foreground)/0.25))] [--rfr-select-border-invalid:var(--rfr-version-selector-border-invalid,hsl(var(--destructive-text,var(--destructive))))] [--rfr-select-border-width:var(--rfr-version-selector-border-width,max(1px,var(--border-width,1px)))] [--rfr-select-ring:var(--rfr-version-selector-ring,hsl(var(--ring)))] [--rfr-select-radius:var(--rfr-version-selector-radius,calc(var(--radius)-2px))] [--rfr-select-shadow:var(--rfr-version-selector-shadow,var(--shadow-sm))] [--rfr-select-padding-x:var(--rfr-version-selector-padding-x,0.75rem)] [--rfr-select-icon-fg:var(--rfr-version-selector-icon-fg,hsl(var(--muted-foreground)))] [--rfr-select-disabled-opacity:var(--rfr-version-selector-disabled-opacity,var(--disabled-opacity,0.5))] [--rfr-select-height-sm:var(--rfr-version-selector-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] [--rfr-select-font-size-sm:var(--rfr-version-selector-font-size-sm,var(--font-size-xs,0.75rem))] [--rfr-select-height:var(--rfr-version-selector-height,var(--input-height,2.5rem))] [--rfr-select-font-size:var(--rfr-version-selector-font-size,var(--font-size-sm,0.875rem))] [--rfr-select-height-lg:var(--rfr-version-selector-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] [--rfr-select-font-size-lg:var(--rfr-version-selector-font-size-lg,var(--font-size-base,1rem))]'

const defaultSize = `${selectTriggerVariants()} min-w-[8.75rem]`

/**
 * The trigger, no narrower than its size says and as wide as the wrapper once that has a width. `md` is
 * the first name of `default`.
 */
export const versionSelectorVariants = cva({
  base: triggerLook,
  variants: {
    size: {
      sm: `${selectTriggerVariants({ size: 'sm' })} min-w-[6.25rem]`,
      default: defaultSize,
      md: defaultSize,
      lg: `${selectTriggerVariants({ size: 'lg' })} min-w-[11.25rem]`,
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/** Positioning context: the list floats under the trigger. */
export const versionSelectorRootClass = 'relative inline-block max-w-full'

/** The text of the trigger; ends in an ellipsis, and is dimmed while nothing is picked. */
export const versionSelectorValueClass = selectValueClass

/** The chevron at the end of the trigger. */
export const versionSelectorIconClass = `${selectIconClass} ms-auto`

/** The list: a select's, and shorter. */
export const versionSelectorListClass = `${selectContentVariants()} [--list-max-height:15rem]`

/** A row, as in a select. */
export const optionVariants = selectItemVariants

/** The check at the end of a chosen row. Rows that always hold one show it by their `aria-selected`. */
export const versionSelectorCheckClass = selectItemCheckClass

/** The badge of the newest version. In a filled row it takes the row's colour. */
export const latestBadgeVariants = cva({
  base: `${badgeVariants({ variant: 'secondary' })} shrink-0 [--rfr-badge-radius:var(--rfr-version-selector-badge-radius,var(--badge-radius,9999px))] [[role=option]:focus>&]:[--rfr-badge-secondary-fg:var(--rfr-version-selector-badge-fg,currentColor)] [[data-highlighted]>&]:[--rfr-badge-secondary-fg:var(--rfr-version-selector-badge-fg,currentColor)]`,
  variants: {
    variant: {
      default: '[--rfr-badge-secondary-bg:var(--rfr-version-selector-badge-bg,hsl(var(--primary)/0.08))] [--rfr-badge-secondary-fg:var(--rfr-version-selector-badge-fg,hsl(var(--primary-text,var(--primary))))]',
      accent: '[--rfr-badge-secondary-bg:hsl(var(--accent))] [--rfr-badge-secondary-fg:hsl(var(--accent-foreground))]',
    },
  },
  defaultVariants: {
    variant: 'default',
  },
})
