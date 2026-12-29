import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { inputVariants } from '@refraction-ui/input'
import {
  menuSurfaceClass,
  menuEnterClass,
  menuRowRadiusClass,
  menuRowActiveClass,
  menuRowHoverClass,
  menuRingClass,
  menuEmptyClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property an emoji picker reads for itself. Its surface and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const emojiPickerTokens: TokenContract = {
  name: 'emoji-picker',
  tokens: {
    bg: { variable: '--rfr-menu-bg', fallback: 'hsl(var(--popover))', description: 'Surface' },
    'padding-x': { variable: '--rfr-menu-padding-x', fallback: '0.25rem', description: 'Room between the edge and the emoji, left and right' },
    'padding-y': { variable: '--rfr-menu-padding-y', fallback: '0.25rem', description: 'Room above and below the tabs and below the last emoji' },
    duration: { variable: '--rfr-menu-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to appear and to change category' },
    'icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Magnifier in the search field' },
    'icon-size': { variable: '--rfr-menu-icon-size', fallback: '1rem', description: 'Size of the magnifier' },
    'label-fg': { variable: '--rfr-menu-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Heading of a group' },
    'label-font-size': { variable: '--rfr-menu-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a heading' },
    'label-font-weight': { variable: '--rfr-menu-label-font-weight', fallback: '500', description: 'Weight of a heading' },
    'separator-bg': { variable: '--rfr-menu-separator-bg', fallback: 'hsl(var(--border))', description: 'Line below the tabs' },
    width: { variable: '--rfr-emoji-picker-width', fallback: '20rem', description: 'Width; as many emoji as fit stand in a row' },
    height: { variable: '--rfr-emoji-picker-height', fallback: '22.5rem', description: 'Height, the same for every category and search' },
    'field-height': { variable: '--rfr-emoji-picker-field-height', fallback: 'var(--input-height,2.5rem)', description: 'Height of the search field' },
    'field-bg': { variable: '--rfr-emoji-picker-field-bg', fallback: 'hsl(var(--background))', description: 'Fill of the search field' },
    'field-fg': { variable: '--rfr-emoji-picker-field-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the search field' },
    'field-placeholder': { variable: '--rfr-emoji-picker-field-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder of the search field' },
    'field-border': { variable: '--rfr-emoji-picker-field-border', fallback: 'hsl(var(--input))', description: 'Outline of the search field' },
    'field-border-hover': { variable: '--rfr-emoji-picker-field-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline of the search field under the pointer' },
    'field-border-width': { variable: '--rfr-emoji-picker-field-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of the search field' },
    'field-ring': { variable: '--rfr-emoji-picker-field-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the search field' },
    'field-radius': { variable: '--rfr-emoji-picker-field-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the search field' },
    'field-shadow': { variable: '--rfr-emoji-picker-field-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the search field' },
    'field-padding-x': { variable: '--rfr-emoji-picker-field-padding-x', fallback: '0.75rem', description: 'Room left and right in the search field' },
    'field-font-size': { variable: '--rfr-emoji-picker-field-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the search field' },
    'tab-height': { variable: '--rfr-emoji-picker-tab-height', fallback: '2rem', description: 'Height of a category tab' },
    'tab-size': { variable: '--rfr-emoji-picker-tab-size', fallback: '1.125rem', description: 'Size of the emoji on a tab' },
    'tab-filter': { variable: '--rfr-emoji-picker-tab-filter', fallback: 'grayscale(1) contrast(0.5)', description: 'What quietens the emoji on the tabs that are not current; `none` leaves them in colour' },
    'tab-bg-hover': { variable: '--rfr-emoji-picker-tab-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of a tab under the pointer' },
    'cell-size': { variable: '--rfr-emoji-picker-cell-size', fallback: '2.25rem', description: 'Width and height of what is pressed around an emoji' },
    'emoji-size': { variable: '--rfr-emoji-picker-emoji-size', fallback: '1.375rem', description: 'Size of an emoji' },
    'sticker-size': { variable: '--rfr-emoji-picker-sticker-size', fallback: '4rem', description: 'Least width of a sticker; as many as fit share a row' },
  },
}

