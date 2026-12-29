import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the call controls read for themselves. A brand sets any
 * of them; each falls back to the theme's tokens. "More controls" opens a menu,
 * which reads what every menu reads (`menuTokens` of
 * `@refraction-ui/dropdown-menu`).
 */
export const callControlsTokens: TokenContract = {
  name: 'call-controls',
  tokens: {
    bg: { variable: '--rfr-call-controls-bg', fallback: 'hsl(var(--card))', description: 'Fill of the bar' },
    border: { variable: '--rfr-call-controls-border', fallback: 'hsl(var(--border))', description: 'Edge of the bar, and the lines between its groups' },
    'border-width': { variable: '--rfr-call-controls-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge and of those lines' },
    radius: { variable: '--rfr-call-controls-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the bar' },
    shadow: { variable: '--rfr-call-controls-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of the bar' },
    'padding-x': { variable: '--rfr-call-controls-padding-x', fallback: '0.75rem', description: 'Room left and right in the bar' },
    'padding-y': { variable: '--rfr-call-controls-padding-y', fallback: '0.75rem', description: 'Room above and below in the bar' },
    gap: { variable: '--rfr-call-controls-gap', fallback: '0.5rem', description: 'Room between the buttons' },
    'padding-x-sm': { variable: '--rfr-call-controls-padding-x-sm', fallback: '0.5rem', description: 'Room left and right in the bar, sm' },
    'padding-y-sm': { variable: '--rfr-call-controls-padding-y-sm', fallback: '0.5rem', description: 'Room above and below in the bar, sm' },
    'gap-sm': { variable: '--rfr-call-controls-gap-sm', fallback: '0.375rem', description: 'Room between the buttons, sm' },
    'button-size': { variable: '--rfr-call-controls-button-size', fallback: '2.75rem', description: 'Width and height of a button' },
    'button-size-sm': { variable: '--rfr-call-controls-button-size-sm', fallback: '2.25rem', description: 'Width and height of a button, sm' },
    'button-radius': { variable: '--rfr-call-controls-button-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a button' },
    'button-font-size': { variable: '--rfr-call-controls-button-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a button that has no icon' },
    'button-bg': { variable: '--rfr-call-controls-button-bg', fallback: 'hsl(var(--muted))', description: 'Fill of a button' },
    'button-bg-hover': { variable: '--rfr-call-controls-button-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Fill of a button under the pointer' },
    'button-fg': { variable: '--rfr-call-controls-button-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of a button' },
    'button-active-bg': { variable: '--rfr-call-controls-button-active-bg', fallback: 'hsl(var(--primary))', description: 'Fill of a button that is on' },
    'button-active-bg-hover': { variable: '--rfr-call-controls-button-active-bg-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of a button that is on, under the pointer' },
    'button-active-fg': { variable: '--rfr-call-controls-button-active-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Icon of a button that is on' },
    'button-destructive-bg': { variable: '--rfr-call-controls-button-destructive-bg', fallback: 'hsl(var(--destructive))', description: 'Fill of a muted microphone, a camera that is off, and leave' },
    'button-destructive-bg-hover': { variable: '--rfr-call-controls-button-destructive-bg-hover', fallback: 'hsl(var(--destructive)/0.9)', description: 'Fill of those under the pointer' },
    'button-destructive-fg': { variable: '--rfr-call-controls-button-destructive-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Icon of those' },
    'button-opacity-disabled': { variable: '--rfr-call-controls-button-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a button that cannot be pressed' },
    'icon-size': { variable: '--rfr-call-controls-icon-size', fallback: '1.25rem', description: 'Width and height of the icons the bar draws itself' },
    'icon-size-sm': { variable: '--rfr-call-controls-icon-size-sm', fallback: '1.125rem', description: 'Width and height of those icons, sm' },
    'leave-width': { variable: '--rfr-call-controls-leave-width', fallback: '4rem', description: 'Width of the leave button' },
    'leave-width-sm': { variable: '--rfr-call-controls-leave-width-sm', fallback: '3.5rem', description: 'Width of the leave button, sm' },
    'badge-bg': { variable: '--rfr-call-controls-badge-bg', fallback: 'hsl(var(--primary))', description: 'Fill of a count' },
    'badge-fg': { variable: '--rfr-call-controls-badge-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Text of a count' },
    'badge-size': { variable: '--rfr-call-controls-badge-size', fallback: '1.125rem', description: 'Height of a count, and its least width' },
    'badge-font-size': { variable: '--rfr-call-controls-badge-font-size', fallback: '0.6875rem', description: 'Text size of a count' },
    ring: { variable: '--rfr-call-controls-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-call-controls-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'menu-item-opacity-disabled': { variable: '--rfr-menu-item-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a row that cannot be chosen' },
    'menu-icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
    'menu-icon-size': { variable: '--rfr-menu-icon-size', fallback: '1rem', description: 'Size of an icon' },
    'menu-shortcut-fg': { variable: '--rfr-menu-shortcut-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Count and check mark at the end of a row' },
    'menu-shortcut-font-size': { variable: '--rfr-menu-shortcut-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of that count' },
  },
}

/** Focus ring of every button in the bar. */
export const callControlsFocusRing =
  'focus-visible:[outline:2px_solid_var(--rfr-call-controls-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

/** How a button changes colour. */
export const callControlsTransition =
  'transition-colors duration-[var(--rfr-call-controls-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

/**
 * The bar: a flex row on a card's surface, which wraps rather than overflow.
 * The room around the buttons is the same on every side.
 */
export const callControlsVariants = cva({
  base: 'inline-flex max-w-full flex-wrap items-center justify-center rounded-[var(--rfr-call-controls-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-call-controls-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-call-controls-border,hsl(var(--border)))] bg-[var(--rfr-call-controls-bg,hsl(var(--card)))] [box-shadow:var(--rfr-call-controls-shadow,var(--card-shadow,var(--shadow-sm)))]',
  variants: {
    size: {
      sm: 'gap-[var(--rfr-call-controls-gap-sm,0.375rem)] px-[var(--rfr-call-controls-padding-x-sm,0.5rem)] py-[var(--rfr-call-controls-padding-y-sm,0.5rem)]',
      md: 'gap-[var(--rfr-call-controls-gap,0.5rem)] px-[var(--rfr-call-controls-padding-x,0.75rem)] py-[var(--rfr-call-controls-padding-y,0.75rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/**
 * Individual call-control button.
 *
 * `tone` variants:
 * - `default`     → neutral muted appearance (standard inactive controls)
 * - `active`      → primary/highlighted (e.g. mic on, screen-share running)
 * - `destructive` → red/danger (leave button or a muted mic indicator)
 *
 * `size` variants match the toolbar container. `content` says what the button
 * shows: a round one with an `icon`, or a longer one with its `text`.
 */
export const callControlButtonVariants = cva({
  base: [
    'inline-flex shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-call-controls-button-radius,var(--radius-pill,9999px))]',
    'whitespace-nowrap text-[length:var(--rfr-call-controls-button-font-size,var(--font-size-sm,0.875rem))] leading-5 font-medium',
    callControlsTransition,
    callControlsFocusRing,
    'disabled:pointer-events-none disabled:opacity-[var(--rfr-call-controls-button-opacity-disabled,var(--disabled-opacity,0.5))]',
    '[&_svg]:pointer-events-none [&_svg]:shrink-0',
  ].join(' '),
  variants: {
    size: {
      // An icon that gives no size of its own takes that of the built-in ones.
      sm: 'h-[var(--rfr-call-controls-button-size-sm,2.25rem)] [&_svg:not([width]):not([class*=size-])]:size-[var(--rfr-call-controls-icon-size-sm,1.125rem)]',
      md: 'h-[var(--rfr-call-controls-button-size,2.75rem)] [&_svg:not([width]):not([class*=size-])]:size-[var(--rfr-call-controls-icon-size,1.25rem)]',
    },
    content: {
      icon: '',
      text: '',
    },
    tone: {
      default:
        'bg-[var(--rfr-call-controls-button-bg,hsl(var(--muted)))] text-[color:var(--rfr-call-controls-button-fg,hsl(var(--foreground)))] hover:bg-[var(--rfr-call-controls-button-bg-hover,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
      active:
        'bg-[var(--rfr-call-controls-button-active-bg,hsl(var(--primary)))] text-[color:var(--rfr-call-controls-button-active-fg,hsl(var(--primary-foreground)))] hover:bg-[var(--rfr-call-controls-button-active-bg-hover,hsl(var(--primary)/0.9))]',
      destructive:
        'bg-[var(--rfr-call-controls-button-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-call-controls-button-destructive-fg,hsl(var(--destructive-foreground)))] hover:bg-[var(--rfr-call-controls-button-destructive-bg-hover,hsl(var(--destructive)/0.9))]',
    },
  },
  compoundVariants: [
    { size: 'sm', content: 'icon', class: 'w-[var(--rfr-call-controls-button-size-sm,2.25rem)]' },
    { size: 'md', content: 'icon', class: 'w-[var(--rfr-call-controls-button-size,2.75rem)]' },
    { size: 'sm', content: 'text', class: 'px-3' },
    { size: 'md', content: 'text', class: 'px-4' },
  ],
  defaultVariants: {
    size: 'md',
    tone: 'default',
    content: 'icon',
  },
})

/** Name of a button that shows an icon; for assistive technology only. */
export const callControlLabelClass = 'sr-only text-[length:var(--font-size-xs,0.75rem)]'
