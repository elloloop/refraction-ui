import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuSurfaceClass,
  menuPaddingClass,
  menuEnterClass,
  menuRowRadiusClass,
  menuRowHoverClass,
  menuRowHighlightedClass,
  menuMatchClass,
  menuLabelClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a search bar reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const searchBarTokens: TokenContract = {
  name: 'search-bar',
  tokens: {
    bg: { variable: '--rfr-search-bar-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-search-bar-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-search-bar-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-search-bar-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-readonly': { variable: '--rfr-search-bar-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    icon: { variable: '--rfr-search-bar-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Magnifier, spinner and clear button' },
    'icon-hover': { variable: '--rfr-search-bar-icon-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Clear button under the pointer' },
    border: { variable: '--rfr-search-bar-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-search-bar-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-width': { variable: '--rfr-search-bar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-search-bar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-search-bar-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-search-bar-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-search-bar-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'disabled-opacity': { variable: '--rfr-search-bar-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-search-bar-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-search-bar-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-search-bar-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-search-bar-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-search-bar-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-search-bar-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
    'menu-item-height': { variable: '--rfr-menu-item-height', fallback: '2rem', description: 'Least height of a result' },
    'menu-item-padding-x': { variable: '--rfr-menu-item-padding-x', fallback: '0.5rem', description: 'Room left and right in a result' },
    'menu-item-padding-y': { variable: '--rfr-menu-item-padding-y', fallback: '0.25rem', description: 'Room above and below in a result' },
    'menu-item-gap': { variable: '--rfr-menu-item-gap', fallback: '0.5rem', description: 'Room between icon and text' },
    'menu-item-font-size': { variable: '--rfr-menu-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a result' },
  },
}

const barHeight = 'h-[var(--rfr-search-bar-height,var(--input-height,2.5rem))] text-[length:var(--rfr-search-bar-font-size,var(--font-size-sm,0.875rem))]'

/**
 * The frame. The ring lies over its outline while the input in it has the focus. The results in it
 * have its text size: it hands them that of a small and of a large bar in `--search-results-size`.
 */
export const searchBarVariants = cva({
  base: 'relative flex w-full items-center gap-2 rounded-[var(--rfr-search-bar-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-search-bar-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-search-bar-border,hsl(var(--input)))] bg-[var(--rfr-search-bar-bg,hsl(var(--background)))] px-[var(--rfr-search-bar-padding-x,0.75rem)] text-[color:var(--rfr-search-bar-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-search-bar-shadow,var(--shadow-sm))] transition-[background-color,border-color] motion-reduce:transition-none data-[readonly]:bg-[var(--rfr-search-bar-bg-readonly,hsl(var(--muted)))] data-[readonly]:[box-shadow:none] [&:not([data-readonly]):has(>input:enabled):hover]:border-[color:var(--rfr-search-bar-border-hover,hsl(var(--foreground)/0.25))] [outline-offset:-1px] [&:has(>input:focus-visible)]:[outline:2px_solid_var(--rfr-search-bar-ring,hsl(var(--ring)))] [&:has(>input:disabled)]:cursor-not-allowed [&:has(>input:disabled)]:opacity-[var(--rfr-search-bar-disabled-opacity,var(--disabled-opacity,0.5))]',
  variants: {
    size: {
      sm: 'h-[var(--rfr-search-bar-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] text-[length:var(--rfr-search-bar-font-size-sm,var(--font-size-xs,0.75rem))] [--search-results-size:var(--rfr-search-bar-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: barHeight,
      /** The same as `default`, which the other fields say. */
      md: barHeight,
      lg: 'h-[var(--rfr-search-bar-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] text-[length:var(--rfr-search-bar-font-size-lg,var(--font-size-base,1rem))] [--search-results-size:var(--rfr-search-bar-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/** The magnifier, and the spinner in the clear button's place. */
export const searchBarIconVariants = cva({
  base: 'pointer-events-none flex size-4 shrink-0 items-center justify-center text-[color:var(--rfr-search-bar-icon-fg,hsl(var(--muted-foreground)))] [&_svg]:size-4',
})

/** The input: as high as the bar, so a press anywhere on it lands in the text. */
export const searchBarInputVariants = cva({
  // A browser's own clear button for `type="search"` would be a second one beside ours.
  base: `min-w-0 flex-1 self-stretch text-ellipsis bg-transparent outline-none placeholder:text-[color:var(--rfr-search-bar-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] disabled:cursor-not-allowed data-[readonly]:placeholder:text-[color:var(--rfr-search-bar-placeholder-readonly,hsl(var(--muted-foreground)))] [&::-webkit-search-cancel-button]:hidden ${touchTextClass}`,
})

/** The clear button: a 24px area around a 16px cross that keeps in line with the bar's padding. */
export const searchBarClearVariants = cva({
  base: '-mx-1 flex size-6 shrink-0 items-center justify-center rounded-[max(0px,calc(var(--rfr-search-bar-radius,calc(var(--radius)-2px))-2px))] text-[color:var(--rfr-search-bar-icon-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none hover:text-[color:var(--rfr-search-bar-icon-fg-hover,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-search-bar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] [&_svg]:size-4',
})

const resultsText = 'text-[length:var(--search-results-size,var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem)))]'

/** The results: a menu as wide as the bar, 4px below it. Without a row it does not show. */
export const searchResultVariants = cva({
  base: `absolute inset-x-[calc(var(--rfr-search-bar-border-width,max(1px,var(--border-width,1px)))*-1)] top-[calc(100%+var(--rfr-search-bar-border-width,max(1px,var(--border-width,1px)))+0.25rem)] z-50 max-h-80 overflow-y-auto overflow-x-hidden ${menuSurfaceClass} ${menuPaddingClass} empty:hidden ${menuEnterClass}`,
  variants: {
    size: {
      sm: 'text-[length:var(--rfr-search-bar-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: resultsText,
      md: resultsText,
      lg: 'text-[length:var(--rfr-search-bar-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/** One result. */
export const searchResultItemVariants = cva({
  base: `flex min-h-[var(--rfr-menu-item-height,2rem)] cursor-pointer select-none items-center gap-[var(--rfr-menu-item-gap,0.5rem)] ${menuRowRadiusClass} px-[var(--rfr-menu-item-padding-x,0.5rem)] py-[var(--rfr-menu-item-padding-y,0.25rem)] leading-5 ${menuRowHoverClass} ${menuRowHighlightedClass} [&_svg]:shrink-0 ${menuMatchClass}`,
})

/** The line above the recent searches that says what they are. */
export const searchBarRecentLabelClass = menuLabelClass
