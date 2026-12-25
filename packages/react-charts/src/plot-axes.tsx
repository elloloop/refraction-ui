import * as React from 'react'
import { chartsClasses } from '@refraction-ui/charts'
import type { AxisTick } from '@refraction-ui/charts'

interface PlotAxesProps {
  xTicks: AxisTick[]
  yTicks: AxisTick[]
  width: number
  height: number
  /** Keeps the size of the text: see `usePlot`. */
  transform?: string
  children: React.ReactNode
}

/** Gridlines and the zero line, the marks over them, and the numbers outside the plot. */
export function PlotAxes({ xTicks, yTicks, width, height, transform, children }: PlotAxesProps) {
  return (
    <g transform={transform}>
      {yTicks.map(({ position, label }, i) => (
        <g key={i} transform={`translate(0,${position})`}>
          <line className={chartsClasses.gridLine} x2={width} />
          <text className={chartsClasses.axisText} x={-8} dy="0.32em" textAnchor="end">
            {label}
          </text>
        </g>
      ))}
      <line className={chartsClasses.axisLine} x2={width} y1={height} y2={height} />
      {xTicks.map(({ position, label }, i) => (
        <g key={i} transform={`translate(${position},${height})`}>
          <line className={chartsClasses.axisLine} y2={4} />
          <text className={chartsClasses.axisText} y={10} dy="0.71em" textAnchor="middle">
            {label}
          </text>
        </g>
      ))}
      {children}
    </g>
  )
}
