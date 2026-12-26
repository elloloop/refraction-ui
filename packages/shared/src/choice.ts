export interface ChoiceMoveOptions {
  /** Whether the choices run from right to left. An arrow moves the way it points. */
  rtl?: boolean
  /** Whether the arrow keys go on around the ends. */
  wrap?: boolean
  /** Whether the arrow up goes to the next choice, as on a scale, and not to the one before. */
  upIsMore?: boolean
}

/**
 * Where a key goes in a group of `count` choices, from the one at `from`, or
 * nothing for a key that does not move. The arrow keys, Home and End move in a
 * group of radio buttons, whatever it looks like.
 */
export function nextChoice(
  key: string,
  from: number,
  count: number,
  { rtl = false, wrap = true, upIsMore = false }: ChoiceMoveOptions = {},
): number | undefined {
  if (count <= 0) return undefined
  const go = (step: number) =>
    wrap ? (from + step + count) % count : Math.min(Math.max(from + step, 0), count - 1)
  switch (key) {
    case 'ArrowRight':
      return go(rtl ? -1 : 1)
    case 'ArrowLeft':
      return go(rtl ? 1 : -1)
    case 'ArrowDown':
      return go(upIsMore ? -1 : 1)
    case 'ArrowUp':
      return go(upIsMore ? 1 : -1)
    case 'Home':
      return 0
    case 'End':
      return count - 1
    default:
      return undefined
  }
}
