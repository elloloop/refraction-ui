import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a dialog reads. A brand sets any of them; each falls back to the theme's tokens. */
export const dialogTokens: TokenContract = {
  name: 'dialog',
  tokens: {
    'overlay-bg': { variable: '--rfr-dialog-overlay-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,0_0%_0%))/var(--overlay-opacity,0.5))', description: 'Shade over the page behind the dialog' },
    bg: { variable: '--rfr-dialog-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-dialog-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    border: { variable: '--rfr-dialog-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-dialog-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    radius: { variable: '--rfr-dialog-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-dialog-shadow', fallback: 'var(--dialog-shadow,var(--shadow-lg))', description: 'Shadow' },
    width: { variable: '--rfr-dialog-width', fallback: '32rem', description: 'Widest it gets' },
    margin: { variable: '--rfr-dialog-margin', fallback: '1rem', description: 'Least room between the dialog and the edges of the window' },
    'padding-x': { variable: '--rfr-dialog-padding-x', fallback: 'var(--card-padding,1.5rem)', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-dialog-padding-y', fallback: 'var(--card-padding,1.5rem)', description: 'Room above and below' },
    gap: { variable: '--rfr-dialog-gap', fallback: '1.25rem', description: 'Room between header, body and footer' },
    duration: { variable: '--rfr-dialog-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long it takes to appear' },
    'title-gap': { variable: '--rfr-dialog-title-gap', fallback: '0.375rem', description: 'Room between the title and the description' },
    'title-fg': { variable: '--rfr-dialog-title-fg', fallback: 'inherit', description: 'Title' },
    'title-font-size': { variable: '--rfr-dialog-title-font-size', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-dialog-title-font-weight', fallback: '600', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-dialog-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description' },
    'description-font-size': { variable: '--rfr-dialog-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'footer-gap': { variable: '--rfr-dialog-footer-gap', fallback: '0.5rem', description: 'Room between the buttons' },
  },
}

export const overlayStyles =
  'fixed inset-0 z-50 bg-[var(--rfr-dialog-overlay-bg,hsl(var(--overlay,var(--neutral-foreground,0_0%_0%))/var(--overlay-opacity,0.5)))] transition-opacity duration-[var(--rfr-dialog-duration,var(--transition-duration,150ms))] ease-out starting:opacity-0 motion-reduce:transition-none'

/**
 * The size, padding and scrolling have no specificity (`:where()`), so a class
 * passed to the panel always wins over them. A panel that asks for the full
 * height with `h-full` also gets all of it.
 */
export const dialogContentVariants = cva({
  base: 'fixed left-1/2 top-1/2 z-50 grid -translate-x-1/2 -translate-y-1/2 [:where(&)]:w-[calc(100%-2*var(--rfr-dialog-margin,1rem))] [:where(&)]:max-w-[var(--rfr-dialog-width,32rem)] [:where(&:not(.h-full))]:max-h-[calc(100dvh-2*var(--rfr-dialog-margin,1rem))] [:where(&)]:gap-[var(--rfr-dialog-gap,1.25rem)] [:where(&)]:overflow-y-auto [:where(&)]:px-[var(--rfr-dialog-padding-x,var(--card-padding,1.5rem))] [:where(&)]:py-[var(--rfr-dialog-padding-y,var(--card-padding,1.5rem))] overscroll-contain rounded-[var(--rfr-dialog-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-dialog-border-width,var(--border-width,1px))] border-solid border-[color:var(--rfr-dialog-border,hsl(var(--border)))] bg-[var(--rfr-dialog-bg,hsl(var(--popover)))] text-[color:var(--rfr-dialog-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-dialog-shadow,var(--dialog-shadow,var(--shadow-lg)))] outline-none transition-[opacity,scale] duration-[var(--rfr-dialog-duration,var(--transition-duration,150ms))] ease-out starting:scale-[0.98] starting:opacity-0 motion-reduce:transition-none',
})

export const dialogHeaderStyles = 'flex min-w-0 flex-col gap-[var(--rfr-dialog-title-gap,0.375rem)] text-center sm:text-start'

/** Buttons side by side, or one above the other with the main one first where there is no room. */
export const dialogFooterStyles =
  'flex flex-col-reverse gap-[var(--rfr-dialog-footer-gap,0.5rem)] sm:flex-row sm:flex-wrap sm:justify-end'

export const dialogTitleStyles =
  'text-[length:var(--rfr-dialog-title-font-size,var(--font-size-lg,1.125rem))] [font-weight:var(--rfr-dialog-title-font-weight,600)] leading-tight tracking-tight text-balance break-words text-[color:var(--rfr-dialog-title-fg,inherit)]'

export const dialogDescriptionStyles =
  'text-[length:var(--rfr-dialog-description-font-size,var(--font-size-sm,0.875rem))] leading-normal text-pretty break-words text-[color:var(--rfr-dialog-description-fg,hsl(var(--muted-foreground)))]'
