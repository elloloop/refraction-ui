import * as React from 'react'
import { chartsClasses, createLinearScale, computeDomain, linePath, DEFAULT_SERIES_COLOR } from '@refraction-ui/charts'
import { cn } from '@refraction-ui/shared'
import { usePlot } from './chart-context.js'

export interface LineProps<T = unknown> {
  data: T[]
  x: (d: T) => number
  y: (d: T) => number
  /**
   * The least and the greatest value of the plot; those of the data by default.
   * Set it to end the axis on a round number, or for two series on one scale.
   */
  yDomain?: [number, number]
  /** Any CSS colour. The theme's first chart colour by default. */
  stroke?: string
  strokeWidth?: number
  fill?: string
  className?: string
}

export function Line<T>({
  data,
  x,
  y,
  yDomain,
  stroke = DEFAULT_SERIES_COLOR,
  strokeWidth,
  fill = 'none',
  className,
}: LineProps<T>) {
  const { width, height, transform } = usePlot()
  const xScale = createLinearScale(computeDomain(data.map(x)), [0, width])
  const yScale = createLinearScale(yDomain ?? computeDomain(data.map(y)), [height, 0])

  return (
    <path
      className={cn(strokeWidth === undefined && chartsClasses.line, className)}
      d={linePath(data.map((d) => ({ x: xScale(x(d)), y: yScale(y(d)) })))}
      stroke={stroke}
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      fill={fill}
      transform={transform}
    />
  )
}
