import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an icon button reads on top of Button's own
 * (`--rfr-button-*`: fill, text and outline of each variant). Shape and focus
 * follow Button until a brand sets them here.
 */
export const iconButtonTokens: TokenContract = {
  name: 'icon-button',
  tokens: {
    radius: { variable: '--rfr-icon-button-radius', fallback: 'var(--rfr-button-radius,var(--button-radius,calc(var(--radius) - 2px)))', description: 'Corners' },
    ring: { variable: '--rfr-icon-button-ring', fallback: 'var(--rfr-button-ring,hsl(var(--ring)))', description: 'Focus ring' },
    'bg-pressed': { variable: '--rfr-icon-button-bg-pressed', fallback: 'hsl(var(--accent))', description: 'Fill of a ghost toggle that is on' },
    'fg-pressed': { variable: '--rfr-icon-button-fg-pressed', fallback: 'hsl(var(--accent-foreground))', description: 'Icon of a ghost toggle that is on' },
    'shadow-pressed': { variable: '--rfr-icon-button-shadow-pressed', fallback: 'inset 0 0 0 1px hsl(var(--accent-foreground)/0.2)', description: 'Edge of a ghost toggle that is on' },
    'height-xs': { variable: '--rfr-icon-button-height-xs', fallback: 'var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem) - 0.75rem)))', description: 'Height and width, xs' },
    'icon-size-xs': { variable: '--rfr-icon-button-icon-size-xs', fallback: '0.875rem', description: 'Icon, xs' },
    'height-sm': { variable: '--rfr-icon-button-height-sm', fallback: 'var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem) - 0.5rem)))', description: 'Height and width, sm' },
    'icon-size-sm': { variable: '--rfr-icon-button-icon-size-sm', fallback: '1rem', description: 'Icon, sm' },
    height: { variable: '--rfr-icon-button-height', fallback: 'var(--rfr-button-height,var(--input-height,2.5rem))', description: 'Height and width, default' },
    'icon-size': { variable: '--rfr-icon-button-icon-size', fallback: '1rem', description: 'Icon, default' },
    'shortcut-bg': { variable: '--rfr-icon-button-shortcut-bg', fallback: 'transparent', description: 'Fill of a key in the tooltip' },
    'shortcut-fg': { variable: '--rfr-icon-button-shortcut-fg', fallback: 'currentColor', description: 'Text of a key in the tooltip' },
    'shortcut-border': { variable: '--rfr-icon-button-shortcut-border', fallback: 'color-mix(in srgb,currentColor 35%,transparent)', description: 'Outline of a key in the tooltip' },
  },
}

/**
 * Extra classes layered on Button's `buttonVariants` output. Each one that sets
 * the same thing as Button's (`rounded-[…]`, `h-[…]`, `bg-[…]`) uses the same
 * utility: Tailwind orders those by name, and `--rfr-icon-button` comes after
 * `--rfr-button`, so these win. `shrink-0` keeps the square from collapsing in
 * flex rows.
 */
export const iconButtonVariants = cva({
  base: 'shrink-0 rounded-[var(--rfr-icon-button-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] focus-visible:[outline:2px_solid_var(--rfr-icon-button-ring,var(--rfr-button-ring,hsl(var(--ring))))] motion-reduce:transition-none',
  variants: {
    size: {
      xs: 'h-[var(--rfr-icon-button-height-xs,var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))))] w-[var(--rfr-icon-button-height-xs,var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))))]',
      sm: 'h-[var(--rfr-icon-button-height-sm,var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))))] w-[var(--rfr-icon-button-height-sm,var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))))]',
      default: 'h-[var(--rfr-icon-button-height,var(--rfr-button-height,var(--input-height,2.5rem)))] w-[var(--rfr-icon-button-height,var(--rfr-button-height,var(--input-height,2.5rem)))]',
    },
    // Only the `ghost` look gets a built-in pressed fill: every other Button
    // variant already has one. For those, express the "on" state by swapping
    // `variant`. The edge tells a pressed button from one under the pointer,
    // which has the same fill. The pointer changes nothing while it is on.
    pressedGhost: {
      true: 'bg-[var(--rfr-icon-button-bg-pressed,hsl(var(--accent)))] text-[color:var(--rfr-icon-button-fg-pressed,hsl(var(--accent-foreground)))] [box-shadow:var(--rfr-icon-button-shadow-pressed,inset_0_0_0_1px_hsl(var(--accent-foreground)/0.2))] hover:bg-[var(--rfr-icon-button-bg-pressed,hsl(var(--accent)))] hover:text-[color:var(--rfr-icon-button-fg-pressed,hsl(var(--accent-foreground)))]',
      false: '',
    },
  },
  defaultVariants: {
    size: 'default',
    pressedGhost: 'false',
  },
})

/**
 * Invisible, absolutely positioned box centred on the button. It is at least
 * the button's own size and grows to `minTapTarget`, so pointer/touch hits
 * land on the button without changing its visual size or the layout around
 * it (absolute children take no space).
 */
export const iconButtonHitAreaClass =
  'absolute left-1/2 top-1/2 h-full w-full -translate-x-1/2 -translate-y-1/2'

/** Icon wrapper: makes any child SVG fill the requested glyph size. */
export const iconButtonIconClass =
  'pointer-events-none inline-flex shrink-0 items-center justify-center [&>svg]:h-full [&>svg]:w-full'

/** The icon wrapper with the glyph size of each button size. An inline size (`iconSize`) wins. */
export const iconButtonIconVariants = cva({
  base: iconButtonIconClass,
  variants: {
    size: {
      xs: 'h-[var(--rfr-icon-button-icon-size-xs,0.875rem)] w-[var(--rfr-icon-button-icon-size-xs,0.875rem)]',
      sm: 'h-[var(--rfr-icon-button-icon-size-sm,1rem)] w-[var(--rfr-icon-button-icon-size-sm,1rem)]',
      default: 'h-[var(--rfr-icon-button-icon-size,1rem)] w-[var(--rfr-icon-button-icon-size,1rem)]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/**
 * The trigger wrapper Tooltip needs for its hover/focus listeners. `contents`
 * removes its box so wrapping the button cannot change the surrounding layout.
 */
export const iconButtonTooltipTriggerClass = 'contents'

/**
 * Nothing of its own: the tooltip's words wrap where there is no room for them,
 * and the pointer can move onto it and read it.
 */
export const iconButtonTooltipClass = ''

/** The label and its keys. */
export const iconButtonTooltipRowClass = 'inline-flex items-center gap-2'

/**
 * The keys, in the colours of the tooltip. They are named in the same order in
 * every language, so they read left to right in a right-to-left one too.
 */
export const iconButtonShortcutClass =
  '[direction:ltr] [--rfr-keyboard-shortcut-height:1.125rem] [--rfr-keyboard-shortcut-bg:var(--rfr-icon-button-shortcut-bg,transparent)] [--rfr-keyboard-shortcut-fg:var(--rfr-icon-button-shortcut-fg,currentColor)] [--rfr-keyboard-shortcut-separator-fg:var(--rfr-icon-button-shortcut-fg,currentColor)] [--rfr-keyboard-shortcut-border:var(--rfr-icon-button-shortcut-border,color-mix(in_srgb,currentColor_35%,transparent))]'
