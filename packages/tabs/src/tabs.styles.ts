import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the tabs read. A brand sets any of them; each falls back to the theme's tokens. */
export const tabsTokens: TokenContract = {
  name: 'tabs',
  tokens: {
    bg: { variable: '--rfr-tabs-bg', fallback: 'hsl(var(--muted))', description: 'Track' },
    radius: { variable: '--rfr-tabs-radius', fallback: 'var(--radius)', description: 'Corners of the track' },
    'padding-x': { variable: '--rfr-tabs-padding-x', fallback: '0.25rem', description: 'Room left and right inside the track' },
    'padding-y': { variable: '--rfr-tabs-padding-y', fallback: '0.25rem', description: 'Room above and below inside the track' },
    gap: { variable: '--rfr-tabs-gap', fallback: '0.25rem', description: 'Room between tabs' },
    shadow: { variable: '--rfr-tabs-shadow', fallback: 'none', description: 'Shadow of the track. An inset one draws a line, as for underlined tabs' },
    'trigger-radius': { variable: '--rfr-tabs-trigger-radius', fallback: 'max(calc(var(--rfr-tabs-radius,var(--radius)) - 0.25rem),calc(var(--rfr-tabs-radius,var(--radius)) / 2))', description: "Corners of a tab. They share a centre with the track's, and stay at least half as round" },
    'trigger-height': { variable: '--rfr-tabs-trigger-height', fallback: '2rem', description: 'Height of a tab' },
    'trigger-padding-x': { variable: '--rfr-tabs-trigger-padding-x', fallback: '0.75rem', description: 'Room left and right in a tab' },
    'trigger-gap': { variable: '--rfr-tabs-trigger-gap', fallback: '0.375rem', description: 'Room between icon and text' },
    'trigger-font-size': { variable: '--rfr-tabs-trigger-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'trigger-font-weight': { variable: '--rfr-tabs-trigger-font-weight', fallback: '500', description: 'Weight of the text' },
    'trigger-fg': { variable: '--rfr-tabs-trigger-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icon of a tab' },
    'trigger-fg-hover': { variable: '--rfr-tabs-trigger-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text and icon of a tab under the pointer' },
    'trigger-bg-hover': { variable: '--rfr-tabs-trigger-bg-hover', fallback: 'var(--tabs-hovered,hsl(var(--background)/0.5))', description: 'Fill of a tab under the pointer. Left out, half as light as the chosen one' },
    'trigger-fg-active': { variable: '--rfr-tabs-trigger-fg-active', fallback: 'hsl(var(--foreground))', description: 'Text and icon of the chosen tab' },
    'trigger-bg-active': { variable: '--rfr-tabs-trigger-bg-active', fallback: 'var(--tabs-raised,hsl(var(--background)))', description: 'Fill of the chosen tab. Left out, the page in light mode and a lighter track in dark mode, so that it stands out in both' },
    'trigger-border-active': { variable: '--rfr-tabs-trigger-border-active', fallback: 'hsl(var(--border))', description: 'Outline of the chosen tab' },
    'trigger-border-width': { variable: '--rfr-tabs-trigger-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width of a tab' },
    'trigger-shadow-active': { variable: '--rfr-tabs-trigger-shadow-active', fallback: 'var(--shadow-sm)', description: 'Shadow of the chosen tab' },
    'content-gap': { variable: '--rfr-tabs-content-gap', fallback: '1rem', description: 'Room between the tabs and the panel. A margin class on the panel goes before it' },
    'content-radius': { variable: '--rfr-tabs-content-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the focus ring round the panel' },
    ring: { variable: '--rfr-tabs-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-tabs-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-tabs-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled tab' },
  },
}

/** The tabs with their panel. A vertical list stands beside the panel. */
export const tabsVariants = cva({
  variants: {
    orientation: {
      horizontal: '',
      vertical: 'flex items-start',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

/**
 * The track that holds the tabs (`role="tablist"`). Where they do not fit it
 * scrolls, from the first tab on.
 */
export const tabsListVariants = cva({
  base: 'inline-flex max-w-full gap-[var(--rfr-tabs-gap,0.25rem)] overflow-x-auto rounded-[var(--rfr-tabs-radius,var(--radius))] bg-[var(--rfr-tabs-bg,hsl(var(--muted)))] px-[var(--rfr-tabs-padding-x,0.25rem)] py-[var(--rfr-tabs-padding-y,0.25rem)] [box-shadow:var(--rfr-tabs-shadow,none)] [scrollbar-width:none]',
  variants: {
    orientation: {
      horizontal: 'items-center [justify-content:safe_center]',
      vertical: 'flex-col items-stretch [&_[role=tab]]:justify-start',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

/**
 * What a tab is filled with in dark mode, chosen and under the pointer. The
 * page is darker than the track there, and a tab in its colour looks pressed
 * in, so it is the track with some white in it.
 */
const raisedInDark =
  '[:is(.dark,[data-theme=dark])_&]:[--tabs-raised:color-mix(in_srgb,var(--rfr-tabs-bg,hsl(var(--muted))),white_14%)] [:is(.dark,[data-theme=dark])_&]:[--tabs-hovered:color-mix(in_srgb,white_7%,transparent)]'
/** One tab. `data-state` is `active` on the chosen one. */
export const tabsTriggerVariants = cva({
  base: `${raisedInDark} inline-flex h-[var(--rfr-tabs-trigger-height,2rem)] shrink-0 cursor-pointer items-center justify-center gap-[var(--rfr-tabs-trigger-gap,0.375rem)] whitespace-nowrap rounded-[var(--rfr-tabs-trigger-radius,max(calc(var(--rfr-tabs-radius,var(--radius))_-_0.25rem),calc(var(--rfr-tabs-radius,var(--radius))_/_2)))] border-[length:var(--rfr-tabs-trigger-border-width,var(--border-width,1px))] border-solid border-transparent px-[var(--rfr-tabs-trigger-padding-x,0.75rem)] text-[length:var(--rfr-tabs-trigger-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-tabs-trigger-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-tabs-trigger-font-weight,500)] transition-[color,background-color,border-color,box-shadow] duration-[var(--rfr-tabs-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-tabs-ring,hsl(var(--ring)))] focus-visible:[outline-offset:0px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-tabs-disabled-opacity,var(--disabled-opacity,0.5))] data-[state=inactive]:enabled:hover:bg-[var(--rfr-tabs-trigger-bg-hover,var(--tabs-hovered,hsl(var(--background)/0.5)))] data-[state=inactive]:enabled:hover:text-[color:var(--rfr-tabs-trigger-fg-hover,hsl(var(--foreground)))] data-[state=active]:border-[color:var(--rfr-tabs-trigger-border-active,hsl(var(--border)))] data-[state=active]:bg-[var(--rfr-tabs-trigger-bg-active,var(--tabs-raised,hsl(var(--background))))] data-[state=active]:text-[color:var(--rfr-tabs-trigger-fg-active,hsl(var(--foreground)))] data-[state=active]:[box-shadow:var(--rfr-tabs-trigger-shadow-active,var(--shadow-sm))] [&_svg]:pointer-events-none [&_svg]:shrink-0`,
})

/**
 * The panel of the chosen tab. The keyboard reaches it, so it has a focus ring.
 * Its gap has no weight of its own, so that any margin class wins over it.
 */
export const tabsContentVariants = cva({
  base: '[:where([data-orientation=horizontal]>&)]:mt-[var(--rfr-tabs-content-gap,1rem)] [:where([data-orientation=vertical]>&)]:ms-[var(--rfr-tabs-content-gap,1rem)] [:where([data-orientation=vertical]>&)]:min-w-0 [:where([data-orientation=vertical]>&)]:flex-1 rounded-[var(--rfr-tabs-content-radius,calc(var(--radius)-2px))] focus-visible:[outline:2px_solid_var(--rfr-tabs-ring,hsl(var(--ring)))] focus-visible:[outline-offset:4px]',
})
