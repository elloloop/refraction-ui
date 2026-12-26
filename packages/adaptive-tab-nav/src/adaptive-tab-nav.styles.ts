import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { navEntryClass, navEntryCurrentClass, navEntryIdleClass, navItemCountVariants, navTokens } from '@refraction-ui/nav-item'

/**
 * Every custom property an adaptive tab nav reads. A brand sets any of them; each falls back to the theme's
 * tokens. The `nav-` ones are those of every navigation entry: see "Navigation" in the quality guide. The
 * count of a tab is the one of a nav item, `--rfr-nav-item-count-*`.
 */
export const adaptiveTabNavTokens: TokenContract = {
  name: 'adaptive-tab-nav',
  tokens: {
    ...navTokens,
    target: { variable: '--rfr-tab-nav-target', fallback: '2.75rem', description: 'Least height of a tab, for the finger' },
    radius: { variable: '--rfr-adaptive-tab-nav-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a tab in a top bar; docked it has those of every navigation entry' },
    'padding-x': { variable: '--rfr-adaptive-tab-nav-padding-x', fallback: '1rem', description: 'Room left and right in a tab of a top bar' },
    gap: { variable: '--rfr-adaptive-tab-nav-gap', fallback: '0.25rem', description: 'Room between tabs' },
    'icon-size': { variable: '--rfr-adaptive-tab-nav-icon-size', fallback: 'var(--rfr-nav-icon-size,1.25rem)', description: 'Size of an icon that has none of its own' },
    'font-size-docked': { variable: '--rfr-adaptive-tab-nav-font-size-docked', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size under the icon, docked' },
    'padding-x-docked': { variable: '--rfr-adaptive-tab-nav-padding-x-docked', fallback: '0.5rem', description: 'Room left and right in the docked bar' },
    'padding-y-docked': { variable: '--rfr-adaptive-tab-nav-padding-y-docked', fallback: '0.375rem', description: 'Room above the tabs of the docked bar; below them it keeps clear of the home indicator' },
    bg: { variable: '--rfr-adaptive-tab-nav-bg', fallback: 'hsl(var(--card))', description: 'Fill of the docked bar' },
    border: { variable: '--rfr-adaptive-tab-nav-border', fallback: 'hsl(var(--border))', description: 'Line above the docked bar' },
    'border-width': { variable: '--rfr-adaptive-tab-nav-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    shadow: { variable: '--rfr-adaptive-tab-nav-shadow', fallback: 'none', description: 'Shadow of the docked bar' },
  },
}

// Where the window decides, every docked class carries this variant; it is ADAPTIVE_TAB_NAV_DOCK_MEDIA_QUERY.
// An arbitrary media variant, unlike `max-md:`, reads the same in Tailwind 3 and 4. The scanner finds a class
// only where it is written out, so what is docked in any window stands beside it without the variant.

/**
 * The nav: a row of pills in the caller's bar; docked, a tab bar fixed to the
 * bottom of the viewport that keeps clear of a phone's home indicator. In a
 * crowded bar it may shrink, and the tabs truncate their labels, rather than
 * widen the page. `docked` is `auto` for the window to decide, below 768px.
 */
export const adaptiveTabNavVariants = cva({
  base: [
    'flex min-w-0 items-center gap-[var(--rfr-adaptive-tab-nav-gap,0.25rem)]',
    '[--rfr-nav-item-surface:var(--rfr-adaptive-tab-nav-bg,hsl(var(--card)))]',
  ].join(' '),
  variants: {
    docked: {
      auto: '[@media(max-width:767px)]:fixed [@media(max-width:767px)]:inset-x-0 [@media(max-width:767px)]:bottom-0 [@media(max-width:767px)]:z-40 [@media(max-width:767px)]:border-t [@media(max-width:767px)]:border-solid [@media(max-width:767px)]:border-t-[length:var(--rfr-adaptive-tab-nav-border-width,max(1px,var(--border-width,1px)))] [@media(max-width:767px)]:border-[color:var(--rfr-adaptive-tab-nav-border,hsl(var(--border)))] [@media(max-width:767px)]:bg-[var(--rfr-adaptive-tab-nav-bg,hsl(var(--card)))] [@media(max-width:767px)]:[box-shadow:var(--rfr-adaptive-tab-nav-shadow,none)] [@media(max-width:767px)]:px-[var(--rfr-adaptive-tab-nav-padding-x-docked,0.5rem)] [@media(max-width:767px)]:pt-[var(--rfr-adaptive-tab-nav-padding-y-docked,0.375rem)] [@media(max-width:767px)]:pb-[max(0.75rem,env(safe-area-inset-bottom))]',
      true: 'fixed inset-x-0 bottom-0 z-40 border-t border-solid border-t-[length:var(--rfr-adaptive-tab-nav-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-adaptive-tab-nav-border,hsl(var(--border)))] bg-[var(--rfr-adaptive-tab-nav-bg,hsl(var(--card)))] [box-shadow:var(--rfr-adaptive-tab-nav-shadow,none)] px-[var(--rfr-adaptive-tab-nav-padding-x-docked,0.5rem)] pt-[var(--rfr-adaptive-tab-nav-padding-y-docked,0.375rem)] pb-[max(0.75rem,env(safe-area-inset-bottom))]',
      false: '',
    },
  },
  defaultVariants: {
    docked: 'auto',
  },
})

/**
 * One tab. Its height never drops below `--rfr-tab-nav-target` (2.75rem, a
 * 44px touch target, unless a surface sets a larger one). Docked, the tabs
 * share the bar's width and stack the icon over the label.
 */
export const adaptiveTabNavItemVariants = cva({
  base: `group inline-flex min-h-[var(--rfr-tab-nav-target,2.75rem)] min-w-0 cursor-pointer items-center justify-center ${navEntryClass}`,
  variants: {
    docked: {
      auto: 'gap-2 rounded-[var(--rfr-adaptive-tab-nav-radius,var(--radius-pill,9999px))] px-[var(--rfr-adaptive-tab-nav-padding-x,1rem)] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5 [@media(max-width:767px)]:flex-1 [@media(max-width:767px)]:flex-col [@media(max-width:767px)]:gap-1 [@media(max-width:767px)]:px-1 [@media(max-width:767px)]:py-1.5 [@media(max-width:767px)]:rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] [@media(max-width:767px)]:text-[length:var(--rfr-adaptive-tab-nav-font-size-docked,var(--font-size-xs,0.75rem))] [@media(max-width:767px)]:leading-4',
      true: 'flex-1 flex-col gap-1 px-1 py-1.5 rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-adaptive-tab-nav-font-size-docked,var(--font-size-xs,0.75rem))] leading-4',
      false: 'gap-2 rounded-[var(--rfr-adaptive-tab-nav-radius,var(--radius-pill,9999px))] px-[var(--rfr-adaptive-tab-nav-padding-x,1rem)] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5',
    },
    active: {
      true: navEntryCurrentClass,
      false: navEntryIdleClass,
    },
  },
  defaultVariants: {
    docked: 'auto',
    active: 'false',
  },
})

/** Around the icon. */
export const adaptiveTabNavIconClass =
  'relative inline-flex shrink-0 [:where(&>svg:not([width]))]:size-[var(--rfr-adaptive-tab-nav-icon-size,var(--rfr-nav-icon-size,1.25rem))]'

/**
 * The count of a tab. A top bar shows it after the name; docked it is on the
 * corner of the icon, or above the name of a tab without one. Both are drawn
 * and the width of the window decides, as for the bar itself.
 */
export const adaptiveTabNavCountVariants = cva({
  variants: {
    placement: {
      inline: navItemCountVariants({ placement: 'inline' }),
      corner: navItemCountVariants({ placement: 'corner' }),
    },
  },
  defaultVariants: {
    placement: 'inline',
  },
})

/** Around a count, so that it shows in its own bar only. */
export const adaptiveTabNavCountSlotVariants = cva({
  variants: {
    placement: { inline: '', corner: '' },
    icon: { true: '', false: '' },
    docked: { auto: '', true: '', false: '' },
  },
  compoundVariants: [
    { placement: 'corner', docked: 'auto', class: 'hidden [@media(max-width:767px)]:contents' },
    { placement: 'corner', docked: 'true', class: 'contents' },
    { placement: 'corner', docked: 'false', class: 'hidden' },
    { placement: 'inline', docked: 'auto', class: 'contents [&>*]:shrink-0' },
    { placement: 'inline', docked: 'auto', icon: 'true', class: '[@media(max-width:767px)]:hidden' },
    { placement: 'inline', docked: 'auto', icon: 'false', class: '[@media(max-width:767px)]:[&>*]:order-first' },
    { placement: 'inline', docked: 'true', icon: 'true', class: 'hidden' },
    { placement: 'inline', docked: 'true', icon: 'false', class: 'contents [&>*]:order-first [&>*]:shrink-0' },
    { placement: 'inline', docked: 'false', class: 'contents [&>*]:shrink-0' },
  ],
  defaultVariants: {
    placement: 'inline',
    icon: 'true',
    docked: 'auto',
  },
})

/**
 * Around the name, which `data-label` repeats: it keeps the width of the
 * heavier text free, so that no tab moves when another becomes current. A long
 * name is cut with an ellipsis.
 */
export const adaptiveTabNavLabelClass =
  'block min-w-0 max-w-full truncate after:invisible after:block after:h-0 after:overflow-hidden after:[font-weight:var(--rfr-nav-font-weight-current,600)] after:content-[attr(data-label)]'
