import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the gauge reads. A brand sets any of them; each falls
 * back to the theme's tokens. The text sizes are in the units of the drawing,
 * which grows and shrinks as a whole with the size of the gauge.
 */
export const radialGaugeTokens: TokenContract = {
  name: 'radial-gauge',
  tokens: {
    size: { variable: '--rfr-radial-gauge-size', fallback: '7.5rem', description: 'Diameter, medium' },
    'size-sm': { variable: '--rfr-radial-gauge-size-sm', fallback: '5rem', description: 'Diameter, small' },
    'size-lg': { variable: '--rfr-radial-gauge-size-lg', fallback: '10rem', description: 'Diameter, large' },
    'track-bg': { variable: '--rfr-radial-gauge-track-bg', fallback: 'hsl(var(--muted-foreground)/0.2)', description: 'Ring behind the arc' },
    bg: { variable: '--rfr-radial-gauge-bg', fallback: 'hsl(var(--foreground))', description: 'Arc outside any zone' },
    'success-bg': { variable: '--rfr-radial-gauge-success-bg', fallback: 'hsl(var(--success))', description: 'Arc in a success zone' },
    'warning-bg': { variable: '--rfr-radial-gauge-warning-bg', fallback: 'hsl(var(--warning))', description: 'Arc in a warning zone' },
    'danger-bg': { variable: '--rfr-radial-gauge-danger-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Arc in a danger zone' },
    duration: { variable: '--rfr-radial-gauge-duration', fallback: '300ms', description: 'How long the arc takes to its next value' },
    'label-fg': { variable: '--rfr-radial-gauge-label-fg', fallback: 'hsl(var(--foreground))', description: 'Value or label' },
    'label-font-size': { variable: '--rfr-radial-gauge-label-font-size', fallback: '20px', description: 'Text size of the label, medium' },
    'label-font-size-sm': { variable: '--rfr-radial-gauge-label-font-size-sm', fallback: '14px', description: 'Text size of the label, small' },
    'label-font-size-lg': { variable: '--rfr-radial-gauge-label-font-size-lg', fallback: '26px', description: 'Text size of the label, large' },
    'label-font-weight': { variable: '--rfr-radial-gauge-label-font-weight', fallback: '600', description: 'Weight of the label' },
    'sublabel-fg': { variable: '--rfr-radial-gauge-sublabel-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Second label' },
    'sublabel-font-size': { variable: '--rfr-radial-gauge-sublabel-font-size', fallback: '12px', description: 'Text size of the second label, medium' },
    'sublabel-font-size-sm': { variable: '--rfr-radial-gauge-sublabel-font-size-sm', fallback: '11px', description: 'Text size of the second label, small' },
    'sublabel-font-size-lg': { variable: '--rfr-radial-gauge-sublabel-font-size-lg', fallback: '14px', description: 'Text size of the second label, large' },
  },
}

/**
 * Root SVG element. Its size gives way to a `width` or `height` attribute and,
 * having no specificity, to any class of the caller.
 */
export const radialGaugeRootVariants = cva({
  base: 'inline-block shrink-0',
  variants: {
    size: {
      sm: '[:where(&:not([width],[height]))]:size-[var(--rfr-radial-gauge-size-sm,5rem)]',
      md: '[:where(&:not([width],[height]))]:size-[var(--rfr-radial-gauge-size,7.5rem)]',
      lg: '[:where(&:not([width],[height]))]:size-[var(--rfr-radial-gauge-size-lg,10rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Ring behind the arc: quiet, so that it does not compete with the value. */
export const gaugeTrackClass = 'fill-none [stroke:var(--rfr-radial-gauge-track-bg,hsl(var(--muted-foreground)/0.2))]'

/** Value arc. Its colour comes from {@link gaugeArcToneVariants}. */
export const gaugeArcClass =
  'fill-none transition-[stroke-dashoffset,stroke] duration-[var(--rfr-radial-gauge-duration,300ms)] ease-out motion-reduce:transition-none'

/**
 * Tone variants for the value arc. Adapters combine this with `gaugeArcClass`.
 * `danger` uses the text token: the fill is too dark for a ring in dark themes.
 */
export const gaugeArcToneVariants = cva({
  base: '',
  variants: {
    tone: {
      default: '[stroke:var(--rfr-radial-gauge-bg,hsl(var(--foreground)))]',
      success: '[stroke:var(--rfr-radial-gauge-success-bg,hsl(var(--success)))]',
      warning: '[stroke:var(--rfr-radial-gauge-warning-bg,hsl(var(--warning)))]',
      danger: '[stroke:var(--rfr-radial-gauge-danger-bg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    tone: 'default',
  },
})

/** Center label (primary text) classes. */
export const gaugeLabelClass =
  'fill-[var(--rfr-radial-gauge-label-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-radial-gauge-label-font-weight,600)] tabular-nums'

/** Text size of the label for each size of the gauge. */
export const gaugeLabelSizeVariants = cva({
  base: '',
  variants: {
    size: {
      sm: 'text-[length:var(--rfr-radial-gauge-label-font-size-sm,14px)]',
      md: 'text-[length:var(--rfr-radial-gauge-label-font-size,20px)]',
      lg: 'text-[length:var(--rfr-radial-gauge-label-font-size-lg,26px)]',
    },
  },
  defaultVariants: { size: 'md' },
})

/** Center sub-label (secondary text) classes. */
export const gaugeSublabelClass = 'fill-[var(--rfr-radial-gauge-sublabel-fg,hsl(var(--muted-foreground)))] tabular-nums'

/** Text size of the second label for each size of the gauge. */
export const gaugeSublabelSizeVariants = cva({
  base: '',
  variants: {
    size: {
      sm: 'text-[length:var(--rfr-radial-gauge-sublabel-font-size-sm,11px)]',
      md: 'text-[length:var(--rfr-radial-gauge-sublabel-font-size,12px)]',
      lg: 'text-[length:var(--rfr-radial-gauge-sublabel-font-size-lg,14px)]',
    },
  },
  defaultVariants: { size: 'md' },
})

/** The label's text size in the units of the drawing, which its place is worked out from. */
export const GAUGE_LABEL_FONT_SIZE: Record<'sm' | 'md' | 'lg', number> = {
  sm: 14,
  md: 20,
  lg: 26,
}

/** The same for the second label. */
export const GAUGE_SUBLABEL_FONT_SIZE: Record<'sm' | 'md' | 'lg', number> = {
  sm: 11,
  md: 12,
  lg: 14,
}
