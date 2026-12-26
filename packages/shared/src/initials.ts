/** Two characters that are initials already, such as "JD". */
const READY_INITIALS = /^[^\p{Ll}\p{Lo}\p{M}\s]{2}$/u

/**
 * What a reader sees as the first character of a word. An emoji or an accented
 * letter can be several code units, and half of one is a broken sign.
 */
function firstCharacter(word: string): string {
  if (!('Segmenter' in Intl)) return [...word][0]
  const [first] = new Intl.Segmenter(undefined, { granularity: 'grapheme' }).segment(word)
  return first.segment
}

/**
 * The initials of a name: the first letters of its first and its last word,
 * uppercased. Two capitals are initials already and stay as they are.
 *
 * Every component that shows initials where there is no picture uses this, so
 * one person has the same initials everywhere.
 *
 * @example
 * getInitials('Mary Jane Watson') // 'MW'
 * getInitials('Alice')            // 'A'
 */
export function getInitials(name: string): string {
  const text = name.trim()
  if (text === '' || READY_INITIALS.test(text)) return text
  const words = text.split(/\s+/)
  const ends = words.length === 1 ? words : [words[0], words[words.length - 1]]
  return ends.map(firstCharacter).join('').toUpperCase()
}