/**
 * The surface, the same one every menu has. Its size stays when the category
 * changes or a search finds little, so nothing around it moves. Width and
 * height carry no weight: a class passed to it wins.
 */
export const emojiPickerContainerStyles =
  `flex max-h-[calc(100dvh-1rem)] max-w-[calc(100vw-1rem)] origin-top flex-col overflow-hidden ${menuSurfaceClass} [:where(&)]:h-[var(--rfr-emoji-picker-height,22.5rem)] [:where(&)]:w-[var(--rfr-emoji-picker-width,20rem)] ${menuEnterClass}`

/** Holds the search field and the magnifier laid over it. */
export const emojiPickerSearchRowStyles =
  'relative m-[calc(var(--rfr-menu-padding-x,0.25rem)*2)] shrink-0'

/** The magnifier. */
export const emojiPickerSearchIconStyles =
  'pointer-events-none absolute start-[var(--rfr-emoji-picker-field-padding-x,0.75rem)] top-1/2 size-[var(--rfr-menu-icon-size,1rem)] -translate-y-1/2 text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]'

/** The search field: an Input that leaves room for the magnifier. */
export const emojiPickerSearchStyles = `${inputVariants()} ps-[calc(var(--rfr-emoji-picker-field-padding-x,0.75rem)+var(--rfr-menu-icon-size,1rem)+0.5rem)] [--rfr-input-height:var(--rfr-emoji-picker-field-height,var(--input-height,2.5rem))] [--rfr-input-bg:var(--rfr-emoji-picker-field-bg,hsl(var(--background)))] [--rfr-input-fg:var(--rfr-emoji-picker-field-fg,hsl(var(--foreground)))] [--rfr-input-placeholder:var(--rfr-emoji-picker-field-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [--rfr-input-border:var(--rfr-emoji-picker-field-border,hsl(var(--input)))] [--rfr-input-border-hover:var(--rfr-emoji-picker-field-border-hover,hsl(var(--foreground)/0.25))] [--rfr-input-border-width:var(--rfr-emoji-picker-field-border-width,max(1px,var(--border-width,1px)))] [--rfr-input-ring:var(--rfr-emoji-picker-field-ring,hsl(var(--ring)))] [--rfr-input-radius:var(--rfr-emoji-picker-field-radius,calc(var(--radius)-2px))] [--rfr-input-shadow:var(--rfr-emoji-picker-field-shadow,var(--shadow-sm))] [--rfr-input-padding-x:var(--rfr-emoji-picker-field-padding-x,0.75rem)] [--rfr-input-font-size:var(--rfr-emoji-picker-field-font-size,var(--font-size-sm,0.875rem))] [&::-webkit-search-cancel-button]:hidden`

/** Added to the field while it has a clear button, which the text stops short of. */
export const emojiPickerSearchClearRoomStyles = 'pe-10'

/** The button that empties the search field: a 24px area around a 16px cross. */
export const emojiPickerSearchClearStyles =
  'absolute end-2 top-1/2 flex [&[hidden]]:hidden size-6 -translate-y-1/2 cursor-pointer items-center justify-center rounded-[max(0px,calc(var(--rfr-emoji-picker-field-radius,calc(var(--radius)-2px))-2px))] text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none hover:text-[color:var(--rfr-emoji-picker-field-fg,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-emoji-picker-field-ring,hsl(var(--ring)))] [&_svg]:size-4'

/** The row of category tabs, closed by a line. */
export const emojiPickerCategoryBarStyles =
  'flex shrink-0 border-b border-solid border-[color:var(--rfr-menu-separator-bg,hsl(var(--border)))] px-[var(--rfr-menu-padding-x,0.25rem)] pb-[var(--rfr-menu-padding-y,0.25rem)]'

