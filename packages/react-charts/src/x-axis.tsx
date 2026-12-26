import * as React from 'react'
import { axisTicks, chartsClasses, partTransform } from '@refraction-ui/charts'
import { StretchContext } from './chart-context.js'

export interface XAxisProps {
  ticks: (number | string)[]
  scale: (value: number | string) => number
  height: number
  /** Length of the tick marks in px. Below zero they run up across the plot, as gridlines. */
  tickSize?: number
  className?: string
}

export function XAxis({
  ticks,
  scale,
  height,
  tickSize = 6,
  className,
}: XAxisProps) {
  const stretch = React.useContext(StretchContext)

  return (
    <g className={className} transform={partTransform(stretch, `translate(0,${height * stretch.y})`)} data-rfr-chart-xaxis="">
      {axisTicks(ticks, ticks.map(scale), 'x', stretch.x).map(({ position, label }, i) => (
        <g key={i} transform={`translate(${position},0)`}>
          <line
            className={tickSize < 0 ? chartsClasses.gridLine : chartsClasses.axisLine}
            y2={tickSize < 0 ? tickSize * stretch.y : tickSize}
          />
          <text className={chartsClasses.axisText} y={Math.max(tickSize, 0) + 6} dy="0.71em" textAnchor="middle">
            {label}
          </text>
        </g>
      ))}
    </g>
  )
}
