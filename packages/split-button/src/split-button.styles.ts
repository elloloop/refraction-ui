import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { iconButtonTooltipClass, iconButtonTooltipTriggerClass } from '@refraction-ui/icon-button'

/**
 * Every custom property a split button reads on top of Button's own
 * (`--rfr-button-*`: fill, text, outline, height and type of each variant and
 * size). Corners and focus follow Button until a brand sets them here.
 */
export const splitButtonTokens: TokenContract = {
  name: 'split-button',
  tokens: {
    radius: { variable: '--rfr-split-button-radius', fallback: 'var(--rfr-button-radius,var(--button-radius,calc(var(--radius) - 2px)))', description: 'Outer corners' },
    ring: { variable: '--rfr-split-button-ring', fallback: 'var(--rfr-button-ring,hsl(var(--ring)))', description: 'Focus ring' },
    'ring-gap-bg': { variable: '--rfr-split-button-ring-gap-bg', fallback: 'hsl(var(--background))', description: 'Gap between a focused part and its ring, which parts the ring from the other part' },
    'divider-bg': { variable: '--rfr-split-button-divider-bg', fallback: 'color-mix(in srgb,currentColor 25%,transparent)', description: 'Line between the parts' },
    'divider-width': { variable: '--rfr-split-button-divider-width', fallback: '1px', description: 'Width of that line' },
    'caret-width': { variable: '--rfr-split-button-caret-width', fallback: 'auto', description: 'Width of the caret part; as wide as it is high by default' },
    'caret-size': { variable: '--rfr-split-button-caret-size', fallback: '1rem', description: 'Chevron' },
    'caret-bg-open': { variable: '--rfr-split-button-caret-bg-open', fallback: 'color-mix(in srgb,currentColor 12%,transparent)', description: 'Tint over the caret part while its menu is open' },
  },
}

/**
 * The wrapper. `isolate` keeps the focused part's raised `z-index` inside this
 * control so it can't climb over surrounding page chrome.
 */
export const splitButtonGroupClass = 'relative isolate inline-flex max-w-full items-stretch align-middle'

/**
 * Shared by both parts, layered on Button's `buttonVariants` output. The
 * focused part rises above its neighbour so its whole ring stays visible, and
 * the gap inside the ring is painted: a ring in the neighbour's own fill colour
 * would vanish into it. Colour transitions stop under `prefers-reduced-motion`.
 * Where a class sets the same thing as one of Button's, it uses the same
 * utility: Tailwind orders those by name, and `--rfr-split-button` comes after
 * `--rfr-button`.
 */
const splitButtonPartClass =
  'focus-visible:z-10 focus-visible:[outline:2px_solid_var(--rfr-split-button-ring,var(--rfr-button-ring,hsl(var(--ring))))] focus-visible:[box-shadow:0_0_0_2px_var(--rfr-split-button-ring-gap-bg,hsl(var(--background)))] motion-reduce:transition-none'

/**
 * The primary action: square corners where it meets the caret. Where there is
 * no room for its words on one line they wrap, and the caret stays in sight.
 */
export const splitButtonActionClass = `${splitButtonPartClass} min-w-0 rounded-s-[var(--rfr-split-button-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] rounded-e-none`

/**
 * The caret: as tall as the action, whatever its words need, and as wide as a
 * button of its size is high, so square beside one line. It has square
 * corners where it meets the action. `ps-0 pe-0` drop the size's horizontal
 * padding (they sort after Button's `px-*`, so they win); the chevron sits
 * centred in the square. `relative` anchors the divider and the hit-area
 * extender: the caret is DropdownMenu's own trigger button, not a `Button`,
 * which adds it itself. While the menu is open a tint of the text colour lies
 * over the fill, whatever the variant's fill is.
 */
export const splitButtonTriggerVariants = cva({
  base: `${splitButtonPartClass} relative h-auto shrink-0 ps-0 pe-0 rounded-s-none rounded-e-[var(--rfr-split-button-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] data-[state=open]:[background-image:linear-gradient(var(--rfr-split-button-caret-bg-open,color-mix(in_srgb,currentColor_12%,transparent))_0_0)]`,
  variants: {
    divider: {
      // The caret's own border lies exactly over the action's, however wide a
      // theme makes it.
      'shared-border':
        '[margin-inline-start:calc(-1*var(--rfr-button-border-width,max(1px,var(--border-width,1px))))]',
      hairline:
        "before:absolute before:start-0 before:w-[var(--rfr-split-button-divider-width,1px)] before:bg-[var(--rfr-split-button-divider-bg,color-mix(in_srgb,currentColor_25%,transparent))] before:content-['']",
    },
    // A variant without a fill has no edges for the line to run between, so it
    // gets a short one between the two parts.
    filled: {
      true: '',
      false: '',
    },
    // The width of the caret: the height of a button of the size.
    size: {
      xs: 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))))]',
      sm: 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))))]',
      default: 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height,var(--input-height,2.5rem)))]',
      lg: 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem)))]',
      icon: 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height,var(--input-height,2.5rem)))]',
      'icon-sm': 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))))]',
      'icon-xs': 'w-[var(--rfr-split-button-caret-width,var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))))]',
    },
  },
  compoundVariants: [
    { divider: 'hairline', filled: 'true', class: 'before:inset-y-0' },
    { divider: 'hairline', filled: 'false', class: 'before:inset-y-1/4' },
  ],
  defaultVariants: {
    divider: 'hairline',
    filled: 'true',
    size: 'default',
  },
})

/**
 * Invisible box that extends a part's hit area to the minimum tap target
 * without moving layout (absolute children take no space). Each one is pinned
 * to the edge where the two parts meet, so it grows outward and the two never
 * overlap: a press near the seam always lands on the part under the pointer.
 * `-z-10` stacks it beneath the parts, inside the group's isolated context:
 * it only catches presses outside a part's own box and never covers the
 * label, so contrast checkers can still read the label's background.
 */
export const splitButtonHitAreaVariants = cva({
  base: 'absolute top-1/2 -z-10 h-full w-full -translate-y-1/2',
  variants: {
    part: {
      action: 'end-0',
      trigger: 'start-0',
    },
  },
})

/** Around the caret, for the tooltip with its name. Takes no part in the layout. */
export const splitButtonTooltipTriggerClass = iconButtonTooltipTriggerClass

/** That tooltip, the one an icon button has. */
export const splitButtonTooltipClass = iconButtonTooltipClass

/** The default chevron glyph. */
export const splitButtonCaretClass =
  'pointer-events-none h-[var(--rfr-split-button-caret-size,1rem)] w-[var(--rfr-split-button-caret-size,1rem)] shrink-0'
