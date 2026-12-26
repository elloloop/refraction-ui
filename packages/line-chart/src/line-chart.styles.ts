import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the line chart reads. A brand sets any of them; each
 * falls back to the theme's tokens. The lines take the theme's `--chart-1` to
 * `--chart-5`, or the `color` of their series.
 */
export const lineChartTokens: TokenContract = {
  name: 'line-chart',
  tokens: {
    ring: { variable: '--rfr-line-chart-ring', fallback: 'hsl(var(--ring))', description: 'Outline of the plot when focused by keyboard' },
    'line-width': { variable: '--rfr-line-chart-line-width', fallback: '2px', description: 'Thickness of a line' },
    'area-opacity': { variable: '--rfr-line-chart-area-opacity', fallback: '0.16', description: 'How solid the area right under a line is' },
    'marker-border': { variable: '--rfr-line-chart-marker-border', fallback: 'hsl(var(--card))', description: 'Ring around a point, the colour of what is behind the chart' },
    'marker-border-width': { variable: '--rfr-line-chart-marker-border-width', fallback: '2px', description: 'Thickness of the ring around a point' },
    'border-width': { variable: '--rfr-line-chart-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Thickness of gridlines, zero line and crosshair' },
    'grid-border': { variable: '--rfr-line-chart-grid-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Gridlines' },
    'baseline-border': { variable: '--rfr-line-chart-baseline-border', fallback: 'hsl(var(--muted-foreground)/0.35)', description: 'Line at zero' },
    'crosshair-border': { variable: '--rfr-line-chart-crosshair-border', fallback: 'hsl(var(--muted-foreground)/0.6)', description: 'Line through the values that are shown' },
    'axis-fg': { variable: '--rfr-line-chart-axis-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text along the axes' },
    'axis-font-size': { variable: '--rfr-line-chart-axis-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size along the axes' },
    'legend-fg': { variable: '--rfr-line-chart-legend-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the legend' },
    'legend-font-size': { variable: '--rfr-line-chart-legend-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the legend' },
    'tooltip-bg': { variable: '--rfr-line-chart-tooltip-bg', fallback: 'hsl(var(--popover))', description: 'Fill of the tooltip' },
    'tooltip-fg': { variable: '--rfr-line-chart-tooltip-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Label and values in the tooltip' },
    'tooltip-name-fg': { variable: '--rfr-line-chart-tooltip-name-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Names of the series in the tooltip' },
    'tooltip-border': { variable: '--rfr-line-chart-tooltip-border', fallback: 'hsl(var(--border))', description: 'Outline of the tooltip' },
    'tooltip-radius': { variable: '--rfr-line-chart-tooltip-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the tooltip' },
    'tooltip-shadow': { variable: '--rfr-line-chart-tooltip-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow of the tooltip' },
    'tooltip-font-size': { variable: '--rfr-line-chart-tooltip-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the tooltip' },
    'tooltip-padding-x': { variable: '--rfr-line-chart-tooltip-padding-x', fallback: '0.625rem', description: 'Room left and right in the tooltip' },
    'tooltip-padding-y': { variable: '--rfr-line-chart-tooltip-padding-y', fallback: '0.5rem', description: 'Room above and below in the tooltip' },
  },
}

/** Token-class styles for LineChart; no colour literals. */
export const lineChartClasses = {
  root: 'relative',
  /** A finger that moves sideways goes along the values; the page scrolls when it moves up or down. */
  svg: 'block w-full touch-pan-y rounded-[calc(var(--radius)-2px)] focus-visible:[outline:2px_solid_var(--rfr-line-chart-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  gridline:
    '[stroke:var(--rfr-line-chart-grid-border,hsl(var(--border-subtle,var(--border))))] [stroke-width:var(--rfr-line-chart-border-width,max(1px,var(--border-width,1px)))] [shape-rendering:crispEdges]',
  /** The gridline at zero. */
  baseline:
    '[stroke:var(--rfr-line-chart-baseline-border,hsl(var(--muted-foreground)/0.35))] [stroke-width:var(--rfr-line-chart-border-width,max(1px,var(--border-width,1px)))] [shape-rendering:crispEdges]',
  /** From left to right on every page: in one that goes the other way, the end of a text would be its left side. */
  axis: 'fill-[var(--rfr-line-chart-axis-fg,hsl(var(--muted-foreground)))] text-[length:var(--rfr-line-chart-axis-font-size,var(--font-size-xs,0.75rem))] tabular-nums [direction:ltr]',
  crosshair:
    '[stroke:var(--rfr-line-chart-crosshair-border,hsl(var(--muted-foreground)/0.6))] [stroke-width:var(--rfr-line-chart-border-width,max(1px,var(--border-width,1px)))] [shape-rendering:crispEdges]',
  line: '[stroke-width:var(--rfr-line-chart-line-width,2px)]',
  areaStart: '[stop-opacity:var(--rfr-line-chart-area-opacity,0.16)]',
  /** The ring is painted under the fill, so the point keeps its size. */
  marker: '[paint-order:stroke] [stroke:var(--rfr-line-chart-marker-border,hsl(var(--card)))] [stroke-width:calc(var(--rfr-line-chart-marker-border-width,2px)*2)]',
  /** The room beside the crosshair that the tooltip may take. */
  tooltipRoom: 'pointer-events-none absolute top-2 z-10 flex rtl:flex-row-reverse',
  tooltip:
    'min-w-0 border-solid border-[length:var(--rfr-line-chart-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-line-chart-tooltip-border,hsl(var(--border)))] rounded-[var(--rfr-line-chart-tooltip-radius,calc(var(--radius)-2px))] bg-[var(--rfr-line-chart-tooltip-bg,hsl(var(--popover)))] px-[var(--rfr-line-chart-tooltip-padding-x,0.625rem)] py-[var(--rfr-line-chart-tooltip-padding-y,0.5rem)] text-[length:var(--rfr-line-chart-tooltip-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-line-chart-tooltip-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-line-chart-tooltip-shadow,var(--dropdown-shadow,var(--shadow-md)))]',
  tooltipLabel: 'mb-1 truncate font-medium',
  tooltipRow: 'flex items-center gap-1.5',
  tooltipName: 'me-3 min-w-0 truncate text-[color:var(--rfr-line-chart-tooltip-name-fg,hsl(var(--muted-foreground)))]',
  tooltipValue: 'ms-auto whitespace-nowrap font-medium tabular-nums',
  legend: 'mt-3 flex flex-wrap gap-x-4 gap-y-1.5',
  legendItem:
    'inline-flex items-center gap-1.5 text-[length:var(--rfr-line-chart-legend-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-line-chart-legend-fg,hsl(var(--muted-foreground)))]',
  /** A piece of the line, beside the name of its series. */
  legendSwatch: 'h-[3px] w-3 shrink-0 rounded-full',
} as const
