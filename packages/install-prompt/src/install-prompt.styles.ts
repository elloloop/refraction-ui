import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the install banner reads. A brand sets any of them;
 * each falls back to the theme's tokens. Its buttons read the button's own
 * (`--rfr-button-*`), so they look like every other button.
 */
export const installPromptTokens: TokenContract = {
  name: 'install-prompt',
  tokens: {
    bg: { variable: '--rfr-install-prompt-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-install-prompt-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    border: { variable: '--rfr-install-prompt-border', fallback: 'hsl(var(--border))', description: 'Line along the top edge' },
    'border-width': { variable: '--rfr-install-prompt-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    shadow: { variable: '--rfr-install-prompt-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow' },
    width: { variable: '--rfr-install-prompt-width', fallback: '64rem', description: 'The widest the content gets. On a wider screen it stays in the middle' },
    'padding-x': { variable: '--rfr-install-prompt-padding-x', fallback: '1rem', description: 'Least room left and right' },
    'padding-y': { variable: '--rfr-install-prompt-padding-y', fallback: '0.75rem', description: 'Room above and below' },
    gap: { variable: '--rfr-install-prompt-gap', fallback: '1rem', description: 'Room between the message and the buttons' },
    'font-size': { variable: '--rfr-install-prompt-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the message' },
    'font-weight': { variable: '--rfr-install-prompt-font-weight', fallback: '500', description: 'Weight of the message' },
    duration: { variable: '--rfr-install-prompt-duration', fallback: '250ms', description: 'Time the banner takes to slide in' },
  },
}

// `[&[hidden]]:hidden` keeps the banner away while it carries `hidden`, which
// `flex` alone would override.
export const installPromptVariants = cva({
  base: 'fixed bottom-0 left-0 right-0 z-50 flex flex-wrap items-center justify-between gap-[var(--rfr-install-prompt-gap,1rem)] border-solid border-0 border-t-[length:var(--rfr-install-prompt-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-install-prompt-border,hsl(var(--border)))] bg-[var(--rfr-install-prompt-bg,hsl(var(--popover)))] px-[max(var(--rfr-install-prompt-padding-x,1rem),calc((100%_-_var(--rfr-install-prompt-width,64rem))/2))] pt-[var(--rfr-install-prompt-padding-y,0.75rem)] pb-[max(var(--rfr-install-prompt-padding-y,0.75rem),env(safe-area-inset-bottom))] text-[length:var(--rfr-install-prompt-font-size,var(--font-size-sm,0.875rem))] leading-snug text-[color:var(--rfr-install-prompt-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-install-prompt-shadow,var(--shadow-lg))] motion-safe:animate-slide-up motion-safe:![animation-duration:var(--rfr-install-prompt-duration,250ms)] motion-reduce:animate-none [&[hidden]]:hidden',
})

/** The message takes the room the buttons leave. Where that is too little, they go below it. */
export const installPromptMessageClass =
  'min-w-[6rem] flex-1 text-pretty break-words [font-weight:var(--rfr-install-prompt-font-weight,500)]'

export const installPromptActionsClass = 'ms-auto flex max-w-full flex-wrap items-center justify-end gap-2'

export const installPromptInstallClass = buttonVariants()

/** The quiet button. Its text keeps the banner's colour, whatever a brand makes that. */
export const installPromptDismissClass = `${buttonVariants({ variant: 'ghost' })} [&]:text-[color:var(--rfr-button-ghost-fg,inherit)]`
