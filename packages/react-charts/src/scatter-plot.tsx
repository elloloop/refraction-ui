import * as React from 'react'
import { chartsClasses, computeScatter, formatChartValue, markAttributes, DEFAULT_SERIES_COLOR } from '@refraction-ui/charts'
import type { Margin } from '@refraction-ui/charts'
import { Chart } from './chart.js'
import { usePlot } from './chart-context.js'
import { PlotAxes } from './plot-axes.js'
import type { ChartSvgAttributes } from './svg.js'

export interface ScatterPlotProps<T = unknown> extends ChartSvgAttributes {
  data: T[]
  x: (d: T) => number
  y: (d: T) => number
  width?: number
  height?: number
  r?: number
  /** Any CSS colour. The theme's first chart colour by default. */
  fill?: string
  /** What a point stands for. It is said before its two values. */
  label?: (d: T) => string
  margin?: Partial<Margin>
  className?: string
}

type ScatterPointsProps<T> = Pick<ScatterPlotProps<T>, 'data' | 'x' | 'y' | 'label'> & { r: number; fill: string }

export function ScatterPlot<T>({ data, x, y, r = 4, fill = DEFAULT_SERIES_COLOR, label, ...rest }: ScatterPlotProps<T>) {
  return (
    <Chart {...rest}>
      <ScatterPoints data={data} x={x} y={y} r={r} fill={fill} label={label} />
    </Chart>
  )
}

function ScatterPoints<T>({ data, x, y, r, fill, label }: ScatterPointsProps<T>) {
  const plot = usePlot()
  const xs = data.map(x)
  const ys = data.map(y)
  const { points, xTicks, yTicks } = computeScatter(xs, ys, plot.width, plot.height, { thin: true })

  return (
    <PlotAxes xTicks={xTicks} yTicks={yTicks} {...plot}>
      {points.map((point, i) => {
        const value = `${formatChartValue(xs[i])}, ${formatChartValue(ys[i])}`
        const mark = markAttributes({ ...point, reachX: r, reachY: r, label: label?.(data[i]), value })
        return <circle key={i} className={chartsClasses.point} cx={point.x} cy={point.y} r={r} fill={fill} {...mark} />
      })}
    </PlotAxes>
  )
}
