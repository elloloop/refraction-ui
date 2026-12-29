import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { navEntryClass, navEntryCurrentClass, navEntryIdleClass, navItemCountVariants, navTokens } from '@refraction-ui/nav-item'

// The words below an icon are smaller than in other navigation, and have a size of their own.
const { 'nav-font-size': _, ...tabTokens } = navTokens

/**
 * Every custom property a bottom nav reads. A brand sets any of them; each falls back to the theme's tokens.
 * The `nav-` ones are those of every navigation entry: see "Navigation" in the quality guide.
 * The count of a tab is the one of a nav item, `--rfr-nav-item-count-*`.
 */
export const bottomNavTokens: TokenContract = {
  name: 'bottom-nav',
  tokens: {
    ...tabTokens,
    bg: { variable: '--rfr-bottom-nav-bg', fallback: 'hsl(var(--background))', description: 'Fill of the bar' },
    border: { variable: '--rfr-bottom-nav-border', fallback: 'hsl(var(--border))', description: 'Line between the bar and the page' },
    'border-width': { variable: '--rfr-bottom-nav-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    shadow: { variable: '--rfr-bottom-nav-shadow', fallback: 'none', description: 'Shadow' },
    padding: { variable: '--rfr-bottom-nav-padding', fallback: '0.375rem', description: 'Room around the tabs' },
    gap: { variable: '--rfr-bottom-nav-gap', fallback: '0.25rem', description: 'Room between tabs' },
    'tab-height': { variable: '--rfr-bottom-nav-tab-height', fallback: '3.25rem', description: 'Least height of a tab' },
    'icon-size': { variable: '--rfr-bottom-nav-icon-size', fallback: 'var(--rfr-nav-icon-size,1.25rem)', description: 'Size of an icon that has none of its own' },
    'font-size': { variable: '--rfr-bottom-nav-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
  },
}

/**
 * The bar. It keeps clear of a phone's home indicator. In the phone bar of an
 * AppShell it is that bar: the shell puts it in its place, and shows it where
 * the shell is a phone's. One fixed over the end of the screen is a phone's
 * only; one in its place on the page stands in every window.
 */
export const bottomNavVariants = cva({
  base: '[--rfr-nav-item-surface:var(--rfr-bottom-nav-bg,hsl(var(--background)))] border-solid border-[color:var(--rfr-bottom-nav-border,hsl(var(--border)))] bg-[var(--rfr-bottom-nav-bg,hsl(var(--background)))] [box-shadow:var(--rfr-bottom-nav-shadow,none)] [[data-shell-mobile-nav]_&]:static [[data-shell-mobile-nav]_&]:block [[data-shell-mobile-nav]_&]:w-full [[data-rfr-shell-mobile-nav]_&]:static [[data-rfr-shell-mobile-nav]_&]:block [[data-rfr-shell-mobile-nav]_&]:w-full',
  variants: {
    position: {
      fixed: 'fixed left-0 right-0 z-40 md:hidden',
      static: 'w-full shrink-0',
    },
    // The line and the room for the phone's own edge face the page: above a bar at the end of
    // the screen, below one that is a header.
    isHeader: {
      true: 'border-b-[length:var(--rfr-bottom-nav-border-width,max(1px,var(--border-width,1px)))] pt-[env(safe-area-inset-top)]',
      false: 'border-t-[length:var(--rfr-bottom-nav-border-width,max(1px,var(--border-width,1px)))] pb-[env(safe-area-inset-bottom)]',
    },
  },
  // A bar over the screen stands at its end, or at its start as a header.
  compoundVariants: [
    { position: 'fixed', isHeader: 'false', class: 'bottom-0' },
    { position: 'fixed', isHeader: 'true', class: 'top-0' },
  ],
  defaultVariants: {
    position: 'fixed',
    isHeader: 'false',
  },
})

/** The row of tabs. */
export const bottomNavTabsClass =
  'flex gap-[var(--rfr-bottom-nav-gap,0.25rem)] p-[var(--rfr-bottom-nav-padding,0.375rem)]'

export const bottomNavTabVariants = cva({
  base: `group flex min-h-[var(--rfr-bottom-nav-tab-height,3.25rem)] min-w-0 flex-1 flex-col items-center justify-center gap-1 px-1 rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-bottom-nav-font-size,var(--font-size-xs,0.75rem))] leading-4 ${navEntryClass}`,
  variants: {
    active: {
      true: navEntryCurrentClass,
      false: navEntryIdleClass,
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** Around the icon. */
export const bottomNavIconClass =
  'relative inline-flex h-[var(--rfr-bottom-nav-icon-size,var(--rfr-nav-icon-size,1.25rem))] shrink-0 items-center justify-center text-[length:var(--rfr-bottom-nav-icon-size,var(--rfr-nav-icon-size,1.25rem))] leading-none [:where(&>svg:not([width]))]:size-[var(--rfr-bottom-nav-icon-size,var(--rfr-nav-icon-size,1.25rem))]'

/** The count of a tab: on the corner of its icon, or in the place of one. */
export const bottomNavCountVariants = cva({
  variants: {
    icon: {
      true: navItemCountVariants({ placement: 'corner' }),
      false: navItemCountVariants({ placement: 'inline' }),
    },
  },
  defaultVariants: {
    icon: 'true',
  },
})

/** The name; a long one is cut with an ellipsis and never pushes its neighbours. */
export const bottomNavLabelClass = 'max-w-full truncate'

/** The name of a tab in a bar of icons only: a screen reader still says it. */
export const bottomNavHiddenLabelClass = 'sr-only'
