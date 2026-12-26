import * as React from 'react'
import { combineDimensions } from '@refraction-ui/charts'
import type { Margin } from '@refraction-ui/charts'
import { ChartSvg } from './svg.js'
import type { ChartSvgAttributes } from './svg.js'

export interface ChartProps extends ChartSvgAttributes {
  width?: number
  height?: number
  margin?: Partial<Margin>
  children?: React.ReactNode
  className?: string
}

export function Chart({ width = 600, height = 400, margin, ...rest }: ChartProps) {
  return <ChartSvg dimensions={combineDimensions({ width, height, margin })} {...rest} />
}
