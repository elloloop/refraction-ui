/** A stop of the wash between a line and zero. */
export interface AreaFadeStop {
  offset: string
  solid: boolean
}

/**
 * The stops of the wash between a line and zero, from the top of the area to
 * its bottom: clear at zero, solid where the line is furthest from it. `base`
 * is where zero is, and `heights` where the line goes, in px from the top.
 */
export function areaFade(base: number, heights: number[]): AreaFadeStop[] {
  const top = Math.min(base, ...heights)
  const bottom = Math.max(base, ...heights)
  const zero = bottom > top ? Math.round(((base - top) / (bottom - top)) * 100) : 100
  const fade = [{ offset: `${zero}%`, solid: false }]
  if (zero > 0) fade.unshift({ offset: '0%', solid: true })
  if (zero < 100) fade.push({ offset: '100%', solid: true })
  return fade
}
