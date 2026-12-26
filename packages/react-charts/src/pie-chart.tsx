import * as React from 'react'
import {
  chartsClasses,
  combineDimensions,
  computePie,
  formatChartValue,
  markAttributes,
  seriesOpacity,
  NO_MARGIN,
  SERIES_COLORS,
} from '@refraction-ui/charts'
import { useChartContext, usePlot } from './chart-context.js'
import { ChartSvg } from './svg.js'
import type { ChartSvgAttributes } from './svg.js'

export interface PieChartProps<T = unknown> extends ChartSvgAttributes {
  data: T[]
  value: (d: T) => number
  width?: number
  height?: number
  /** Any CSS colours, in the order of the data. The theme's chart colours by default. */
  colors?: string[]
  /**
   * Radius of a hole in the middle, in px, which makes a ring of the pie. In a
   * narrower container it shrinks with the pie.
   */
  holeRadius?: number
  /** What a slice stands for. It is said with its value. */
  label?: (d: T) => string
  /** What a value says beside its slice and to a screen reader. */
  formatValue?: (value: number) => string
  className?: string
}

type SlicesProps<T> = Pick<PieChartProps<T>, 'data' | 'value' | 'colors' | 'holeRadius' | 'label' | 'formatValue'>

export function PieChart<T>({
  data,
  value,
  width = 300,
  height = 300,
  colors,
  holeRadius,
  label,
  formatValue,
  ...rest
}: PieChartProps<T>) {
  return (
    <ChartSvg dimensions={combineDimensions({ width, height, margin: NO_MARGIN })} minPlotHeight={0} {...rest}>
      <Slices data={data} value={value} colors={colors} holeRadius={holeRadius} label={label} formatValue={formatValue} />
    </ChartSvg>
  )
}

function Slices<T>({ data, value, colors, holeRadius, label, formatValue = formatChartValue }: SlicesProps<T>) {
  const { width, height, transform } = usePlot()
  const { dimensions } = useChartContext()
  const values = data.map(value)
  const { slices, centers, empty, whole } = computePie(values, width, height, holeRadius, dimensions)
  const palette = colors ?? SERIES_COLORS

  return (
    <g transform={transform}>
      {empty && <path className={chartsClasses.empty} d={whole} />}
      {slices.map((d, i) => {
        const text = { label: label?.(data[i]), value: formatValue(values[i]) }
        return (
          <path
            key={i}
            d={d}
            fill={palette[i % palette.length]}
            fillOpacity={colors ? undefined : seriesOpacity(i)}
            {...markAttributes({ ...centers[i], reachX: 0, reachY: 0, ...text })}
          />
        )
      })}
    </g>
  )
}
