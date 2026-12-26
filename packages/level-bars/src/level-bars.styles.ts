import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { LevelBarsColor } from './level-bars.js'

/** Every custom property level bars read. A brand sets any of them; each falls back to the theme's tokens. */
export const levelBarsTokens: TokenContract = {
  name: 'level-bars',
  tokens: {
    bg: { variable: '--rfr-level-bars-bg', fallback: 'hsl(var(--primary))', description: 'Bars, primary' },
    'foreground-bg': { variable: '--rfr-level-bars-foreground-bg', fallback: 'hsl(var(--foreground))', description: 'Bars, foreground' },
    'success-bg': { variable: '--rfr-level-bars-success-bg', fallback: 'hsl(var(--success))', description: 'Bars, success' },
    'destructive-bg': { variable: '--rfr-level-bars-destructive-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Bars, destructive' },
    'warning-bg': { variable: '--rfr-level-bars-warning-bg', fallback: 'hsl(var(--warning))', description: 'Bars, warning' },
    'info-bg': { variable: '--rfr-level-bars-info-bg', fallback: 'hsl(var(--info))', description: 'Bars, info' },
    'pending-bg': { variable: '--rfr-level-bars-pending-bg', fallback: 'hsl(var(--pending))', description: 'Bars, pending' },
    'neutral-bg': { variable: '--rfr-level-bars-neutral-bg', fallback: 'hsl(var(--neutral))', description: 'Bars, neutral' },
    'muted-bg': { variable: '--rfr-level-bars-muted-bg', fallback: 'hsl(var(--muted-foreground))', description: 'Bars, muted' },
    radius: { variable: '--rfr-level-bars-radius', fallback: 'var(--radius-pill,9999px)', description: 'Ends of a bar' },
    duration: { variable: '--rfr-level-bars-duration', fallback: '100ms', description: 'How long a live bar takes to its next height' },
  },
}

/**
 * Fill class per colour token. `muted` uses the muted *foreground* token: the
 * `muted` surface token is a background tint too faint to read as a bar.
 * `destructive` uses the *text* token: the fill is too dark for a thin bar in
 * dark themes.
 */
export const levelBarsColorClasses: Record<LevelBarsColor, string> = {
  primary: 'bg-[var(--rfr-level-bars-bg,hsl(var(--primary)))]',
  foreground: 'bg-[var(--rfr-level-bars-foreground-bg,hsl(var(--foreground)))]',
  success: 'bg-[var(--rfr-level-bars-success-bg,hsl(var(--success)))]',
  destructive: 'bg-[var(--rfr-level-bars-destructive-bg,hsl(var(--destructive-text,var(--destructive))))]',
  warning: 'bg-[var(--rfr-level-bars-warning-bg,hsl(var(--warning)))]',
  info: 'bg-[var(--rfr-level-bars-info-bg,hsl(var(--info)))]',
  pending: 'bg-[var(--rfr-level-bars-pending-bg,hsl(var(--pending)))]',
  neutral: 'bg-[var(--rfr-level-bars-neutral-bg,hsl(var(--neutral)))]',
  muted: 'bg-[var(--rfr-level-bars-muted-bg,hsl(var(--muted-foreground)))]',
}

/** Root box. Its px width and height come from the geometry, set inline. */
export const levelBarsVariants = cva({
  base: 'relative inline-block shrink-0 align-middle',
})

/**
 * One bar, absolutely placed from its rect. `animated` eases height changes
 * between live samples; `motion-reduce:transition-none` drops that easing so
 * under reduced motion each bar snaps straight to its new value. A live bar holds
 * a dot as wide as itself, so a silent meter is a row of dots and not a gap.
 */
export const levelBarsBarVariants = cva({
  base: 'absolute rounded-[var(--rfr-level-bars-radius,var(--radius-pill,9999px))]',
  variants: {
    color: levelBarsColorClasses,
    animated: {
      true: "transition-[height,top] duration-[var(--rfr-level-bars-duration,100ms)] ease-out motion-reduce:transition-none after:absolute after:left-0 after:top-1/2 after:aspect-square after:w-full after:-translate-y-1/2 after:rounded-[inherit] after:[background:inherit] after:content-['']",
      false: '',
    },
  },
  defaultVariants: {
    color: 'primary',
    animated: 'false',
  },
})