/**
 * A category tab. Only the current one, or the one under the pointer, is in
 * full colour, so that the row does not compete with the emoji below it.
 */
export const emojiPickerCategoryTabVariants = cva({
  base: `flex h-[var(--rfr-emoji-picker-tab-height,2rem)] min-w-0 flex-1 cursor-pointer items-center justify-center ${menuRowRadiusClass} text-[length:var(--rfr-emoji-picker-tab-size,1.125rem)] leading-none transition-[background-color] duration-[var(--rfr-menu-duration,var(--transition-duration,150ms))] motion-reduce:transition-none ${menuRingClass}`,
  variants: {
    state: {
      active:
        menuRowActiveClass,
      inactive:
        'hover:bg-[var(--rfr-emoji-picker-tab-bg-hover,hsl(var(--muted)))] [&:not(:hover,:focus-visible)>*]:[filter:var(--rfr-emoji-picker-tab-filter,grayscale(1)_contrast(0.5))]',
    },
  },
  defaultVariants: {
    state: 'inactive',
  },
})

/**
 * What is below the tabs: the one part that scrolls. It fades in when the
 * category changes. What the arrow keys reach stops below the heading that
 * stays in view.
 */
export const emojiPickerPanelStyles =
  'min-h-0 flex-1 overflow-y-auto overflow-x-hidden overscroll-contain scroll-pt-7 pb-[var(--rfr-menu-padding-y,0.25rem)] motion-safe:animate-fade-in motion-safe:[animation-duration:var(--rfr-menu-duration,var(--transition-duration,150ms))]! motion-reduce:animate-none'

/** The heading of a group. It stays in view while its emoji scroll below it. */
export const emojiPickerSectionLabelStyles =
  'sticky top-0 z-10 bg-[var(--rfr-menu-bg,hsl(var(--popover)))] px-[calc(var(--rfr-menu-padding-x,0.25rem)+0.5rem)] py-1.5 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-menu-label-font-weight,500)]'

/** As many emoji in a row as the width has room for. */
export const emojiPickerGridStyles =
  'grid grid-cols-[repeat(auto-fill,var(--rfr-emoji-picker-cell-size,2.25rem))] justify-between px-[var(--rfr-menu-padding-x,0.25rem)]'

/** One emoji. The fill stays inside the grid; only the emoji on it grows. */
export const emojiPickerEmojiButtonStyles =
  `flex size-[var(--rfr-emoji-picker-cell-size,2.25rem)] cursor-pointer items-center justify-center ${menuRowRadiusClass} text-[length:var(--rfr-emoji-picker-emoji-size,1.375rem)] leading-none ${menuRowHoverClass} ${menuRingClass} motion-safe:[&>*]:[transition:scale_var(--rfr-menu-duration,var(--transition-duration,150ms))_ease-out] motion-safe:hover:[&>*]:[scale:1.15] motion-safe:active:[&>*]:[scale:0.95]`

/** The stickers of one set. */
export const emojiPickerStickerGridStyles =
  'grid grid-cols-[repeat(auto-fill,minmax(var(--rfr-emoji-picker-sticker-size,4rem),1fr))] gap-1 px-[var(--rfr-menu-padding-x,0.25rem)]'

/** One sticker. */
export const emojiPickerStickerButtonStyles =
  `flex aspect-square cursor-pointer items-center justify-center ${menuRowRadiusClass} p-2 ${menuRowHoverClass} ${menuRingClass} motion-safe:[&>*]:[transition:scale_var(--rfr-menu-duration,var(--transition-duration,150ms))_ease-out] motion-safe:hover:[&>*]:[scale:1.05] motion-safe:active:[&>*]:[scale:0.95]`

/** The one line shown when there is nothing to pick from. */
export const emojiPickerEmptyStyles =
  `${menuEmptyClass} text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))]`
