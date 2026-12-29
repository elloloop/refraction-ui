import { badgeVariants } from '@refraction-ui/badge'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * What every navigation entry reads, so that a brand sets it once: navbar, sidebar, mobile nav, bottom nav
 * and adaptive tab nav read the same. See "Navigation" in the quality guide.
 */
export const navTokens = {
  'nav-fg': { variable: '--rfr-nav-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icon at rest' },
  'nav-fg-hover': { variable: '--rfr-nav-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text and icon under the pointer' },
  'nav-fg-current': { variable: '--rfr-nav-fg-current', fallback: 'hsl(var(--accent-foreground))', description: 'Text and icon of the current entry' },
  'nav-bg-hover': { variable: '--rfr-nav-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill under the pointer' },
  'nav-bg-active': { variable: '--rfr-nav-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Fill while pressed' },
  'nav-bg-current': { variable: '--rfr-nav-bg-current', fallback: 'hsl(var(--accent))', description: 'Fill of the current entry' },
  'nav-ring': { variable: '--rfr-nav-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
  'nav-ring-width': { variable: '--rfr-nav-ring-width', fallback: '2px', description: 'Width of that ring; 0px takes it away' },
  'nav-radius': { variable: '--rfr-nav-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
  'nav-font-size': { variable: '--rfr-nav-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
  'nav-font-weight': { variable: '--rfr-nav-font-weight', fallback: '500', description: 'Text weight, as a number' },
  'nav-font-weight-current': { variable: '--rfr-nav-font-weight-current', fallback: '600', description: 'Text weight of the current entry' },
  'nav-icon-size': { variable: '--rfr-nav-icon-size', fallback: '1.25rem', description: 'Size of an icon that has none of its own, in every navigation that sets none' },
  'nav-duration': { variable: '--rfr-nav-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
} satisfies TokenContract['tokens']

/** Every custom property a nav item reads. A brand sets any of them; each falls back to the theme's tokens. */
export const navItemTokens: TokenContract = {
  name: 'nav-item',
  tokens: {
    ...navTokens,
    height: { variable: '--rfr-nav-item-height', fallback: '2.75rem', description: 'Least height; also the side of a collapsed item' },
    'padding-x': { variable: '--rfr-nav-item-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    gap: { variable: '--rfr-nav-item-gap', fallback: '0.75rem', description: 'Room between icon, label and count' },
    'icon-size': { variable: '--rfr-nav-item-icon-size', fallback: 'var(--rfr-nav-icon-size,1.25rem)', description: 'Size of the icon' },
    indicator: { variable: '--rfr-nav-item-indicator', fallback: 'hsl(var(--primary))', description: 'Colour of the bar on the current item' },
    'indicator-width': { variable: '--rfr-nav-item-indicator-width', fallback: '0.25rem', description: 'Width of that bar; 0px takes it away' },
    'count-bg': { variable: '--rfr-nav-item-count-bg', fallback: 'var(--rfr-badge-bg,hsl(var(--primary)))', description: 'Fill of the count' },
    'count-fg': { variable: '--rfr-nav-item-count-fg', fallback: 'var(--rfr-badge-fg,hsl(var(--primary-foreground)))', description: 'Text of the count' },
    'count-radius': { variable: '--rfr-nav-item-count-radius', fallback: 'var(--rfr-badge-radius,var(--badge-radius,9999px))', description: 'Corners of the count' },
    surface: { variable: '--rfr-nav-item-surface', fallback: 'hsl(var(--background))', description: 'What a collapsed item lies on: the edge that keeps its count apart from the icon' },
    'disabled-opacity': { variable: '--rfr-nav-item-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of an item that cannot be pressed' },
  },
}

/** What a navigation entry has in every place: no underline, its change of colour and its focus ring, which lies inside. */
export const navEntryClass =
  'no-underline transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--ring)))] focus-visible:[outline-offset:calc(var(--rfr-nav-ring-width,2px)*-1)]'

/** The entry of the page the reader is on. */
export const navEntryCurrentClass =
  'bg-[var(--rfr-nav-bg-current,hsl(var(--accent)))] text-[color:var(--rfr-nav-fg-current,hsl(var(--accent-foreground)))] [font-weight:var(--rfr-nav-font-weight-current,600)]'

/** Every other entry, at rest, under the pointer and while pressed. */
export const navEntryIdleClass =
  'text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-nav-font-weight,500)] hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-nav-fg-hover,hsl(var(--foreground)))] active:bg-[var(--rfr-nav-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]'

/**
 * The interactive row (button or link). Every presentation keeps at least a
 * 44 px target; the collapsed rail item is a square. Selection is shown by
 * background, weight and the indicator bar, never by colour alone, and
 * `aria-current` carries it to assistive tech.
 */
export const navItemVariants = cva({
  base: [
    'group relative flex cursor-pointer items-center rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5',
    navEntryClass,
    // A button centres its words; the label takes its side from here.
    'text-start',
    'disabled:cursor-not-allowed disabled:opacity-[var(--rfr-nav-item-disabled-opacity,var(--disabled-opacity,0.5))]',
  ].join(' '),
  variants: {
    selected: {
      true: navEntryCurrentClass,
      // A turned-off item does not answer the pointer.
      false: `${navEntryIdleClass} disabled:hover:bg-transparent disabled:hover:text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))] disabled:active:bg-transparent`,
    },
    collapsed: {
      true: 'size-[var(--rfr-nav-item-height,2.75rem)] shrink-0 justify-center',
      false:
        'min-h-[var(--rfr-nav-item-height,2.75rem)] w-full gap-[var(--rfr-nav-item-gap,0.75rem)] px-[var(--rfr-nav-item-padding-x,0.75rem)] py-2',
    },
  },
  defaultVariants: {
    selected: 'false',
    collapsed: 'false',
  },
})

/** Leading bar on the selected item: a shape cue alongside the colour change. */
export const navItemIndicatorClass =
  'pointer-events-none absolute inset-y-2 start-0 w-[var(--rfr-nav-item-indicator-width,0.25rem)] rounded-full bg-[var(--rfr-nav-item-indicator,hsl(var(--primary)))]'

/** Icon box; positions the corner badge and dot when collapsed. */
export const navItemIconClass =
  'relative inline-flex size-[var(--rfr-nav-item-icon-size,var(--rfr-nav-icon-size,1.25rem))] shrink-0 items-center justify-center'

/** Around the icon itself: an SVG without a size of its own fills the box. */
export const navItemGlyphClass =
  'inline-flex items-center justify-center [&>svg]:size-[var(--rfr-nav-item-icon-size,var(--rfr-nav-icon-size,1.25rem))] [&>svg]:shrink-0'

/**
 * Visible label (expanded only). It reads in the direction of its own words, so
 * that a long one is cut at its end, and lines up with the start of the row.
 */
// Chrome and Safari know the value only by its prefixed name.
export const navItemLabelClass =
  'min-w-0 flex-1 truncate [text-align:match-parent] [&]:[text-align:-webkit-match-parent]'

/** Trailing cluster (count + live dot) in the expanded row. */
export const navItemTrailingClass = 'ms-auto inline-flex shrink-0 items-center gap-2'

/**
 * The edge, in the colour behind it, that sets what lies on the icon's corner
 * apart from the icon. `[&]` puts it after the shadow a Badge brings along.
 */
const cornerEdge = [
  '[&]:[box-shadow:0_0_0_2px_var(--rfr-nav-item-surface,hsl(var(--background)))] [&]:transition-[box-shadow] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  'group-data-[state=inactive]:group-hover:[box-shadow:0_0_0_2px_var(--rfr-nav-bg-hover,hsl(var(--muted)))]',
  'group-data-[state=active]:[box-shadow:0_0_0_2px_var(--rfr-nav-bg-current,hsl(var(--accent)))]',
].join(' ')

/**
 * The count: a Badge at the row's end or, smaller, on the icon's corner. Where a
 * brand gives it no look of its own it has the one of every other badge.
 */
export const navItemCountVariants = cva({
  base: [
    badgeVariants(),
    'justify-center tabular-nums [--rfr-badge-font-weight:600] [--rfr-badge-padding-y:0px]',
    '[&]:rounded-[var(--rfr-nav-item-count-radius,var(--rfr-badge-radius,var(--badge-radius,9999px)))]',
    '[&]:bg-[var(--rfr-nav-item-count-bg,var(--rfr-badge-bg,hsl(var(--primary))))]',
    '[&]:text-[color:var(--rfr-nav-item-count-fg,var(--rfr-badge-fg,hsl(var(--primary-foreground))))]',
  ].join(' '),
  variants: {
    placement: {
      inline: 'h-5 min-w-5 [--rfr-badge-padding-x:0.3125rem]',
      corner: [
        'absolute -top-2 start-2.5 h-4 min-w-4 [--rfr-badge-padding-x:0.1875rem]',
        '[--rfr-badge-font-size:calc(var(--font-size-xs,0.75rem)-0.0625rem)]',
        cornerEdge,
      ].join(' '),
    },
  },
  defaultVariants: {
    placement: 'inline',
  },
})

/** Live-dot slot: inline at the row end, or pinned to the icon's lower corner. */
export const navItemLiveDotVariants = cva({
  base: 'inline-flex items-center justify-center',
  variants: {
    placement: {
      inline: '',
      corner: `absolute -bottom-1 -end-1 rounded-full ${cornerEdge}`,
    },
  },
  defaultVariants: {
    placement: 'inline',
  },
})

/**
 * The tooltip trigger wrapper, rendered in both presentations so toggling
 * `collapsed` never remounts the item (which would drop keyboard focus).
 * Collapsed, it is the measured box the tooltip is placed beside; expanded,
 * `contents` removes its box so the full-width row's layout is unchanged.
 */
export const navItemTooltipTriggerVariants = cva({
  variants: {
    collapsed: {
      true: 'inline-flex',
      false: 'contents',
    },
  },
  defaultVariants: {
    collapsed: 'false',
  },
})
