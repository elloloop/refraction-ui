import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

export interface SkipToContentAPI {
  dataAttributes: Record<string, string>
}

export function createSkipToContent(): SkipToContentAPI {
  return { dataAttributes: { 'data-slot': 'skip-to-content' } }
}

/** Every custom property a skip link reads. A brand sets any of them; each falls back to the theme's tokens. */
export const skipToContentTokens: TokenContract = {
  name: 'skip-to-content',
  tokens: {
    bg: { variable: '--rfr-skip-to-content-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-skip-to-content-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    border: { variable: '--rfr-skip-to-content-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-skip-to-content-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-skip-to-content-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners' },
    ring: { variable: '--rfr-skip-to-content-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    shadow: { variable: '--rfr-skip-to-content-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow' },
    offset: { variable: '--rfr-skip-to-content-offset', fallback: '1rem', description: 'Distance from the corner of the window' },
    height: { variable: '--rfr-skip-to-content-height', fallback: 'var(--input-height,2.5rem)', description: 'Least height' },
    'padding-x': { variable: '--rfr-skip-to-content-padding-x', fallback: '1rem', description: 'Room left and right' },
    'font-size': { variable: '--rfr-skip-to-content-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-skip-to-content-font-weight', fallback: '500', description: 'Weight of the text' },
    duration: { variable: '--rfr-skip-to-content-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to slide in' },
  },
}

/**
 * Waits above the window by its own height, however tall a brand or a large
 * text size makes it, and slides in while it has the focus.
 */
export const skipToContentVariants = cva({
  base: [
    'fixed start-[var(--rfr-skip-to-content-offset,1rem)] top-[var(--rfr-skip-to-content-offset,1rem)] z-[100] inline-flex min-h-[var(--rfr-skip-to-content-height,var(--input-height,2.5rem))] max-w-[calc(100%-2*var(--rfr-skip-to-content-offset,1rem))] items-center px-[var(--rfr-skip-to-content-padding-x,1rem)] py-1.5',
    '-translate-y-[calc(100%+2*var(--rfr-skip-to-content-offset,1rem))] transition-transform duration-[var(--rfr-skip-to-content-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus:translate-y-0',
    'rounded-[var(--rfr-skip-to-content-radius,var(--button-radius,calc(var(--radius)-2px)))] border-solid border-[length:var(--rfr-skip-to-content-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-skip-to-content-border,hsl(var(--border)))] bg-[var(--rfr-skip-to-content-bg,hsl(var(--popover)))]',
    'text-[length:var(--rfr-skip-to-content-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-skip-to-content-font-weight,500)] text-[color:var(--rfr-skip-to-content-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-skip-to-content-shadow,var(--dropdown-shadow,var(--shadow-md)))]',
    'focus:[outline:2px_solid_var(--rfr-skip-to-content-ring,hsl(var(--ring)))] focus:[outline-offset:2px]',
  ].join(' '),
})
