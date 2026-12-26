import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a chart reads. A brand sets any of them; each falls
 * back to the theme's tokens. The colours of the data are the theme's
 * `--chart-1` to `--chart-5`: set those on the chart, or pass `fill`, `stroke`
 * or `colors`.
 */
export const chartsTokens: TokenContract = {
  name: 'charts',
  tokens: {
    'axis-fg': { variable: '--rfr-charts-axis-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text along the axes' },
    'axis-font-size': { variable: '--rfr-charts-axis-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size along the axes' },
    'axis-border': { variable: '--rfr-charts-axis-border', fallback: 'hsl(var(--muted-foreground)/0.35)', description: 'Zero line and tick marks' },
    'grid-border': { variable: '--rfr-charts-grid-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Gridlines' },
    'border-width': { variable: '--rfr-charts-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Thickness of gridlines, zero line, tick marks and the outline of the tooltip' },
    'bar-radius': { variable: '--rfr-charts-bar-radius', fallback: 'min(4px,var(--radius,4px))', description: 'Corners at the far end of a bar' },
    'line-width': { variable: '--rfr-charts-line-width', fallback: '2px', description: 'Thickness of a line without its own strokeWidth' },
    'area-opacity': { variable: '--rfr-charts-area-opacity', fallback: '0.16', description: 'How solid the area right under a line is' },
    'point-border': { variable: '--rfr-charts-point-border', fallback: 'hsl(var(--card))', description: 'Ring around a point, the colour of what is behind the chart' },
    'point-border-width': { variable: '--rfr-charts-point-border-width', fallback: '2px', description: 'Thickness of the ring around a point' },
    'empty-bg': { variable: '--rfr-charts-empty-bg', fallback: 'hsl(var(--muted))', description: 'Disc of a pie, or ring, with nothing to show' },
    ring: { variable: '--rfr-charts-ring', fallback: 'hsl(var(--ring))', description: 'Outline of a chart when focused by keyboard' },
    'tooltip-bg': { variable: '--rfr-charts-tooltip-bg', fallback: 'hsl(var(--popover))', description: 'Fill of the tooltip' },
    'tooltip-fg': { variable: '--rfr-charts-tooltip-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Label and value in the tooltip' },
    'tooltip-name-fg': { variable: '--rfr-charts-tooltip-name-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name of the series in the tooltip' },
    'tooltip-border': { variable: '--rfr-charts-tooltip-border', fallback: 'hsl(var(--border))', description: 'Outline of the tooltip' },
    'tooltip-radius': { variable: '--rfr-charts-tooltip-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the tooltip' },
    'tooltip-shadow': { variable: '--rfr-charts-tooltip-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow of the tooltip' },
    'tooltip-font-size': { variable: '--rfr-charts-tooltip-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the tooltip' },
    'tooltip-padding-x': { variable: '--rfr-charts-tooltip-padding-x', fallback: '0.625rem', description: 'Room left and right in the tooltip' },
    'tooltip-padding-y': { variable: '--rfr-charts-tooltip-padding-y', fallback: '0.5rem', description: 'Room above and below in the tooltip' },
  },
}

/** Token-class styles for the charts. */
export const chartsClasses = {
  /** Draws at its own size, and is narrower in a narrower container. */
  svg: 'block h-auto max-w-full overflow-visible rounded-[calc(var(--radius)-2px)] focus-visible:[outline:2px_solid_var(--rfr-charts-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  /** From left to right on every page: in one that goes the other way, the end of a text would be its left side. */
  axisText:
    'fill-[var(--rfr-charts-axis-fg,hsl(var(--muted-foreground)))] text-[length:var(--rfr-charts-axis-font-size,var(--font-size-xs,0.75rem))] tabular-nums [direction:ltr]',
  axisLine:
    '[stroke:var(--rfr-charts-axis-border,hsl(var(--muted-foreground)/0.35))] [stroke-width:var(--rfr-charts-border-width,max(1px,var(--border-width,1px)))] [shape-rendering:crispEdges]',
  gridLine:
    '[stroke:var(--rfr-charts-grid-border,hsl(var(--border-subtle,var(--border))))] [stroke-width:var(--rfr-charts-border-width,max(1px,var(--border-width,1px)))] [shape-rendering:crispEdges]',
  bar: '[clip-path:inset(0_round_var(--rfr-charts-bar-radius,min(4px,var(--radius,4px)))_var(--rfr-charts-bar-radius,min(4px,var(--radius,4px)))_0_0)]',
  /** A bar under the zero line has its free end below. */
  barBelow:
    '[clip-path:inset(0_round_0_0_var(--rfr-charts-bar-radius,min(4px,var(--radius,4px)))_var(--rfr-charts-bar-radius,min(4px,var(--radius,4px))))]',
  /** The names under the bars. An XAxis takes their place, and without a margin under the plot there is none. */
  barLabels: '[svg:has([data-rfr-chart-xaxis])_&]:hidden [[data-rfr-chart-tight]_&]:hidden',
  line: '[stroke-width:var(--rfr-charts-line-width,2px)]',
  /** The wash between a line and zero is most solid at the line, and fades to nothing at zero. */
  areaStart: '[stop-opacity:var(--rfr-charts-area-opacity,0.16)]',
  /** The ring is painted under the fill, so the point keeps its radius. */
  point:
    '[paint-order:stroke] [stroke:var(--rfr-charts-point-border,hsl(var(--card)))] [stroke-width:calc(var(--rfr-charts-point-border-width,2px)*2)]',
  empty: 'fill-[var(--rfr-charts-empty-bg,hsl(var(--muted)))]',
  /** The room beside a mark that its tooltip may take. */
  tooltipRoom: 'pointer-events-none overflow-visible',
  /** Beside the mark, on its right or its left, whichever way the page reads. */
  tooltipAfter: 'mr-auto',
  tooltipBefore: 'ml-auto',
  tooltip:
    'w-fit max-w-full border-solid border-[length:var(--rfr-charts-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-charts-tooltip-border,hsl(var(--border)))] rounded-[var(--rfr-charts-tooltip-radius,calc(var(--radius)-2px))] bg-[var(--rfr-charts-tooltip-bg,hsl(var(--popover)))] px-[var(--rfr-charts-tooltip-padding-x,0.625rem)] py-[var(--rfr-charts-tooltip-padding-y,0.5rem)] text-[length:var(--rfr-charts-tooltip-font-size,var(--font-size-xs,0.75rem))] leading-normal [box-shadow:var(--rfr-charts-tooltip-shadow,var(--dropdown-shadow,var(--shadow-md)))]',
  /** The colour is on the texts, as a swatch may be in the colour of the text around the chart. */
  tooltipLabel: 'mb-1 truncate font-medium text-[color:var(--rfr-charts-tooltip-fg,hsl(var(--popover-foreground)))]',
  tooltipRow: 'flex items-center gap-1.5',
  tooltipSwatch: 'block size-2.5 shrink-0',
  tooltipName: 'me-3 min-w-0 truncate text-[color:var(--rfr-charts-tooltip-name-fg,hsl(var(--muted-foreground)))]',
  tooltipValue: 'ms-auto whitespace-nowrap font-medium tabular-nums text-[color:var(--rfr-charts-tooltip-fg,hsl(var(--popover-foreground)))]',
} as const
