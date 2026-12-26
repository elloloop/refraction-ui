import * as React from 'react'
import { chartsClasses, computeLine, computeLineArea, linePath, DEFAULT_SERIES_COLOR } from '@refraction-ui/charts'
import type { LineLayout } from '@refraction-ui/charts'
import { cn } from '@refraction-ui/shared'
import { usePlot } from './chart-context.js'

export interface LineProps<T = unknown> {
  data: T[]
  x: (d: T) => number
  y: (d: T) => number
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
  /** Any CSS colour. The theme's first chart colour by default. */
  stroke?: string
  strokeWidth?: number
  /**
   * A wash between the line and zero, in the colour of the line. Without zero in
   * the plot it goes to the end of it that is nearest to zero.
   */
  area?: boolean
  fill?: string
  className?: string
}

export function Line<T>({
  data,
  x,
  y,
  xDomain,
  yDomain,
  stroke = DEFAULT_SERIES_COLOR,
  strokeWidth,
  area = false,
  fill = 'none',
  className,
}: LineProps<T>) {
  const { width, height, transform } = usePlot()
  const line = computeLine(data.map(x), data.map(y), width, height, { xDomain, yDomain })
  const drawn = (
    <path
      className={cn(strokeWidth === undefined && chartsClasses.line, className)}
      d={linePath(line.points)}
      stroke={stroke}
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      fill={fill}
      transform={transform}
    />
  )
  if (!area) return drawn

  return (
    <>
      <LineWash line={line} color={stroke} transform={transform} />
      {drawn}
    </>
  )
}

function LineWash({ line, color, transform }: { line: LineLayout; color: string; transform?: string }) {
  // An id in `url(#…)` has no colons.
  const id = React.useId().replace(/:/g, '')
  const { path, fade } = computeLineArea(line)

  return (
    <g transform={transform}>
      <defs>
        <linearGradient id={id} x1="0" y1="0" x2="0" y2="1">
          {fade.map(({ offset, solid }) => (
            <stop
              key={offset}
              className={solid ? chartsClasses.areaStart : undefined}
              offset={offset}
              stopColor={color}
              stopOpacity={solid ? undefined : 0}
            />
          ))}
        </linearGradient>
      </defs>
      <path d={path} fill={`url(#${id})`} />
    </g>
  )
}
