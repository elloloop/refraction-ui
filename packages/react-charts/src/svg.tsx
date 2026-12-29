import * as React from 'react'
import {
  chartMarks,
  chartsClasses,
  describeMarks,
  fitChart,
  markAt,
  markText,
  nextMark,
  plotTransform,
  readMark,
  watchWidth,
  AXIS_LABEL_ROOM,
} from '@refraction-ui/charts'
import type { Dimensions, DrawnMark } from '@refraction-ui/charts'
import { cn, createLiveRegion } from '@refraction-ui/shared'
import type { LiveRegion } from '@refraction-ui/shared'
import { ChartContext, StretchContext } from './chart-context.js'
import { ChartTooltip } from './tooltip.js'

/** What a chart passes on to its `<svg>`: a name for screen readers, a style, an id. */
export type ChartSvgAttributes = Pick<
  React.SVGAttributes<SVGSVGElement>,
  'id' | 'style' | 'role' | 'aria-label' | 'aria-labelledby' | 'aria-describedby' | 'aria-hidden'
>

interface ChartSvgProps extends ChartSvgAttributes {
  /** The size the chart was given. */
  dimensions: Dimensions
  minPlotHeight?: number
  className?: string
  /** What stands in the plot. Each part draws at the size it has: see `usePlot`. */
  children?: React.ReactNode
}

const useIsomorphicLayoutEffect = typeof window === 'undefined' ? React.useEffect : React.useLayoutEffect

const isSame = (a: DrawnMark, b: DrawnMark) => JSON.stringify(a) === JSON.stringify(b)

/**
 * The drawing: at its own size, and in a narrower container drawn again at the
 * width it has. It shows the value of the mark that the pointer or the keyboard
 * is on. Once it has a name it is one image to a screen reader, with the
 * values as its description.
 */
export function ChartSvg({ dimensions, minPlotHeight, className, children, role, ...rest }: ChartSvgProps) {
  const svgRef = React.useRef<SVGSVGElement>(null)
  const descriptionId = React.useId()
  const [shown, setShown] = React.useState<number | null>(null)
  const [description, setDescription] = React.useState('')
  const [active, setActive] = React.useState<{ index: number; mark: DrawnMark } | null>(null)
  const liveRegion = React.useRef<LiveRegion | null>(null)

  // The same objects as long as nothing changes: the plot is not drawn again when only another mark is looked at.
  const fit = React.useMemo(() => fitChart(dimensions, shown, minPlotHeight), [dimensions, shown, minPlotHeight])
  const context = React.useMemo(() => ({ dimensions }), [dimensions])
  const { margin } = dimensions

  const named = Boolean(rest['aria-label'] ?? rest['aria-labelledby'])
  const hidden = rest['aria-hidden'] === true || rest['aria-hidden'] === 'true'

  useIsomorphicLayoutEffect(() => (svgRef.current ? watchWidth(svgRef.current, setShown) : undefined), [])

  // The parts of a chart draw its marks, so what there is to say is read from the drawing.
  useIsomorphicLayoutEffect(() => {
    const marks = chartMarks(svgRef.current)
    // A chart whose data have names says them without a name of its own.
    const seen = !hidden && (named || marks.some((mark) => readMark(mark).label))
    setDescription(seen ? describeMarks(marks, readMark) : '')
    if (!active) return
    const mark = marks[active.index] && readMark(marks[active.index])
    if (!mark) setActive(null)
    else if (!isSame(mark, active.mark)) setActive({ index: active.index, mark })
  })

  React.useEffect(() => () => liveRegion.current?.destroy(), [])

  // A finger does not leave the chart as a mouse does: it touches something else.
  const isOpen = active !== null
  React.useEffect(() => {
    if (!isOpen) return
    const letGo = (event: Event) => {
      if (!svgRef.current?.contains(event.target as Node)) setActive(null)
    }
    document.addEventListener('pointerdown', letGo)
    return () => document.removeEventListener('pointerdown', letGo)
  }, [isOpen])

  const look = (marks: Element[], index: number | null) => {
    if (index === (active?.index ?? null)) return
    setActive(index === null ? null : { index, mark: readMark(marks[index]) })
  }

  const handleMouseMove = (event: React.MouseEvent<SVGSVGElement>) => {
    const box = event.currentTarget.getBoundingClientRect()
    const scale = box.width ? fit.width / box.width : 1
    const marks = chartMarks(event.currentTarget)
    const x = (event.clientX - box.left) * scale - margin.left
    const y = (event.clientY - box.top) * scale - margin.top
    look(marks, markAt(marks, event.target as Element, x, y))
  }

  const handleKeyDown = (event: React.KeyboardEvent<SVGSVGElement>) => {
    // With one of these a key is the browser's: Alt and an arrow go back a page.
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const marks = chartMarks(event.currentTarget)
    const next = nextMark(active?.index ?? null, event.key, marks.length)
    if (next === (active?.index ?? null)) return
    event.preventDefault()
    look(marks, next)
    if (next === null) return
    liveRegion.current ??= createLiveRegion()
    liveRegion.current.announce(markText(readMark(marks[next])))
  }

  return (
    <svg
      ref={svgRef}
      width={dimensions.width}
      height={fit.attributeHeight}
      viewBox={`0 0 ${fit.width} ${fit.height}`}
      className={cn(chartsClasses.svg, className)}
      role={role ?? (named || description ? 'img' : undefined)}
      data-rfr-chart-tight={margin.bottom < AXIS_LABEL_ROOM ? '' : undefined}
      {...rest}
      aria-describedby={[rest['aria-describedby'], description && descriptionId].filter(Boolean).join(' ') || undefined}
      tabIndex={description ? 0 : undefined}
      onMouseMove={handleMouseMove}
      onMouseLeave={() => setActive(null)}
      onKeyDown={handleKeyDown}
      onBlur={() => setActive(null)}
    >
      {description && <desc id={descriptionId}>{description}</desc>}
      <g transform={plotTransform(margin, fit.stretch)}>
        <ChartContext.Provider value={context}>
          <StretchContext.Provider value={fit.stretch}>{children}</StretchContext.Provider>
        </ChartContext.Provider>
      </g>
      {active && <ChartTooltip mark={active.mark} size={fit} margin={margin} />}
    </svg>
  )
}
