import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { StatusType } from './status-indicator.js'

/** Every custom property a status indicator reads. A brand sets any of them; each falls back to the theme's tokens. */
export const statusIndicatorTokens: TokenContract = {
  name: 'status-indicator',
  tokens: {
    'success-bg': { variable: '--rfr-status-indicator-success-bg', fallback: 'hsl(var(--success))', description: 'Dot, success' },
    'error-bg': { variable: '--rfr-status-indicator-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Dot, error' },
    'warning-bg': { variable: '--rfr-status-indicator-warning-bg', fallback: 'hsl(var(--warning))', description: 'Dot, warning' },
    'info-bg': { variable: '--rfr-status-indicator-info-bg', fallback: 'hsl(var(--info))', description: 'Dot, info' },
    'pending-bg': { variable: '--rfr-status-indicator-pending-bg', fallback: 'hsl(var(--pending))', description: 'Dot, pending' },
    'neutral-bg': { variable: '--rfr-status-indicator-neutral-bg', fallback: 'hsl(var(--neutral))', description: 'Dot, neutral' },
    size: { variable: '--rfr-status-indicator-size', fallback: '0.5rem', description: 'Width and height of the dot' },
    radius: { variable: '--rfr-status-indicator-radius', fallback: '9999px', description: 'Corners of the dot' },
    gap: { variable: '--rfr-status-indicator-gap', fallback: '0.375rem', description: 'Room between dot and label' },
    duration: { variable: '--rfr-status-indicator-duration', fallback: '2s', description: 'Time one pulse takes' },
    fg: { variable: '--rfr-status-indicator-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label' },
    'font-size': { variable: '--rfr-status-indicator-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'font-weight': { variable: '--rfr-status-indicator-font-weight', fallback: '400', description: 'Weight of the label' },
  },
}

export const statusContainerStyles =
  'inline-flex items-center gap-[var(--rfr-status-indicator-gap,0.375rem)]'

// `error` uses the text colour of `destructive`: in a dark theme its fill is a
// maroon made to lie under white words, and as a dot it sinks into the surface.
const statusDotColorClasses: Record<StatusType, string> = {
  success: 'bg-[var(--rfr-status-indicator-success-bg,hsl(var(--success)))]',
  error: 'bg-[var(--rfr-status-indicator-error-bg,hsl(var(--destructive-text,var(--destructive))))]',
  warning: 'bg-[var(--rfr-status-indicator-warning-bg,hsl(var(--warning)))]',
  info: 'bg-[var(--rfr-status-indicator-info-bg,hsl(var(--info)))]',
  pending: 'bg-[var(--rfr-status-indicator-pending-bg,hsl(var(--pending)))]',
  neutral: 'bg-[var(--rfr-status-indicator-neutral-bg,hsl(var(--neutral)))]',
}

const statusDotBase =
  'inline-block shrink-0 size-[var(--rfr-status-indicator-size,0.5rem)] rounded-[var(--rfr-status-indicator-radius,9999px)]'

export const statusDotVariants = cva({
  base: statusDotBase,
  variants: {
    type: statusDotColorClasses,
  },
  defaultVariants: {
    type: 'neutral',
  },
})

export const statusPulseVariants = cva({
  base: `animate-[pulse_var(--rfr-status-indicator-duration,2s)_cubic-bezier(0.4,0,0.6,1)_infinite] motion-reduce:animate-none ${statusDotBase}`,
  variants: {
    type: statusDotColorClasses,
  },
  defaultVariants: {
    type: 'pending',
  },
})

export const statusLabelStyles =
  'min-w-0 leading-5 text-[length:var(--rfr-status-indicator-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-status-indicator-font-weight,400)] text-[color:var(--rfr-status-indicator-fg,hsl(var(--muted-foreground)))]'
