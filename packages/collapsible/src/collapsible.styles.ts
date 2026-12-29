import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the collapsible reads. A brand sets any of them; each falls back to the theme's tokens. */
export const collapsibleTokens: TokenContract = {
  name: 'collapsible',
  tokens: {
    ring: { variable: '--rfr-collapsible-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the trigger' },
    duration: { variable: '--rfr-collapsible-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the content takes to open' },
    'trigger-bg-hover': { variable: '--rfr-collapsible-trigger-bg-hover', fallback: 'transparent', description: 'Fill of the trigger under the pointer' },
    'trigger-radius': { variable: '--rfr-collapsible-trigger-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the trigger, seen on its fill and its focus ring' },
    'disabled-opacity': { variable: '--rfr-collapsible-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled trigger' },
  },
}

/**
 * The trigger. How it looks is up to what is put on it, so nothing here weighs
 * more than one class: `:where()` counts for nothing.
 */
export const collapsibleTriggerVariants = cva({
  base: '[:where(&)]:cursor-pointer [:where(&)]:rounded-[var(--rfr-collapsible-trigger-radius,calc(var(--radius)-2px))] [:where(&)]:text-start [:where(&:enabled:hover)]:bg-[var(--rfr-collapsible-trigger-bg-hover,transparent)] [:where(&:focus-visible)]:[outline-offset:2px] [:where(&:focus-visible)]:[outline:2px_solid_var(--rfr-collapsible-ring,hsl(var(--ring)))] [:where(&:disabled)]:cursor-not-allowed [:where(&:disabled)]:opacity-[var(--rfr-collapsible-disabled-opacity,var(--disabled-opacity,0.5))]',
})

/**
 * The content. It opens from nothing to its own height, which a browser that
 * cannot animate to `auto` shows as a fade. Only content opened on the page
 * (`data-moved`) moves: what is open from the start is just there.
 */
export const collapsibleContentVariants = cva({
  base: 'overflow-hidden transition-[height,opacity,display] duration-[var(--rfr-collapsible-duration,var(--transition-duration,150ms))] ease-out [interpolate-size:allow-keywords] [transition-behavior:allow-discrete] motion-reduce:transition-none [&[hidden]]:hidden [&[hidden]]:h-0 [&[hidden]]:opacity-0',
  variants: {
    state: {
      open: 'data-[moved=true]:[@starting-style]:h-0 data-[moved=true]:[@starting-style]:opacity-0',
      closed: 'h-0 opacity-0',
    },
  },
  defaultVariants: {
    state: 'closed',
  },
})
