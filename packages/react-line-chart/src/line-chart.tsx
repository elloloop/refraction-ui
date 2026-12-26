import * as React from 'react'
import {
  computeLineChart,
  describeLineChart,
  lineChartClasses as c,
  lineChartIndexAt,
  lineChartMarkers,
  lineChartValueText,
  nextLineChartIndex,
  tooltipRoom,
  DEFAULT_LINE_CHART_WIDTH,
  DEFAULT_LINE_CHART_HEIGHT,
  type LineChartSeries,
} from '@refraction-ui/line-chart'
import { cn } from '@refraction-ui/shared'

export type { LineChartSeries }

export interface LineChartProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children'> {
  /** The series to plot, all on one shared y-scale. */
  series: LineChartSeries[]
  /** One category label per data point. */
  labels: string[]
  /** Accessible name of the chart image (required). */
  ariaLabel: string
  /** Rendered height in px (also the viewBox height). Defaults to 230. */
  height?: number
  /**
   * Fallback width, used for the server render and before the container is
   * measured. On the client the chart measures its container and draws at that
   * width, so text and strokes stay at their authored size. Defaults to 760.
   */
  width?: number
  /** Formats a value in the tooltip and for a screen reader. */
  formatValue?: (value: number) => string
  /** Formats a y-axis tick. Defaults to `formatValue`, or to the round number itself. */
  formatTick?: (value: number) => string
  /** Fill the area under each line. Defaults to on for a single series only. */
  area?: boolean
  /** Show the series legend under the chart. Defaults to true. */
  showLegend?: boolean
  /** Stands for a value that is missing, in the tooltip and for a screen reader. Defaults to a dash. */
  noValueLabel?: string
}

const MARKER_RADIUS = 4

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/**
 * Width of `ref`'s element in CSS px, tracked with a ResizeObserver; `null`
 * until measured (server render, or no ResizeObserver).
 */
function useMeasuredWidth(ref: React.RefObject<HTMLElement | null>): number | null {
  const [measured, setMeasured] = React.useState<number | null>(null)
  useIsomorphicLayoutEffect(() => {
    const node = ref.current
    if (!node || typeof ResizeObserver === 'undefined') return
    const apply = (w: number) => {
      const px = Math.round(w)
      if (px > 0) setMeasured((prev) => (prev === px ? prev : px))
    }
    apply(node.getBoundingClientRect().width)
    const observer = new ResizeObserver((entries) => apply(entries[0]?.contentRect.width ?? 0))
    observer.observe(node)
    return () => observer.disconnect()
  }, [ref])
  return measured
}

/**
 * LineChart — a responsive multi-series line chart on one shared y-scale, with
 * gridlines, category x-labels, a hover/keyboard crosshair + tooltip and a
 * legend. It measures its container and draws at that width (1:1 viewBox), so
 * axis text keeps its authored size in narrow panels.
 * Keyboard: focus the chart, then ←/→/Home/End move between categories and Escape
 * puts the values away.
 */
