/** Data for a single collaborator cursor. */
export type CursorData = {
  id: string
  name: string
  x: number
  y: number
  color?: string
}

/**
 * A fixed palette of 8 hex colors for distinguishing collaborator cursors: red,
 * orange, yellow, green, cyan, indigo, purple and pink. Each is vivid enough to
 * be visible against both light and dark surfaces.
 */
// token-check: allow a person keeps one color in every theme and on every screen
export const CURSOR_COLORS: string[] = ['#E94560', '#F57C00', '#F9C840', '#4CAF50', '#00ACC1', '#5C6BC0', '#AB47BC', '#EC407A']

/** Above this luminance black text has the higher contrast, below it white. */
const INK_LUMINANCE = 0.179

/**
 * The text color that reads best on a cursor's hex color. Any other notation
 * gets white, as only the browser knows its value.
 */
export function getCursorInk(color: string): 'black' | 'white' {
  const short = /^#([0-9a-f])([0-9a-f])([0-9a-f])[0-9a-f]?$/i.exec(color)
  const long = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})(?:[0-9a-f]{2})?$/i.exec(color)
  const channels = short ? short.slice(1).map((digit) => digit + digit) : long?.slice(1)
  if (!channels) return 'white'

  const [red, green, blue] = channels.map((hex) => {
    const value = Number.parseInt(hex, 16) / 255
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
  })
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue > INK_LUMINANCE ? 'black' : 'white'
}

/** Inline style of a name label: the person's color, and text that reads on it unless a brand set its own. */
export function getCursorLabelStyle(color: string): { backgroundColor: string; color: string } {
  return { backgroundColor: color, color: `var(--rfr-live-cursors-fg,${getCursorInk(color)})` }
}

/**
 * Assign a stable color to a cursor.
 *
 * When `index` is supplied the color is simply `CURSOR_COLORS[index % length]`
 * (deterministic for ordered participant lists). Otherwise a lightweight
 * djb2-style hash of the `id` string is used so the same id always maps to the
 * same color across renders without using Math.random or Date.now.
 */
export function assignCursorColor(id: string, index?: number): string {
  if (index !== undefined) {
    return CURSOR_COLORS[index % CURSOR_COLORS.length]
  }

  // djb2 hash — deterministic, no side-effects
  let hash = 5381
  for (let i = 0; i < id.length; i++) {
    hash = ((hash << 5) + hash) ^ id.charCodeAt(i)
    hash = hash >>> 0 // keep unsigned 32-bit
  }
  return CURSOR_COLORS[hash % CURSOR_COLORS.length]
}

/**
 * The color of each cursor, in the order of the list. A person's own `color`
 * wins. Everybody else gets the free palette color nearest to their place in the
 * list, or the least used one once all are taken.
 *
 * `remembered` holds the color of everybody seen so far, by `id`. Pass the same
 * map each time, and people keep their color while others come and go, and get
 * it back when they return.
 */
export function assignCursorColors(
  cursors: readonly Pick<CursorData, 'id' | 'color'>[],
  remembered: Map<string, string> = new Map(),
): string[] {
  const uses = new Map(CURSOR_COLORS.map((color) => [color, 0]))
  const take = (color: string) => uses.set(color, (uses.get(color) ?? 0) + 1)

  // Who has a color comes first, so that nobody new is given it.
  const kept = cursors.map(({ id, color }) => color ?? remembered.get(id))
  for (const color of kept) if (color !== undefined) take(color)

  return cursors.map(({ id }, index) => {
    const own = kept[index]
    if (own !== undefined) return own
    let free = assignCursorColor(id, index)
    for (let step = 1; step < CURSOR_COLORS.length; step++) {
      const next = assignCursorColor(id, index + step)
      if ((uses.get(next) ?? 0) < (uses.get(free) ?? 0)) free = next
    }
    take(free)
    remembered.set(id, free)
    return free
  })
}

export interface LiveCursorsAPI {
  /** ARIA attributes to spread on the overlay container. */
  ariaProps: Record<string, string | number | boolean>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Build the framework-agnostic props for the live-cursors overlay.
 *
 * Cursors are purely decorative real-time presence indicators — aria-hidden
 * true keeps them out of the accessibility tree. The group role is present for
 * semantic correctness should a developer choose to un-hide it.
 */
export function createLiveCursors(): LiveCursorsAPI {
  const ariaProps: Record<string, string | number | boolean> = {
    role: 'group',
    'aria-label': 'Collaborators',
    'aria-hidden': true,
  }

  const dataAttributes: Record<string, string> = {
    'data-live-cursors': '',
  }

  return { ariaProps, dataAttributes }
}
