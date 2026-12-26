import * as React from 'react'
import { chartsClasses, computeLine, formatChartValue, markAttributes } from '@refraction-ui/charts'
import { usePlot } from './chart-context.js'
import { markFill } from './mark-fill.js'
import type { MarkFill } from './mark-fill.js'

export interface CirclesProps<T = unknown> {
  data: T[]
  cx: (d: T) => number
  cy: (d: T) => number
  /**
   * The least and the greatest value across the plot; those of the data by
   * default. Set it where the data covers only a part of the axis.
   */
  xDomain?: [number, number]
  /**
   * The least and the greatest value up the plot; those of the data by default.
   * Set it to end the axis on a round number, or for two series on one scale.
   */
  yDomain?: [number, number]
  r?: number
  /**
   * Any CSS colour, or a function that gives each point its own. The theme's first
   * chart colour by default, also where the function returns undefined.
   */
  fill?: MarkFill<T>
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
  xDomain,
  yDomain,
  r = 4,
  fill,
  name,
  label = (d) => formatChartValue(cx(d)),
  formatValue = formatChartValue,
  className,
}: CirclesProps<T>) {
  const { width, height, transform } = usePlot()
  const { points } = computeLine(data.map(cx), data.map(cy), width, height, { xDomain, yDomain })

  return (
    <g className={className} transform={transform}>
      {data.map((d, i) => {
        const { x, y } = points[i]
        const mark = markAttributes({ x, y, reachX: r, reachY: r, name, label: label(d), value: formatValue(cy(d)) })
        return <circle key={i} className={chartsClasses.point} cx={x} cy={y} r={r} fill={markFill(fill, d, i)} {...mark} />
      })}
    </g>
  )
}
