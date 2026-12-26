import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { navEntryClass, navEntryCurrentClass, navEntryIdleClass, navTokens } from '@refraction-ui/nav-item'

/**
 * Every custom property a mobile nav reads. A brand sets any of them; each falls back to the theme's tokens.
 * The `nav-` ones are those of every navigation entry: see "Navigation" in the quality guide.
 */
export const mobileNavTokens: TokenContract = {
  name: 'mobile-nav',
  tokens: {
    ...navTokens,
    bg: { variable: '--rfr-mobile-nav-bg', fallback: 'hsl(var(--background))', description: 'Fill of the panel' },
    fg: { variable: '--rfr-mobile-nav-fg', fallback: 'hsl(var(--foreground))', description: 'The button that opens it, and what is not a link in the panel' },
    border: { variable: '--rfr-mobile-nav-border', fallback: 'hsl(var(--border))', description: 'Line below the panel' },
    'border-width': { variable: '--rfr-mobile-nav-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    padding: { variable: '--rfr-mobile-nav-padding', fallback: '0.5rem', description: 'Room around the links' },
    duration: { variable: '--rfr-mobile-nav-duration', fallback: 'var(--transition-duration,200ms)', description: 'Time the panel takes to open and to close' },
    'link-height': { variable: '--rfr-mobile-nav-link-height', fallback: '2.75rem', description: 'Least height of a link' },
    'link-padding-x': { variable: '--rfr-mobile-nav-link-padding-x', fallback: '0.75rem', description: 'Room left and right in a link' },
    'link-gap': { variable: '--rfr-mobile-nav-link-gap', fallback: '0.75rem', description: 'Room between the icon and the text of a link' },
    'trigger-size': { variable: '--rfr-mobile-nav-trigger-size', fallback: '2.75rem', description: 'Least width and height of the button that opens it' },
    'trigger-radius': { variable: '--rfr-mobile-nav-trigger-radius', fallback: 'var(--button-radius,var(--radius))', description: 'Corners of that button' },
    'trigger-bg-hover': { variable: '--rfr-mobile-nav-trigger-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of that button under the pointer' },
    'trigger-fg-hover': { variable: '--rfr-mobile-nav-trigger-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Its icon under the pointer' },
  },
}

export const mobileNavVariants = cva({
  base: 'relative',
  variants: {},
})

/**
 * The panel. Closed, it is not displayed: it takes no room and none of its
 * links can be reached. A browser that cannot animate to the height of the
 * content opens it at once.
 */
export const mobileNavContentVariants = cva({
  base: 'w-full overflow-hidden border-solid border-[color:var(--rfr-mobile-nav-border,hsl(var(--border)))] border-b-[length:var(--rfr-mobile-nav-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-mobile-nav-bg,hsl(var(--background)))] text-[color:var(--rfr-mobile-nav-fg,hsl(var(--foreground)))] [:where(&)]:p-[var(--rfr-mobile-nav-padding,0.5rem)] [interpolate-size:allow-keywords] transition-[height,padding,opacity,display] [transition-behavior:allow-discrete] duration-[var(--rfr-mobile-nav-duration,var(--transition-duration,200ms))] ease-out motion-reduce:transition-none',
  variants: {
    state: {
      open: 'h-auto opacity-100 starting:h-0 starting:opacity-0',
      closed: 'pointer-events-none hidden h-0 opacity-0',
    },
  },
  defaultVariants: {
    state: 'closed',
  },
})

export const mobileNavTriggerVariants = cva({
  base: 'inline-flex min-h-[var(--rfr-mobile-nav-trigger-size,2.75rem)] min-w-[var(--rfr-mobile-nav-trigger-size,2.75rem)] cursor-pointer items-center justify-center rounded-[var(--rfr-mobile-nav-trigger-radius,var(--button-radius,var(--radius)))] px-2 text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-mobile-nav-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-nav-font-weight,500)] transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] hover:bg-[var(--rfr-mobile-nav-trigger-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-mobile-nav-trigger-fg-hover,hsl(var(--accent-foreground)))] motion-reduce:transition-none focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--ring)))] focus-visible:[outline-offset:calc(var(--rfr-nav-ring-width,2px)*-1)]',
  variants: {},
})

export const mobileNavLinkVariants = cva({
  base: `flex min-h-[var(--rfr-mobile-nav-link-height,2.75rem)] w-full items-center gap-[var(--rfr-mobile-nav-link-gap,0.75rem)] px-[var(--rfr-mobile-nav-link-padding-x,0.75rem)] py-2 rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5 [&>svg]:shrink-0 [:where(&>svg:not([width]))]:size-[var(--rfr-nav-icon-size,1.25rem)] ${navEntryClass}`,
  variants: {
    current: {
      true: navEntryCurrentClass,
      false: navEntryIdleClass,
    },
  },
  defaultVariants: {
    current: 'false',
  },
})
