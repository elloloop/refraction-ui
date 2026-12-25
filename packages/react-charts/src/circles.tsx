import * as React from 'react'
import {
  chartsClasses,
  createLinearScale,
  computeDomain,
  formatChartValue,
  markAttributes,
  DEFAULT_SERIES_COLOR,
} from '@refraction-ui/charts'
import { usePlot } from './chart-context.js'

export interface CirclesProps<T = unknown> {
  data: T[]
  cx: (d: T) => number
  cy: (d: T) => number
  /**
   * The least and the greatest value of the plot; those of the data by default.
   * Set it to end the axis on a round number, or for two series on one scale.
   */
  yDomain?: [number, number]
  r?: number
  /** Any CSS colour. The theme's first chart colour by default. */
  fill?: string
  /** What the points are of, where a chart has more than one series. It is said with their values. */
  name?: string
  /** What a point is the value of; the number of `cx` by default. */
  label?: (d: T) => string
  /** What a value says beside its point and to a screen reader. */
  formatValue?: (value: number) => string
  className?: string
}

export function Circles<T>({
  data,
  cx,
  cy,
  yDomain,
  r = 4,
  fill = DEFAULT_SERIES_COLOR,
  name,
  label = (d) => formatChartValue(cx(d)),
  formatValue = formatChartValue,
  className,
}: CirclesProps<T>) {
  const { width, height, transform } = usePlot()
  const xScale = createLinearScale(computeDomain(data.map(cx)), [0, width])
  const yScale = createLinearScale(yDomain ?? computeDomain(data.map(cy)), [height, 0])

  return (
    <g className={className} transform={transform}>
      {data.map((d, i) => {
        const x = xScale(cx(d))
        const y = yScale(cy(d))
        const mark = { x, y, reachX: r, reachY: r, name, label: label(d), value: formatValue(cy(d)) }
        return <circle key={i} className={chartsClasses.point} cx={x} cy={y} r={r} fill={fill} {...markAttributes(mark)} />
      })}
    </g>
  )
}
