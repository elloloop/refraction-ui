/** The one that people use for an area again and again. */
const IRREGULAR: Record<string, string> = { person: 'people' }

/** Every way to write a noun when there is one of it or many. */
function formsOf(name: string): string[] {
  const one = name.toLowerCase().replace(/-/g, ' ').trim()
  return [one, `${one}s`, `${one}es`, one.replace(/y$/, 'ies'), IRREGULAR[one] ?? one]
}

/** Whether two names are one thing: Repair, repairs. */
export function isSameThing(a: string, b: string): boolean {
  return formsOf(a).includes(formsOf(b)[0]) || formsOf(b).includes(formsOf(a)[0])
}

export function wordsOf(text: string): string[] {
  return text.toLowerCase().match(/[\p{L}\p{N}]+/gu) ?? []
}
