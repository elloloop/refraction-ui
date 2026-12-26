import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonInLineClass, buttonVariants } from '@refraction-ui/button'

/**
 * Every custom property a snackbar reads. A brand sets any of them; each falls
 * back to the theme's tokens. Its two buttons are small Buttons in these colours;
 * their size and corners are Button's (`--rfr-button-*`).
 */
export const snackbarTokens: TokenContract = {
  name: 'snackbar',
  tokens: {
    bg: { variable: '--rfr-snackbar-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-snackbar-fg', fallback: 'hsl(var(--popover-foreground))', description: 'The message' },
    border: { variable: '--rfr-snackbar-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-snackbar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-snackbar-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-snackbar-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-snackbar-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-snackbar-padding-y', fallback: '0.875rem', description: 'Room above and below' },
    gap: { variable: '--rfr-snackbar-gap', fallback: '0.75rem', description: 'Room between the message and the buttons' },
    'font-size': { variable: '--rfr-snackbar-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the message and the action' },
    width: { variable: '--rfr-snackbar-width', fallback: '28rem', description: 'Widest it gets, in a window wider than a phone' },
    margin: { variable: '--rfr-snackbar-margin', fallback: '1rem', description: 'Room between it and the edges of the window' },
    duration: { variable: '--rfr-snackbar-duration', fallback: '250ms', description: 'Time it takes to come in' },
    'action-fg': { variable: '--rfr-snackbar-action-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of the action' },
    'action-bg-hover': { variable: '--rfr-snackbar-action-bg-hover', fallback: 'hsl(var(--popover-foreground)/0.06)', description: 'Fill of the action under the pointer' },
    'action-font-weight': { variable: '--rfr-snackbar-action-font-weight', fallback: '600', description: 'Text weight of the action' },
    'dismiss-fg': { variable: '--rfr-snackbar-dismiss-fg', fallback: 'hsl(var(--popover-foreground)/0.6)', description: 'The cross' },
    'dismiss-fg-hover': { variable: '--rfr-snackbar-dismiss-fg-hover', fallback: 'hsl(var(--popover-foreground))', description: 'The cross under the pointer' },
    'dismiss-bg-hover': { variable: '--rfr-snackbar-dismiss-bg-hover', fallback: 'hsl(var(--popover-foreground)/0.06)', description: 'Fill of the dismiss button under the pointer' },
    'dismiss-size': { variable: '--rfr-snackbar-dismiss-size', fallback: '0.875rem', description: 'Size of the cross' },
    ring: { variable: '--rfr-snackbar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of both buttons' },
  },
}

/**
 * The bar: a raised popover surface at the bottom-start corner, above the page.
 * On a phone it stands above a BottomNav or an AdaptiveTabNav docked there:
 * `--snackbar-dock-height` is the height of that bar, from its own tokens. A
 * page with another bar at the bottom sets it to the height of that one.
 */
export const snackbarVariants = cva({
  base: '[@media(max-width:767px)]:[:root:has([data-slot=bottom-nav][data-position=fixed])_&]:[--snackbar-dock-height:calc(var(--rfr-bottom-nav-tab-height,3.25rem)+2*var(--rfr-bottom-nav-padding,0.375rem)+var(--rfr-bottom-nav-border-width,max(1px,var(--border-width,1px)))+env(safe-area-inset-bottom,0px))] [@media(max-width:767px)]:[:root:has([data-slot=adaptive-tab-nav])_&]:[--snackbar-dock-height:calc(max(var(--rfr-tab-nav-target,2.75rem),var(--rfr-adaptive-tab-nav-icon-size,1.25rem)+2rem)+0.375rem+var(--rfr-adaptive-tab-nav-border-width,max(1px,var(--border-width,1px)))+max(0.75rem,env(safe-area-inset-bottom,0px)))] fixed bottom-[calc(var(--rfr-snackbar-margin,1rem)+var(--snackbar-dock-height,0px))] start-[var(--rfr-snackbar-margin,1rem)] end-[var(--rfr-snackbar-margin,1rem)] z-50 flex items-center gap-[var(--rfr-snackbar-gap,0.75rem)] rounded-[var(--rfr-snackbar-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-snackbar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-snackbar-border,hsl(var(--border)))] bg-[var(--rfr-snackbar-bg,hsl(var(--popover)))] px-[var(--rfr-snackbar-padding-x,1rem)] py-[var(--rfr-snackbar-padding-y,0.875rem)] text-[length:var(--rfr-snackbar-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-snackbar-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-snackbar-shadow,var(--shadow-lg))] motion-safe:animate-toast-in motion-safe:![animation-duration:var(--rfr-snackbar-duration,250ms)] motion-reduce:animate-none sm:end-auto sm:max-w-[min(var(--rfr-snackbar-width,28rem),calc(100vw-2*var(--rfr-snackbar-margin,1rem)))]',
})

/** The message takes the room the buttons leave, and wraps a word that is longer than that. */
export const snackbarMessageVariants = cva({
  base: 'min-w-0 flex-1 break-words',
})

/**
 * The action, in the primary colour and set apart by weight. The margins of both
 * buttons let them stand taller than the line of text without making the bar taller.
 */
export const snackbarActionVariants = cva({
  base: `${buttonVariants({ variant: 'ghost', size: 'sm' })} ${buttonInLineClass} shrink-0 text-[length:inherit] [--rfr-button-font-weight:var(--rfr-snackbar-action-font-weight,600)] [--rfr-button-ghost-fg:var(--rfr-snackbar-action-fg,hsl(var(--primary-text,var(--primary))))] [--rfr-button-ghost-fg-hover:var(--rfr-snackbar-action-fg,hsl(var(--primary-text,var(--primary))))] [--rfr-button-ghost-bg-hover:var(--rfr-snackbar-action-bg-hover,hsl(var(--popover-foreground)/0.06))] [--rfr-button-ring:var(--rfr-snackbar-ring,hsl(var(--ring)))]`,
})

/** The dismiss button, as far from the edge as from the top. */
export const snackbarDismissVariants = cva({
  base: `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} ${buttonInLineClass} -me-2 shrink-0 [--rfr-button-ghost-fg:var(--rfr-snackbar-dismiss-fg,hsl(var(--popover-foreground)/0.6))] [--rfr-button-ghost-fg-hover:var(--rfr-snackbar-dismiss-fg-hover,hsl(var(--popover-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-snackbar-dismiss-bg-hover,hsl(var(--popover-foreground)/0.06))] [--rfr-button-ring:var(--rfr-snackbar-ring,hsl(var(--ring)))] [&_svg]:size-[var(--rfr-snackbar-dismiss-size,0.875rem)]`,
})
