import * as React from 'react'
import { chartsClasses as c, tooltipBox, ACTIVE_POINT_RADIUS } from '@refraction-ui/charts'
import type { DrawnMark, Margin } from '@refraction-ui/charts'

interface ChartTooltipProps {
  mark: DrawnMark
  /** The size of the drawing. */
  size: { width: number; height: number }
  margin: Margin
}

/** A point on the mark that is looked at, and what it says beside it. */
export function ChartTooltip({ mark, size, margin }: ChartTooltipProps) {
  const tooltip = React.useRef<HTMLDivElement>(null)
  // Measured, so that the tooltip is in the middle of its mark whatever it says.
  const [height, setHeight] = React.useState<number>()
  React.useLayoutEffect(() => setHeight(tooltip.current?.offsetHeight || undefined))
  const { before, ...box } = tooltipBox(mark, size, margin, height)
  const colour = { fill: mark.fill, fillOpacity: mark.fillOpacity }

  return (
    <g data-rfr-chart-tooltip="" pointerEvents="none">
      <circle className={c.point} cx={margin.left + mark.x} cy={margin.top + mark.y} r={ACTIVE_POINT_RADIUS} {...colour} />
      <foreignObject className={c.tooltipRoom} {...box}>
        <div ref={tooltip} className={`${c.tooltip} ${before ? c.tooltipBefore : c.tooltipAfter}`}>
          {mark.label && <div className={c.tooltipLabel}>{mark.label}</div>}
          <div className={c.tooltipRow}>
            <svg className={c.tooltipSwatch} aria-hidden="true">
              <rect width="100%" height="100%" rx={2} {...colour} />
            </svg>
            {mark.name && <span className={c.tooltipName}>{mark.name}</span>}
            <span className={c.tooltipValue}>{mark.value}</span>
          </div>
        </div>
      </foreignObject>
    </g>
  )
}
