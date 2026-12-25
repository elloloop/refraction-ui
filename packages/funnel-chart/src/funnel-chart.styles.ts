import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the funnel reads. A brand sets any of them; each falls back to the theme's tokens. */
export const funnelChartTokens: TokenContract = {
  name: 'funnel-chart',
  tokens: {
    bg: { variable: '--rfr-funnel-chart-bg', fallback: 'hsl(var(--card))', description: 'Fill of a step behind its bar' },
    border: { variable: '--rfr-funnel-chart-border', fallback: 'hsl(var(--border))', description: 'Outline of a step' },
    'border-width': { variable: '--rfr-funnel-chart-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Thickness of the outline' },
    radius: { variable: '--rfr-funnel-chart-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a step' },
    'padding-x': { variable: '--rfr-funnel-chart-padding-x', fallback: '1rem', description: 'Room left and right in a step' },
    'padding-y': { variable: '--rfr-funnel-chart-padding-y', fallback: '0.75rem', description: 'Room above and below in a step' },
    gap: { variable: '--rfr-funnel-chart-gap', fallback: '0.75rem', description: 'Room between number, name and figures' },
    'bar-bg': { variable: '--rfr-funnel-chart-bar-bg', fallback: 'hsl(var(--primary)/0.15)', description: 'Bar of a step' },
    'bar-border': { variable: '--rfr-funnel-chart-bar-border', fallback: 'hsl(var(--primary))', description: 'Line at the end of the bar' },
    'bar-border-width': { variable: '--rfr-funnel-chart-bar-border-width', fallback: '0px', description: 'Thickness of the line at the end of the bar' },
    'icon-fg': { variable: '--rfr-funnel-chart-icon-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Number of a step' },
    'label-fg': { variable: '--rfr-funnel-chart-label-fg', fallback: 'hsl(var(--foreground))', description: 'Name of a step' },
    'label-font-size': { variable: '--rfr-funnel-chart-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name' },
    'label-font-weight': { variable: '--rfr-funnel-chart-label-font-weight', fallback: '600', description: 'Weight of the name' },
    'value-fg': { variable: '--rfr-funnel-chart-value-fg', fallback: 'hsl(var(--foreground))', description: 'Count of a step' },
    'value-font-size': { variable: '--rfr-funnel-chart-value-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the count' },
    'value-font-weight': { variable: '--rfr-funnel-chart-value-font-weight', fallback: '600', description: 'Weight of the count' },
    'note-fg': { variable: '--rfr-funnel-chart-note-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description, share, and what a step gained' },
    'note-font-size': { variable: '--rfr-funnel-chart-note-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the number, the description, the share and what is between two steps' },
    'conversion-fg': { variable: '--rfr-funnel-chart-conversion-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'How many continued' },
    'dropped-fg': { variable: '--rfr-funnel-chart-dropped-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'How many were lost' },
  },
}

/** Token-class styles for FunnelChart; no colour literals. */
export const funnelChartClasses = {
  root: 'm-0 grid list-none p-0',
  bar: 'relative flex items-center gap-[var(--rfr-funnel-chart-gap,0.75rem)] overflow-hidden rounded-[var(--rfr-funnel-chart-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-funnel-chart-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-funnel-chart-border,hsl(var(--border)))] bg-[var(--rfr-funnel-chart-bg,hsl(var(--card)))] px-[var(--rfr-funnel-chart-padding-x,1rem)] py-[var(--rfr-funnel-chart-padding-y,0.75rem)] [background-clip:padding-box]',
  /** No line at its end unless a brand asks: on a short bar it would run through the text. */
  fill: 'absolute inset-y-0 start-0 border-0 border-e-[length:var(--rfr-funnel-chart-bar-border-width,0px)] border-solid border-[color:var(--rfr-funnel-chart-bar-border,hsl(var(--primary)))] bg-[var(--rfr-funnel-chart-bar-bg,hsl(var(--primary)/0.15))]',
  /** Which step it is. No icon: a chevron looked like a row that opens. */
  number:
    'relative min-w-4 shrink-0 text-center text-[length:var(--rfr-funnel-chart-note-font-size,var(--font-size-xs,0.75rem))] font-semibold leading-snug tabular-nums text-[color:var(--rfr-funnel-chart-icon-fg,hsl(var(--primary-text,var(--primary))))]',
  text: 'relative grid min-w-0 flex-1 gap-0.5 [overflow-wrap:anywhere]',
  label:
    'text-[length:var(--rfr-funnel-chart-label-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-funnel-chart-label-font-weight,600)] leading-snug text-[color:var(--rfr-funnel-chart-label-fg,hsl(var(--foreground)))]',
  description:
    'text-[length:var(--rfr-funnel-chart-note-font-size,var(--font-size-xs,0.75rem))] leading-snug text-[color:var(--rfr-funnel-chart-note-fg,hsl(var(--muted-foreground)))]',
  figure: 'relative grid shrink-0 gap-0.5 whitespace-nowrap text-end tabular-nums',
  value:
    'text-[length:var(--rfr-funnel-chart-value-font-size,var(--font-size-base,1rem))] [font-weight:var(--rfr-funnel-chart-value-font-weight,600)] leading-snug text-[color:var(--rfr-funnel-chart-value-fg,hsl(var(--foreground)))]',
  share:
    'text-[length:var(--rfr-funnel-chart-note-font-size,var(--font-size-xs,0.75rem))] leading-snug text-[color:var(--rfr-funnel-chart-note-fg,hsl(var(--muted-foreground)))]',
  /** Starts under the name of the step: past the padding, the number and the gap. */
  transition:
    'py-2 pe-[var(--rfr-funnel-chart-padding-x,1rem)] ps-[calc(var(--rfr-funnel-chart-border-width,max(1px,var(--border-width,1px)))+var(--rfr-funnel-chart-padding-x,1rem)+1rem+var(--rfr-funnel-chart-gap,0.75rem))] text-[length:var(--rfr-funnel-chart-note-font-size,var(--font-size-xs,0.75rem))] leading-snug tabular-nums text-[color:var(--rfr-funnel-chart-note-fg,hsl(var(--muted-foreground)))]',
  /** Clips the dot in front of the loss where that wraps to a line of its own. */
  figures: 'flex flex-wrap gap-x-5 overflow-x-clip',
  separator: 'absolute -start-3 font-normal text-[color:var(--rfr-funnel-chart-note-fg,hsl(var(--muted-foreground)))]',
  conversion: 'font-medium text-[color:var(--rfr-funnel-chart-conversion-fg,hsl(var(--success-text,var(--success))))]',
  dropped: 'relative font-medium text-[color:var(--rfr-funnel-chart-dropped-fg,hsl(var(--destructive-text,var(--destructive))))]',
  /** In place of `dropped` where the next step is as large or larger. */
  gained: 'relative font-medium',
} as const
