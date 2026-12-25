import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { FLOATING_REACTION_ITEM_ATTRIBUTE, REACTION_LIFETIME_MS } from './floating-reactions.js'

/** Every custom property floating reactions read. */
export const floatingReactionsTokens: TokenContract = {
  name: 'floating-reactions',
  tokens: {
    size: { variable: '--rfr-floating-reactions-size', fallback: '2rem', description: 'Size of an emoji' },
    offset: { variable: '--rfr-floating-reactions-offset', fallback: '1rem', description: 'How far above the bottom edge an emoji appears' },
  },
}

/**
 * Overlay container — fills the parent with absolute positioning so reactions
 * float over content. pointer-events-none keeps the overlay non-interactive;
 * overflow-hidden clips reactions that drift outside the bounds.
 */
export const floatingReactionsVariants = cva({
  base: 'absolute inset-0 pointer-events-none overflow-hidden',
  variants: {
    /**
     * Whether the overlay is currently active (has reactions). The parent may
     * toggle visibility, but we keep the node mounted to preserve live-region
     * semantics.
     */
    active: {
      true: '',
      false: '',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/**
 * A single floating reaction item: where it sits and how it looks. It is
 * centred on its lane and as high as the overlay, with the emoji at its foot,
 * so a rise given as a share of its height is one of the overlay's. Its motion
 * comes from {@link floatingReactionsStyles}, which animates any element that
 * carries `FLOATING_REACTION_ITEM_ATTRIBUTE`.
 */
export const floatingReactionItemClass =
  'pointer-events-none absolute inset-y-0 flex -translate-x-1/2 select-none items-end pb-[var(--rfr-floating-reactions-offset,1rem)] text-[length:var(--rfr-floating-reactions-size,2rem)] leading-none'

/** Keyframe names, namespaced so they cannot collide with an app's own. */
export const FLOATING_REACTION_KEYFRAMES = {
  /** Rises by most of the overlay's height, fading over the last fifth. */
  rise: 'rfr-floating-reaction-rise',
  /** Reduced motion: stays in place, fading over the last fifth. */
  fade: 'rfr-floating-reaction-fade',
} as const

const item = `[${FLOATING_REACTION_ITEM_ATTRIBUTE}]`
const { rise, fade } = FLOATING_REACTION_KEYFRAMES

/**
 * The overlay's motion, shipped with the library so an app needs no global
 * CSS for it; the adapters render it with the overlay. Each reaction animates
 * for exactly `REACTION_LIFETIME_MS`, the lifetime the adapters remove it
 * after. When the system asks for reduced motion, a reaction does not move:
 * it stays where it appeared and only fades out.
 */
export const floatingReactionsStyles = [
  `@keyframes ${rise}{0%{transform:translateY(0);opacity:1}80%{opacity:1}100%{transform:translateY(-80%);opacity:0}}`,
  `@keyframes ${fade}{0%,80%{opacity:1}100%{opacity:0}}`,
  `${item}{animation:${rise} ${REACTION_LIFETIME_MS}ms ease-out forwards}`,
  `@media (prefers-reduced-motion:reduce){${item}{animation-name:${fade}}}`,
].join('\n')

/**
 * What a screen reader says for a reaction — visually hidden, and beside the
 * item rather than in it: the item is hidden from screen readers, so the emoji
 * is read once.
 */
export const floatingReactionLabelClass = 'sr-only'
