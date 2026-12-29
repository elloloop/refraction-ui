import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { navEntryClass, navEntryCurrentClass, navEntryIdleClass, navTokens } from '@refraction-ui/nav-item'

/**
 * Every custom property a navbar reads. A brand sets any of them; each falls back to the theme's tokens.
 * The `nav-` ones are those of every navigation entry: see "Navigation" in the quality guide.
 */
export const navbarTokens: TokenContract = {
  name: 'navbar',
  tokens: {
    ...navTokens,
    bg: { variable: '--rfr-navbar-bg', fallback: 'hsl(var(--background))', description: 'Fill; blur and gradient let 20% of what is behind through' },
    border: { variable: '--rfr-navbar-border', fallback: 'hsl(var(--border))', description: 'Line below the bar; none in the transparent variant' },
    'border-width': { variable: '--rfr-navbar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    shadow: { variable: '--rfr-navbar-shadow', fallback: 'none', description: 'Shadow' },
    height: { variable: '--rfr-navbar-height', fallback: '3.5rem', description: 'Height of the bar' },
    width: { variable: '--rfr-navbar-width', fallback: '80rem', description: 'The most its content spreads' },
    'padding-x': { variable: '--rfr-navbar-padding-x', fallback: '1rem', description: 'Room left and right' },
    gap: { variable: '--rfr-navbar-gap', fallback: '1rem', description: 'Least room between logo, links and actions' },
    'link-height': { variable: '--rfr-navbar-link-height', fallback: '2.25rem', description: 'Height of a link' },
    'link-padding-x': { variable: '--rfr-navbar-link-padding-x', fallback: '0.75rem', description: 'Room left and right in a link' },
    'icon-size': { variable: '--rfr-navbar-icon-size', fallback: 'var(--rfr-nav-icon-size,1.25rem)', description: 'Size of an icon that has none of its own' },
    'icon-gap': { variable: '--rfr-navbar-icon-gap', fallback: '0.5rem', description: 'Room between an icon and its label' },
    'link-gap': { variable: '--rfr-navbar-link-gap', fallback: '0.25rem', description: 'Room between links' },
    'menu-bg': { variable: '--rfr-navbar-menu-bg', fallback: 'var(--rfr-navbar-bg,hsl(var(--background)))', description: 'Fill of the menu the links stand in on a phone' },
    'menu-padding': { variable: '--rfr-navbar-menu-padding', fallback: '0.5rem', description: 'Room around the links of that menu' },
    'menu-link-height': { variable: '--rfr-navbar-menu-link-height', fallback: '2.75rem', description: 'Least height of a link in that menu, and the size of the button that opens it' },
    'menu-shadow': { variable: '--rfr-navbar-menu-shadow', fallback: 'var(--shadow-md)', description: 'Shadow of that menu' },
  },
}

export const navbarVariants = cva({
  base: 'sticky top-0 z-40 w-full border-solid border-b-[length:var(--rfr-navbar-border-width,max(1px,var(--border-width,1px)))] [box-shadow:var(--rfr-navbar-shadow,none)]',
  variants: {
    variant: {
      solid: 'border-[color:var(--rfr-navbar-border,hsl(var(--border)))] bg-[var(--rfr-navbar-bg,hsl(var(--background)))]',
      blur: 'border-[color:var(--rfr-navbar-border,hsl(var(--border)))] bg-[color-mix(in_srgb,var(--rfr-navbar-bg,hsl(var(--background)))_80%,transparent)] backdrop-blur-md',
      gradient:
        'border-[color:var(--rfr-navbar-border,hsl(var(--border)))] bg-gradient-to-b from-[var(--rfr-navbar-bg,hsl(var(--background)))] to-[color-mix(in_srgb,var(--rfr-navbar-bg,hsl(var(--background)))_80%,transparent)] backdrop-blur-sm',
      transparent: 'border-transparent bg-transparent',
    },
  },
  defaultVariants: {
    variant: 'blur',
  },
})

const inner =
  'relative mx-auto flex h-[var(--rfr-navbar-height,3.5rem)] max-w-[var(--rfr-navbar-width,80rem)] items-center gap-[var(--rfr-navbar-gap,1rem)] px-[var(--rfr-navbar-padding-x,1rem)]'

/** The row inside the bar. On a phone, what follows the logo stands together at the end. */
export const navbarInnerClass = `${inner} justify-between max-md:justify-end`
export const navbarLogoClass = 'min-w-0 truncate max-md:me-auto'

/** The same two for a bar that is drawn as on a phone in every window. */
export const navbarInnerCompactClass = `${inner} justify-end`
export const navbarLogoCompactClass = 'min-w-0 truncate me-auto'

/**
 * The links. A list at the end of the row reaches out by the room inside its
 * last link, so that the words line up with the edge and not their boxes. The
 * button of the menu, which is there on a phone only, does not count.
 */
export const navbarLinksClass =
  'hidden items-center gap-[var(--rfr-navbar-link-gap,0.25rem)] first:-ms-[var(--rfr-navbar-link-padding-x,0.75rem)] [button:first-child+&]:-ms-[var(--rfr-navbar-link-padding-x,0.75rem)] last:-me-[var(--rfr-navbar-link-padding-x,0.75rem)] md:flex'

/** Added to the links while the menu is open: on a phone they are a panel below the bar, as wide as it is. */
export const navbarLinksOpenClass = [
  'max-md:absolute max-md:inset-x-0 max-md:top-full max-md:flex max-md:max-h-[calc(100dvh-var(--rfr-navbar-height,3.5rem))] max-md:flex-col max-md:items-stretch max-md:overflow-y-auto max-md:p-[var(--rfr-navbar-menu-padding,0.5rem)]',
  'max-md:first:ms-0 max-md:[button:first-child+&]:ms-0 max-md:last:me-0',
  'max-md:border-solid max-md:border-y-[length:var(--rfr-navbar-border-width,max(1px,var(--border-width,1px)))] max-md:border-[color:var(--rfr-navbar-border,hsl(var(--border)))] max-md:bg-[var(--rfr-navbar-menu-bg,var(--rfr-navbar-bg,hsl(var(--background))))] max-md:[box-shadow:var(--rfr-navbar-menu-shadow,var(--shadow-md))]',
  'max-md:[&>li>*]:h-auto max-md:[&>li>*]:min-h-[var(--rfr-navbar-menu-link-height,2.75rem)] max-md:[&>li>*]:w-full max-md:[&>li>*]:whitespace-normal',
].join(' ')

const menuButton = `order-last -me-2.5 inline-flex size-[var(--rfr-navbar-menu-link-height,2.75rem)] shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] ${navEntryClass} ${navEntryIdleClass}`

/** The links of a bar that is drawn as on a phone in every window: the panel below the bar, or nothing while it is closed. */
export const navbarLinksCompactVariants = cva({
  base: [
    'absolute inset-x-0 top-full max-h-[calc(100dvh-var(--rfr-navbar-height,3.5rem))] flex-col items-stretch gap-[var(--rfr-navbar-link-gap,0.25rem)] overflow-y-auto p-[var(--rfr-navbar-menu-padding,0.5rem)]',
    'border-solid border-y-[length:var(--rfr-navbar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-navbar-border,hsl(var(--border)))] bg-[var(--rfr-navbar-menu-bg,var(--rfr-navbar-bg,hsl(var(--background))))] [box-shadow:var(--rfr-navbar-menu-shadow,var(--shadow-md))]',
    '[&>li>*]:h-auto [&>li>*]:min-h-[var(--rfr-navbar-menu-link-height,2.75rem)] [&>li>*]:w-full [&>li>*]:whitespace-normal',
  ].join(' '),
  variants: { open: { true: 'flex', false: 'hidden' } },
  defaultVariants: { open: 'false' },
})

/**
 * The button that opens the menu, on a phone only. It comes before the links,
 * so that the Tab key goes from it into them, and is drawn at the end of the
 * bar with its icon on the edge of the page.
 */
export const navbarMenuButtonClass = `${menuButton} md:hidden`

/** The same button for a bar that is drawn as on a phone in every window. */
export const navbarMenuButtonCompactClass = menuButton

export const navbarActionsClass = 'flex flex-shrink-0 items-center gap-2'

export const navLinkVariants = cva({
  base: `inline-flex h-[var(--rfr-navbar-link-height,2.25rem)] items-center gap-[var(--rfr-navbar-icon-gap,0.5rem)] whitespace-nowrap px-[var(--rfr-navbar-link-padding-x,0.75rem)] rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5 ${navEntryClass}`,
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

/** Around the icon of a link, before its words. */
export const navLinkIconClass =
  'inline-flex shrink-0 items-center justify-center text-[length:var(--rfr-navbar-icon-size,var(--rfr-nav-icon-size,1.25rem))] leading-none [:where(&>svg:not([width]))]:size-[var(--rfr-navbar-icon-size,var(--rfr-nav-icon-size,1.25rem))]'

/**
 * Around the words of a link, which `data-label` repeats: it keeps the width
 * of the heavier text free, so that no link moves when another becomes current.
 */
export const navLinkLabelClass =
  "inline-grid after:invisible after:h-0 after:overflow-hidden after:[font-weight:var(--rfr-nav-font-weight-current,600)] after:content-[attr(data-label)]"
