import type { Dimensions, Margin } from './chart.js'

/** The plot of a narrow chart is no lower than this, unless it was meant to be. */
const MIN_PLOT_HEIGHT = 160

/** For a chart that fills its drawing, as it has no axes to leave room for. */
export const NO_MARGIN: Margin = Object.freeze({ top: 0, right: 0, bottom: 0, left: 0 })

/** How many times longer a plot is than it was meant to be, along each axis. */
export interface Stretch {
  x: number
  y: number
}

export const NO_STRETCH: Stretch = Object.freeze({ x: 1, y: 1 })

export interface ChartFit {
  /** Size of the drawing, in px on the page. */
  width: number
  height: number
  /** The `height` of an `<svg>` whose `width` stays as it was given, for the browser to show it `height` px high. */
  attributeHeight: number
  /** Size of the plot. */
  boundedWidth: number
  boundedHeight: number
  stretch: Stretch
}

/**
 * How a chart is drawn in the width it has. One px of the drawing is one px on
 * the page, so text, points and lines keep their size, and only the plot is
 * longer or shorter. Its margins stay, as the text in them does.
 */
export function fitChart(
  { width, height, margin, boundedWidth, boundedHeight }: Dimensions,
  /** The width it is shown at, once that is known. */
  shown?: number | null,
  minPlotHeight = MIN_PLOT_HEIGHT,
): ChartFit {
  const plotWidth = (shown ?? 0) - margin.left - margin.right
  // Before it is measured, or without room for a plot, the browser scales the drawing.
  if (!shown || Math.abs(shown - width) < 1 || plotWidth <= 0 || !boundedWidth || !boundedHeight)
    return { width, height, attributeHeight: height, boundedWidth, boundedHeight, stretch: NO_STRETCH }

  const room = margin.top + margin.bottom
  const plotHeight = Math.max((height * shown) / width - room, Math.min(boundedHeight, minPlotHeight))
  const fitted = plotHeight + room
  return {
    width: shown,
    height: fitted,
    attributeHeight: (fitted * width) / shown,
    boundedWidth: plotWidth,
    boundedHeight: plotHeight,
    stretch: { x: plotWidth / boundedWidth, y: plotHeight / boundedHeight },
  }
}

/**
 * `transform` of the plot of a chart. What a page puts in it itself is in the
 * coordinates the plot was meant to have, so it is stretched.
 */
export function plotTransform({ left, top }: { left: number; top: number }, { x, y }: Stretch = NO_STRETCH): string {
  return `translate(${left},${top})${x === 1 && y === 1 ? '' : ` scale(${x},${y})`}`
}

/** `transform` of a part that draws in the px of the page itself: it takes the stretch of the plot back. */
export function partTransform({ x, y }: Stretch, own?: string): string | undefined {
  const back = x === 1 && y === 1 ? undefined : `scale(${1 / x},${1 / y})`
  return back && own ? `${back} ${own}` : (back ?? own)
}

/** Calls `use` with the width at which `svg` is shown, now and whenever it changes. Returns how to stop. */
export function watchWidth(svg: Element, use: (width: number) => void): () => void {
  if (typeof ResizeObserver === 'undefined') return () => {}
  const measured = (width: number) => {
    // Nothing to draw for while it is not shown.
    if (width > 0) use(Math.round(width))
  }
  measured(svg.clientWidth || svg.getBoundingClientRect().width)
  const observer = new ResizeObserver(([entry]) => measured(entry.contentRect.width))
  observer.observe(svg)
  return () => observer.disconnect()
}
