/** The elements a heading can be. */
export type HeadingTag = 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'

/** The element of a heading of `level`, kept to a whole number from 1 to 6. */
export function headingTag(level: number): HeadingTag {
  return `h${Math.min(6, Math.max(1, Math.round(level)))}` as HeadingTag
}
