/** How loud a spoken sentence is at one moment, the same on every visit. */
export function level(moment: number): number {
  const syllable = Math.abs(Math.sin(moment * 0.9))
  const phrase = 0.35 + 0.65 * Math.abs(Math.sin(moment * 0.11))
  return 0.08 + 0.92 * syllable * phrase
}

/** The levels of a spoken sentence. */
export const speech = Array.from({ length: 96 }, (_, moment) => level(moment))
