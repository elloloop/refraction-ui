/** About the width of a character of 12 px, and of one that is as wide as it is high. */
const CHARACTER_WIDTH = 7
const WIDE_CHARACTER_WIDTH = 12

/** About how wide `text` is along the axis of a chart, in px, where it cannot be measured. */
export function axisTextWidth(text: string): number {
  // From the first of the scripts whose characters are square.
  return Array.from(text).reduce((sum, character) => sum + (character > '\u2e7f' ? WIDE_CHARACTER_WIDTH : CHARACTER_WIDTH), 0)
}

/**
 * Which labels along an axis to draw, by index: every n-th, counted back from
 * the last, for the least n with which none comes nearer than `gap` px to the
 * next. The last one is always there.
 */
export function fittingLabels(labels: { start: number; end: number }[], gap = 0): number[] {
  const last = labels.length - 1
  const meet = (a: number, b: number) =>
    Math.max(labels[a].start - labels[b].end, labels[b].start - labels[a].end) < gap
  let every = 1
  for (let i = last; i >= every; )
    if (meet(i, i - every)) {
      every += 1
      i = last
    } else i -= every
  return labels.map((_, i) => i).filter((i) => (last - i) % every === 0)
}
