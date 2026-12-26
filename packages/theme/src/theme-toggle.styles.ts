import { buttonVariants } from '@refraction-ui/button'
import { iconButtonVariants } from '@refraction-ui/icon-button'
import { segmentedControlItemVariants, segmentedControlVariants } from '@refraction-ui/segmented-control'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuPanelClass,
  menuPaddingClass,
  menuRowClass,
  menuRowFocusClass,
  menuRingClass,
  menuIconClass,
} from '@refraction-ui/dropdown-menu'

/**
 * What only a theme toggle reads. The rest of its look is that of its relatives,
 * so it follows them: the segments read `--rfr-segmented-control-*`, the button
 * `--rfr-icon-button-*` and `--rfr-button-ghost-*`, its menu `--rfr-menu-*`. Set
 * on the toggle's own element, any of those changes the toggle alone.
 */
export const themeToggleTokens: TokenContract = {
  name: 'theme-toggle',
  tokens: {
    'item-width': { variable: '--rfr-theme-toggle-item-width', fallback: '2rem', description: 'Width of a segment' },
    'icon-size': { variable: '--rfr-theme-toggle-icon-size', fallback: '1rem', description: 'Sun, moon and screen, in the segments and on the button' },
  },
}

/** The track of the `segmented` look (`role="radiogroup"`). */
export const themeToggleGroupClass = segmentedControlVariants()

/** An icon of the toggle: the same size in a segment and on the button. */
const iconClass = '[&_svg]:size-[var(--rfr-theme-toggle-icon-size,1rem)]'

/** A segment (`role="radio"`): one that holds an icon alone, so it has a width in place of room left and right. */
export const themeToggleItemVariants = cva({
  base: `w-[var(--rfr-theme-toggle-item-width,2rem)] [--rfr-segmented-control-item-padding-x:0px] ${iconClass}`,
  variants: {
    checked: {
      true: segmentedControlItemVariants({ state: 'checked' }),
      false: segmentedControlItemVariants({ state: 'unchecked' }),
    },
  },
  defaultVariants: {
    checked: 'false',
  },
})

/** Holds the button of the `dropdown` look and its menu, which is placed against it. */
export const themeToggleRootClass = 'relative inline-flex'

/** The button; it keeps the look it has under the pointer while its menu is open. */
export const themeToggleTriggerClass = `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} ${iconButtonVariants({ size: 'sm' })} ${iconClass} aria-expanded:bg-[var(--rfr-button-ghost-bg-hover,hsl(var(--accent)))] aria-expanded:text-[color:var(--rfr-button-ghost-fg-hover,hsl(var(--accent-foreground)))]`

/** The menu (`role="menu"`). `openThemeMenu` says where it goes. */
export const themeToggleMenuClass =
  `absolute left-0 top-full ${menuPanelClass} w-max overflow-y-auto overflow-x-hidden ${menuPaddingClass}`

/** A row of the menu (`role="menuitemradio"`); the one that has the focus is filled. */
export const themeToggleMenuItemClass =
  `${menuRowClass} cursor-default text-left outline-none ${menuRowFocusClass} ${menuRingClass} ${menuIconClass} [:where(&:not(:focus)_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]`

/** The mark at the end of the chosen row. It keeps its room in the others, so the menu is as wide for each. */
export const themeToggleCheckClass = 'invisible ms-auto text-current [[aria-checked=true]>&]:visible'