export const LineChart = React.forwardRef<HTMLDivElement, LineChartProps>(function LineChart(
  {
    series,
    labels,
    ariaLabel,
    height = DEFAULT_LINE_CHART_HEIGHT,
    width: fallbackWidth = DEFAULT_LINE_CHART_WIDTH,
    formatValue,
    formatTick = formatValue,
    area,
    showLegend = true,
    noValueLabel,
    className,
    ...rest
  },
  forwardedRef,
) {
  const rootRef = React.useRef<HTMLDivElement | null>(null)
  const ref = React.useCallback(
    (node: HTMLDivElement | null) => {
      rootRef.current = node
      if (typeof forwardedRef === 'function') forwardedRef(node)
      else if (forwardedRef) forwardedRef.current = node
    },
    [forwardedRef],
  )
  // Draw at the container's real width: a fixed viewBox stretched to a narrow
  // panel would shrink the axis text and the chart height with it.
  const width = useMeasuredWidth(rootRef) ?? fallbackWidth
  const [chosen, setActive] = React.useState<number | null>(null)
  // The labels may have become fewer since.
  const active = chosen !== null && chosen < labels.length ? chosen : null
  const gradientBase = React.useId().replace(/:/g, '')
  const geo = React.useMemo(
    () => computeLineChart({ series, labels, width, height, formatTick }),
    [series, labels, width, height, formatTick],
  )
  const fillArea = area ?? series.length === 1
  const descriptionId = React.useId()

  // A finger does not leave the chart as a mouse does: it touches something else.
  const isOpen = active !== null
  React.useEffect(() => {
    if (!isOpen) return
    const close = (event: Event) => {
      if (!rootRef.current?.contains(event.target as Node)) setActive(null)
    }
    document.addEventListener('pointerdown', close)
    return () => document.removeEventListener('pointerdown', close)
  }, [isOpen])

  const handlePointerMove = (event: React.PointerEvent<SVGSVGElement>) => {
    // A mouse is over one of the columns, and a finger stays with the one it came down on.
    if (event.pointerType === 'mouse') return
    const box = event.currentTarget.getBoundingClientRect()
    setActive(lineChartIndexAt(geo, (event.clientX - box.left) * (box.width ? width / box.width : 1)))
  }

  const handleKeyDown = (event: React.KeyboardEvent<SVGSVGElement>) => {
    // With one of these a key is the browser's: Alt and an arrow go back a page.
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const next = nextLineChartIndex(active, event.key, labels.length)
    if (next === active) return
    event.preventDefault()
    setActive(next)
  }

  return (
    <div ref={ref} className={cn(c.root, className)} data-slot="line-chart" {...rest}>
      <svg
        className={c.svg}
        viewBox={`0 0 ${width} ${height}`}
        style={{ height }}
        role="img"
        aria-label={ariaLabel}
        aria-describedby={descriptionId}
        tabIndex={0}
        onKeyDown={handleKeyDown}
        onPointerMove={handlePointerMove}
        onBlur={() => setActive(null)}
        onMouseLeave={() => setActive(null)}
      >
        <desc id={descriptionId}>{describeLineChart(series, labels, formatValue, noValueLabel)}</desc>
        {geo.ticks.map((t, i) => (
          <g key={i}>
            <line
              className={t.value === 0 ? c.baseline : c.gridline}
              x1={geo.padding.left}
              y1={t.y}
              x2={width - geo.padding.right}
              y2={t.y}
            />
            <text className={c.axis} x={geo.padding.left - 8} y={t.y} dy="0.32em" textAnchor="end">
              {t.label}
            </text>
          </g>
        ))}
        {geo.xLabels.map((l) => (
          <text key={l.index} className={c.axis} x={l.x} y={height - 6} textAnchor={l.anchor}>
            {l.label}
          </text>
        ))}
        {active != null && (
          <line
            className={c.crosshair}
            x1={geo.x(active)}
            y1={geo.plotTop}
            x2={geo.x(active)}
            y2={geo.plotBottom}
          />
        )}
        {geo.paths.map((p, si) => {
          const gid = `${gradientBase}-${si}`
          return (
            <g key={p.id}>
              {fillArea && (
                <>
                  <defs>
                    <linearGradient id={gid} x1="0" y1="0" x2="0" y2="1">
                      {p.fade.map(({ offset, solid }) => (
                        <stop
                          key={offset}
                          className={solid ? c.areaStart : undefined}
                          offset={offset}
                          stopColor={p.color}
                          stopOpacity={solid ? undefined : 0}
                        />
                      ))}
                    </linearGradient>
                  </defs>
                  <path d={p.area} fill={`url(#${gid})`} />
                </>
              )}
              <path
                className={c.line}
                d={p.line}
                fill="none"
                stroke={p.color}
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </g>
          )
        })}
        {geo.paths.map((p) =>
          lineChartMarkers(p, active).map(({ x, y }) => (
            <circle key={`${p.id} ${x}`} className={c.marker} cx={x} cy={y} r={MARKER_RADIUS} fill={p.color} />
          )),
        )}
        {geo.columns.map((col) => (
          <rect
            key={col.index}
            data-index={col.index}
            x={col.x}
            y={0}
            width={col.width}
            height={height}
            fill="transparent"
            onMouseEnter={() => setActive(col.index)}
          />
        ))}
      </svg>
      {active != null && (
        <div className={c.tooltipRoom} style={tooltipRoom(geo, active)}>
          <div className={c.tooltip} role="status">
            <div className={c.tooltipLabel}>{labels[active]}</div>
            {series.map((s, si) => (
              <div key={s.id} className={c.tooltipRow}>
                <i className={c.legendSwatch} style={{ background: geo.paths[si].color }} aria-hidden="true" />
                <span className={c.tooltipName}>{s.name}</span>
                <span className={c.tooltipValue}>{lineChartValueText(s, active, formatValue, noValueLabel)}</span>
              </div>
            ))}
          </div>
        </div>
      )}
      {showLegend && (
        <div className={c.legend}>
          {series.map((s, si) => (
            <span key={s.id} className={c.legendItem}>
              <i className={c.legendSwatch} style={{ background: geo.paths[si].color }} aria-hidden="true" />
              {s.name}
            </span>
          ))}
        </div>
      )}
    </div>
  )
})
