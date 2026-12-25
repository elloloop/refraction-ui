import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { LiveDotColor } from './live-dot.js'

/** Every custom property a live dot reads. A brand sets any of them; each falls back to the theme's tokens. */
export const liveDotTokens: TokenContract = {
  name: 'live-dot',
  tokens: {
    bg: { variable: '--rfr-live-dot-bg', fallback: 'hsl(var(--success))', description: 'Dot and halo, success (the default)' },
    'primary-bg': { variable: '--rfr-live-dot-primary-bg', fallback: 'hsl(var(--primary))', description: 'Dot and halo, primary' },
    'destructive-bg': { variable: '--rfr-live-dot-destructive-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Dot and halo, destructive' },
    'warning-bg': { variable: '--rfr-live-dot-warning-bg', fallback: 'hsl(var(--warning))', description: 'Dot and halo, warning' },
    'info-bg': { variable: '--rfr-live-dot-info-bg', fallback: 'hsl(var(--info))', description: 'Dot and halo, info' },
    'pending-bg': { variable: '--rfr-live-dot-pending-bg', fallback: 'hsl(var(--pending))', description: 'Dot and halo, pending' },
    'neutral-bg': { variable: '--rfr-live-dot-neutral-bg', fallback: 'hsl(var(--neutral))', description: 'Dot and halo, neutral' },
    'muted-bg': { variable: '--rfr-live-dot-muted-bg', fallback: 'hsl(var(--muted-foreground))', description: 'Dot and halo, muted' },
    radius: { variable: '--rfr-live-dot-radius', fallback: '9999px', description: 'Corners' },
    duration: { variable: '--rfr-live-dot-duration', fallback: '1s', description: 'Time one breath of the halo takes' },
    'size-xs': { variable: '--rfr-live-dot-size-xs', fallback: '0.375rem', description: 'Width and height, xs' },
    size: { variable: '--rfr-live-dot-size', fallback: '0.5rem', description: 'Width and height, sm (the default)' },
    'size-md': { variable: '--rfr-live-dot-size-md', fallback: '0.625rem', description: 'Width and height, md' },
    'size-lg': { variable: '--rfr-live-dot-size-lg', fallback: '0.75rem', description: 'Width and height, lg' },
  },
}

/**
 * Fill class per colour token — the single map shared by the dot and its halo
 * so the two can never drift apart. `muted` uses the muted *foreground* token:
 * the `muted` surface token is a background tint too faint to read as a dot.
 * `destructive` uses its text colour: in a dark theme the fill is a maroon that
 * is made to lie under white words, and as a dot it sinks into the surface.
 */
export const liveDotColorClasses: Record<LiveDotColor, string> = {
  primary: 'bg-[var(--rfr-live-dot-primary-bg,hsl(var(--primary)))]',
  success: 'bg-[var(--rfr-live-dot-bg,hsl(var(--success)))]',
  destructive: 'bg-[var(--rfr-live-dot-destructive-bg,hsl(var(--destructive-text,var(--destructive))))]',
  warning: 'bg-[var(--rfr-live-dot-warning-bg,hsl(var(--warning)))]',
  info: 'bg-[var(--rfr-live-dot-info-bg,hsl(var(--info)))]',
  pending: 'bg-[var(--rfr-live-dot-pending-bg,hsl(var(--pending)))]',
  neutral: 'bg-[var(--rfr-live-dot-neutral-bg,hsl(var(--neutral)))]',
  muted: 'bg-[var(--rfr-live-dot-muted-bg,hsl(var(--muted-foreground)))]',
}

/**
 * Root box. It sets the dot's size; the dot and halo fill it. `custom` adds no
 * size class because the adapter applies a rem width/height inline.
 */
export const liveDotVariants = cva({
  base: 'relative inline-flex shrink-0 align-middle',
  variants: {
    size: {
      xs: 'size-[var(--rfr-live-dot-size-xs,0.375rem)]',
      sm: 'size-[var(--rfr-live-dot-size,0.5rem)]',
      md: 'size-[var(--rfr-live-dot-size-md,0.625rem)]',
      lg: 'size-[var(--rfr-live-dot-size-lg,0.75rem)]',
      custom: '',
    },
  },
  defaultVariants: {
    size: 'sm',
  },
})

/** The solid dot, drawn above the halo. */
export const liveDotCoreVariants = cva({
  base: 'relative inline-flex size-full rounded-[var(--rfr-live-dot-radius,9999px)]',
  variants: {
    color: liveDotColorClasses,
  },
  defaultVariants: {
    color: 'success',
  },
})

/**
 * The halo behind the dot while live: it swells and fades. Under
 * `prefers-reduced-motion` the animation stops and the halo holds still
 * as a soft static ring, so "live" still reads differently from a plain dot
 * without any movement.
 */
export const liveDotHaloVariants = cva({
  base: [
    'pointer-events-none absolute inset-0 rounded-[var(--rfr-live-dot-radius,9999px)] opacity-75 animate-[ping_var(--rfr-live-dot-duration,1s)_cubic-bezier(0,0,0.2,1)_infinite]',
    'motion-reduce:animate-none motion-reduce:scale-150 motion-reduce:opacity-40',
  ].join(' '),
  variants: {
    color: liveDotColorClasses,
  },
  defaultVariants: {
    color: 'success',
  },
})
