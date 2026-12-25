import type { TokenContract } from '@refraction-ui/shared'

/** The list draws nothing itself but the ring that says the scroller has the focus. */
export const virtualListTokens: TokenContract = {
  name: 'virtual-list',
  tokens: {
    ring: { variable: '--rfr-virtual-list-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the scroller' },
  },
}

/**
 * Scroll container. `overflow-anchor: none` turns off the browser's own
 * scroll anchoring, which would otherwise fight the core's anchor
 * compensation and double-correct on prepend. The focus ring matters: the
 * scroller is a tab stop so keyboard users can scroll it. It sits outside the
 * edge, because the items would cover it inside.
 */
export const virtualListScrollerClass = [
  'relative overflow-y-auto overscroll-contain [overflow-anchor:none]',
  'focus-visible:[outline:2px_solid_var(--rfr-virtual-list-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
].join(' ')

/** Full-height element that gives the scroller its scrollable size. */
export const virtualListSizerClass = 'relative w-full'

/**
 * One positioned item. `flow-root` contains child margins so the measured
 * height is the height the item really occupies.
 */
export const virtualListItemClass = 'absolute inset-x-0 flow-root'
