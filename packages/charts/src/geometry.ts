export interface Point {
  x: number
  y: number
}

export function linePath(points: Point[]): string {
  if (points.length === 0) return ''
  let d = `M${points[0].x},${points[0].y}`
  for (let i = 1; i < points.length; i++) {
    d += `L${points[i].x},${points[i].y}`
  }
  return d
}

export function areaPath(points: Point[], baseline: number): string {
  if (points.length === 0) return ''
  // Forward path along points
  let d = `M${points[0].x},${points[0].y}`
  for (let i = 1; i < points.length; i++) {
    d += `L${points[i].x},${points[i].y}`
  }
  // Drop down to baseline, go back to start, close
  const last = points[points.length - 1]
  const first = points[0]
  d += `L${last.x},${baseline}`
  d += `L${first.x},${baseline}`
  d += 'Z'
  return d
}

export function arcPath(
  cx: number,
  cy: number,
  radius: number,
  startAngle: number,
  endAngle: number,
  /** Room to the next slice, in px, taken half from each side. */
  gap = 0,
): string {
  // Round to avoid floating point noise in path string
  const r = (n: number) => Math.round(n * 1e6) / 1e6
  const at = (angle: number, distance = radius) =>
    `${r(cx + distance * Math.cos(angle))},${r(cy + distance * Math.sin(angle))}`

  const angle = endAngle - startAngle
  // An arc that ends where it starts draws nothing, so a whole circle is two.
  if (angle > Math.PI * 2 - 1e-9) {
    const across = startAngle + Math.PI
    return `M${at(startAngle)}A${radius},${radius} 0 1 1 ${at(across)}A${radius},${radius} 0 1 1 ${at(startAngle)}Z`
  }

  // A slice too thin to give some away keeps its size.
  const half = angle * radius > gap * 2 ? gap / 2 : 0
  const inset = half ? Math.asin(half / radius) : 0
  const start = startAngle + inset
  const end = endAngle - inset
  // Both sides move in by the same distance, so they meet away from the centre.
  const tip = half ? Math.min(half / Math.sin(angle / 2), angle > Math.PI ? gap : radius) : 0
  const largeArcFlag = end - start > Math.PI ? 1 : 0

  return `M${at(start)}A${radius},${radius} 0 ${largeArcFlag} 1 ${at(end)}L${
    tip ? at((startAngle + endAngle) / 2, tip) : `${cx},${cy}`
  }Z`
}
