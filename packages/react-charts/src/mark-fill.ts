import { DEFAULT_SERIES_COLOR } from '@refraction-ui/charts'

/** Any CSS colour for all marks of a chart, or a function that gives the mark of a value its own. */
export type MarkFill<T> = string | ((d: T, index: number) => string | undefined)

/** The colour of one mark: the theme's first chart colour where `fill` gives none. */
export function markFill<T>(fill: MarkFill<T> | undefined, d: T, index: number): string {
  return (typeof fill === 'function' ? fill(d, index) : fill) ?? DEFAULT_SERIES_COLOR
}
