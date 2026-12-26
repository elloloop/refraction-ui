import * as React from 'react'
import { barMark, computeHistogram, DEFAULT_SERIES_COLOR } from '@refraction-ui/charts'
import type { Margin } from '@refraction-ui/charts'
import { BarRects } from './bars.js'
import { Chart } from './chart.js'
import { usePlot } from './chart-context.js'
import { PlotAxes } from './plot-axes.js'
import type { ChartSvgAttributes } from './svg.js'

export interface HistogramProps extends ChartSvgAttributes {
  data: number[]
  width?: number
  height?: number
  bins?: number
  /** Any CSS colour. The theme's first chart colour by default. */
  fill?: string
  margin?: Partial<Margin>
  className?: string
}

type HistogramPlotProps = Required<Pick<HistogramProps, 'data' | 'bins' | 'fill'>>

export function Histogram({ data, bins = 10, fill = DEFAULT_SERIES_COLOR, ...rest }: HistogramProps) {
  return (
    <Chart {...rest}>
      <HistogramPlot data={data} bins={bins} fill={fill} />
    </Chart>
  )
}

function HistogramPlot({ data, bins: binCount, fill }: HistogramPlotProps) {
  const plot = usePlot()
  const { bars, ranges, counts, xTicks, yTicks } = computeHistogram(data, binCount, plot.width, plot.height, { thin: true })
  const marks = bars.map((bar, i) => barMark(bar, plot.height, { label: ranges[i], value: counts[i] }))

  return (
    <PlotAxes xTicks={xTicks} yTicks={yTicks} {...plot}>
      <BarRects bars={bars} marks={marks} fillOf={() => fill} />
    </PlotAxes>
  )
}
