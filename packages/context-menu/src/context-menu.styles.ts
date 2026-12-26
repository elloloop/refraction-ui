import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuContentVariants,
  menuItemVariants,
  menuLabelClass,
  menuSeparatorClass,
  menuShortcutClass,
  menuTokens,
} from '@refraction-ui/dropdown-menu'

/** The shared menu's properties, and the few that only a context menu has. */
export const contextMenuTokens: TokenContract = {
  name: 'context-menu',
  tokens: {
    ...menuTokens.tokens,
    'destructive-fg': { variable: '--rfr-context-menu-destructive-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Text and icon of a destructive row' },
    'destructive-bg-active': { variable: '--rfr-context-menu-destructive-bg-active', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill of a destructive row under the pointer or the keyboard' },
    'indicator-fg': { variable: '--rfr-context-menu-indicator-fg', fallback: 'currentColor', description: 'Check and dot of a chosen row' },
  },
}

/** Menu surface (root and submenus), the same one DropdownMenu draws. */
export const contextMenuContentVariants = cva({ base: menuContentVariants() })

/** Text starts where it does in a row with an icon. */
const INSET =
  'pl-[calc(var(--rfr-menu-item-padding-x,0.5rem)_+_var(--rfr-menu-icon-size,1rem)_+_var(--rfr-menu-item-gap,0.5rem))]'

/**
 * A menu row (action, checkbox, radio or sub-trigger). Reuses DropdownMenu's
 * item base. The destructive tone's focus colours are scoped to
 * `data-[variant=destructive]` so they out-rank the base `focus:` colours
 * regardless of stylesheet order (`cn` does not merge conflicting utilities).
 */
export const contextMenuItemVariants = cva({
  base: menuItemVariants(),
  variants: {
    variant: {
      default: '',
      destructive:
        'text-[color:var(--rfr-context-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] data-[variant=destructive]:focus:bg-[var(--rfr-context-menu-destructive-bg-active,hsl(var(--destructive-text,var(--destructive))/0.08))] data-[variant=destructive]:focus:text-[color:var(--rfr-context-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] data-[variant=destructive]:data-[highlighted]:bg-[var(--rfr-context-menu-destructive-bg-active,hsl(var(--destructive-text,var(--destructive))/0.08))] data-[variant=destructive]:data-[highlighted]:text-[color:var(--rfr-context-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
    inset: {
      true: INSET,
      false: '',
    },
  },
  defaultVariants: {
    variant: 'default',
    inset: 'false',
  },
})

/** Extra classes for a sub-trigger: keeps the row highlighted while its submenu is open. */
export const contextMenuSubTriggerClass =
  'data-[state=open]:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] data-[state=open]:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'

/** The check / dot slot of a checkbox or radio row. */
export const contextMenuIndicatorClass =
  'pointer-events-none absolute left-[var(--rfr-menu-item-padding-x,0.5rem)] flex size-[var(--rfr-menu-icon-size,1rem)] items-center justify-center text-[color:var(--rfr-context-menu-indicator-fg,currentColor)] [&>svg]:text-current'

/** Chevron shown at the end of a sub-trigger. */
export const contextMenuSubChevronClass = 'ml-auto shrink-0'

/** Keyboard shortcut hint at the end of a row. */
export const contextMenuShortcutClass = menuShortcutClass

/** Divider between groups of rows (matches DropdownMenu's separator). */
export const contextMenuSeparatorClass = menuSeparatorClass

/** Non-interactive group heading. */
export const contextMenuLabelVariants = cva({
  base: menuLabelClass,
  variants: {
    inset: {
      true: INSET,
      false: '',
    },
  },
  defaultVariants: {
    inset: 'false',
  },
})

/**
 * The trigger area. Suppresses the iOS long-press callout so the custom menu
 * replaces it, without blocking text selection.
 */
export const contextMenuTriggerClass = '[-webkit-touch-callout:none]'
