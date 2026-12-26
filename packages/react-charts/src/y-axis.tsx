import * as React from 'react'
import { axisTicks, chartsClasses, partTransform } from '@refraction-ui/charts'
import { StretchContext } from './chart-context.js'

export interface YAxisProps {
  ticks: (number | string)[]
  scale: (value: number | string) => number
  /** Length of the tick marks in px. Below zero they run right across the plot, as gridlines. */
  tickSize?: number
  className?: string
}

export function YAxis({
  ticks,
  scale,
  tickSize = 6,
  className,
}: YAxisProps) {
  const stretch = React.useContext(StretchContext)

  return (
    <g className={className} transform={partTransform(stretch)}>
      {axisTicks(ticks, ticks.map(scale), 'y', stretch.y).map(({ position, label }, i) => (
        <g key={i} transform={`translate(0,${position})`}>
          <line
            className={tickSize < 0 ? chartsClasses.gridLine : chartsClasses.axisLine}
            x2={tickSize < 0 ? -tickSize * stretch.x : -tickSize}
          />
          <text className={chartsClasses.axisText} x={-Math.max(tickSize, 0) - 6} dy="0.32em" textAnchor="end">
            {label}
          </text>
        </g>
      ))}
    </g>
  )
}
