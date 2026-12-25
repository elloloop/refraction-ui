import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonVariants } from '@refraction-ui/button'

/**
 * Every custom property a sandbox frame reads. A brand sets any of them; each falls back to the theme's tokens.
 * The ones that shape the document inside are passed into it (see `SANDBOX_FRAME_THEME_TOKENS`).
 */
export const sandboxFrameTokens: TokenContract = {
  name: 'sandbox-frame',
  tokens: {
    bg: { variable: '--rfr-sandbox-frame-bg', fallback: 'hsl(var(--background))', description: 'Fill of the frame and of the document inside' },
    fg: { variable: '--rfr-sandbox-frame-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the document inside' },
    'link-fg': { variable: '--rfr-sandbox-frame-link-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links of the document inside' },
    'font-size': { variable: '--rfr-sandbox-frame-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the document inside' },
    padding: { variable: '--rfr-sandbox-frame-padding', fallback: '1rem', description: 'Room around the document inside' },
    border: { variable: '--rfr-sandbox-frame-border', fallback: 'hsl(var(--border))', description: 'Outline, the line above the footer, and rules of the document inside' },
    'border-width': { variable: '--rfr-sandbox-frame-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-sandbox-frame-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-sandbox-frame-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-sandbox-frame-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring around the frame' },
    duration: { variable: '--rfr-sandbox-frame-duration', fallback: 'var(--transition-duration,200ms)', description: 'Time the frame takes to grow, shrink or appear' },
    'loading-bg': { variable: '--rfr-sandbox-frame-loading-bg', fallback: 'hsl(var(--background))', description: 'Fill while the document loads' },
    'loading-fg': { variable: '--rfr-sandbox-frame-loading-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Spinner and text while the document loads' },
    'message-font-size': { variable: '--rfr-sandbox-frame-message-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the loading and the error message' },
    'error-bg': { variable: '--rfr-sandbox-frame-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill once the document was stopped' },
    'error-fg': { variable: '--rfr-sandbox-frame-error-fg', fallback: 'hsl(var(--foreground))', description: 'Text once the document was stopped' },
    'error-padding': { variable: '--rfr-sandbox-frame-error-padding', fallback: '1rem', description: 'Room around the error message' },
    'footer-bg': { variable: '--rfr-sandbox-frame-footer-bg', fallback: 'hsl(var(--background))', description: 'Fill behind “Show more”' },
    'footer-padding': { variable: '--rfr-sandbox-frame-footer-padding', fallback: '0.25rem', description: 'Room around “Show more”' },
  },
}

/** Outer container. It draws the focus ring for the iframe, whose own corners it cuts off. */
export const sandboxFrameClass = [
  'relative w-full overflow-hidden rounded-[var(--rfr-sandbox-frame-radius,var(--card-radius,var(--radius)))]',
  'border-solid border-[length:var(--rfr-sandbox-frame-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-sandbox-frame-border,hsl(var(--border)))]',
  'bg-[var(--rfr-sandbox-frame-bg,hsl(var(--background)))] text-[color:var(--rfr-sandbox-frame-fg,hsl(var(--foreground)))]',
  '[box-shadow:var(--rfr-sandbox-frame-shadow,none)]',
  '[&:has(iframe:focus-visible)]:[outline:2px_solid_var(--rfr-sandbox-frame-ring,hsl(var(--ring)))] [&:has(iframe:focus-visible)]:[outline-offset:2px]',
].join(' ')

/** Box that carries the resolved height; the iframe and overlays fill it. */
export const sandboxFrameViewportClass =
  'relative w-full transition-[height] duration-[var(--rfr-sandbox-frame-duration,var(--transition-duration,200ms))] motion-reduce:transition-none'

/**
 * The iframe itself. It stays in the tab order (keyboard users can scroll a
 * fixed-height frame); the container shows its focus ring. While loading it is
 * transparent beneath the loading overlay.
 */
export const sandboxFrameIframeVariants = cva({
  base: 'block h-full w-full border-0 bg-transparent transition-opacity duration-[var(--rfr-sandbox-frame-duration,var(--transition-duration,200ms))] motion-reduce:transition-none focus-visible:[outline:none]',
  variants: {
    state: {
      loading: 'opacity-0',
      ready: 'opacity-100',
      error: 'opacity-0',
    },
  },
  defaultVariants: {
    state: 'loading',
  },
})

/** Loading overlay covering the viewport. */
export const sandboxFrameLoadingClass =
  'absolute inset-0 flex items-center justify-center gap-2 bg-[var(--rfr-sandbox-frame-loading-bg,hsl(var(--background)))] text-[length:var(--rfr-sandbox-frame-message-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-sandbox-frame-loading-fg,hsl(var(--muted-foreground)))]'

/** Decorative spinner next to the loading text; stops under reduced motion. */
export const sandboxFrameSpinnerClass =
  'size-4 shrink-0 rounded-full border-2 border-current border-t-transparent animate-spin motion-reduce:animate-none'

/** Error panel: a text message (never colour alone), and the reload action at its end or, when narrow, below it. */
export const sandboxFrameErrorClass =
  'flex flex-wrap items-center justify-between gap-x-4 gap-y-3 bg-[var(--rfr-sandbox-frame-error-bg,hsl(var(--destructive-text,var(--destructive))/0.08))] p-[var(--rfr-sandbox-frame-error-padding,1rem)] text-[length:var(--rfr-sandbox-frame-message-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-sandbox-frame-error-fg,hsl(var(--foreground)))]'

/** Footer row holding the expand / collapse control. */
export const sandboxFrameFooterClass =
  'flex justify-center border-t border-solid border-[color:var(--rfr-sandbox-frame-border,hsl(var(--border)))] bg-[var(--rfr-sandbox-frame-footer-bg,hsl(var(--background)))] p-[var(--rfr-sandbox-frame-footer-padding,0.25rem)]'

/** The expand / collapse action: composed from Button, with a 44px minimum target. */
export const sandboxFrameActionClass = [buttonVariants({ variant: 'ghost', size: 'default' }), 'min-h-11'].join(' ')

/** The reload action, the only way on from an error, so it has an outline. */
export const sandboxFrameReloadClass = [buttonVariants({ variant: 'outline', size: 'default' }), 'min-h-11'].join(' ')
