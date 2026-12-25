import * as React from 'react'
import {
  barMark,
  chartsClasses,
  computeBarLabels,
  computeBars,
  formatChartValue,
  markAttributes,
  DEFAULT_SERIES_COLOR,
} from '@refraction-ui/charts'
import type { BarRect, ChartMark } from '@refraction-ui/charts'
import { usePlot } from './chart-context.js'

export interface BarsProps<T = unknown> {
  data: T[]
  /** The name of a bar, which stands under it. */
  x: (d: T) => string
  y: (d: T) => number
  /**
   * The least and the greatest value of the plot, which always holds zero; those
   * of the data by default. Set it to end the axis on a round number.
   */
  yDomain?: [number, number]
  /** Any CSS colour. The theme's first chart colour by default. */
  fill?: string
  /** What the bars are of, where a chart has more than one series. It is said with their values. */
  name?: string
  /** What a value says beside its bar and to a screen reader. */
  formatValue?: (value: number) => string
  /**
   * The names under the bars, as many as fit. An `XAxis` in the chart takes
   * their place, and without a margin under the plot there are none.
   */
  showLabels?: boolean
  className?: string
}

/** The rectangles, square at the zero line and round at their free end. */
export function BarRects({ bars, marks, fill }: { bars: BarRect[]; marks: ChartMark[]; fill: string }) {
  return (
    <>
      {bars.map(({ below, ...rect }, i) => (
        <rect
          key={i}
          className={below ? chartsClasses.barBelow : chartsClasses.bar}
          {...rect}
          fill={fill}
          {...markAttributes(marks[i])}
        />
      ))}
    </>
  )
}

export function Bars<T>({
  data,
  x,
  y,
  yDomain,
  fill = DEFAULT_SERIES_COLOR,
  name,
  formatValue = formatChartValue,
  showLabels = true,
  className,
}: BarsProps<T>) {
  const { width, height, transform } = usePlot()
  const labels = data.map((d) => String(x(d)))
  const values = data.map(y)
  const { bars, baseline } = computeBars(values, width, height, undefined, yDomain)
  const marks = bars.map((bar, i) => barMark(bar, height, { name, label: labels[i], value: formatValue(values[i]) }))

  return (
    <g className={className} transform={transform}>
      <BarRects bars={bars} marks={marks} fill={fill} />
      <line className={chartsClasses.axisLine} x2={width} y1={baseline} y2={baseline} />
      {showLabels && (
        <g className={chartsClasses.barLabels}>
          {computeBarLabels(bars, labels).map(({ position, label }, i) => (
            <text key={i} className={chartsClasses.axisText} x={position} y={height + 6} dy="0.71em" textAnchor="middle">
              {label}
            </text>
          ))}
        </g>
      )}
    </g>
  )
}
