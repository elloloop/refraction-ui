/** Lines up rows into columns. The last column is left as it is, so nothing trails. */
export function columns(rows: string[][], indent = ''): string {
  const widths: number[] = []
  for (const row of rows) row.slice(0, -1).forEach((cell, index) => (widths[index] = Math.max(widths[index] ?? 0, cell.length)))
  return rows.map((row) => (indent + row.map((cell, index) => (index < row.length - 1 ? cell.padEnd(widths[index]) : cell)).join('  ')).trimEnd()).join('\n')
}

export function count(total: number, singular: string, plural = `${singular}s`): string {
  return `${total} ${total === 1 ? singular : plural}`
}

export function indent(text: string, by = '  '): string {
  return text.replace(/^(?=.)/gm, by)
}

export function oneLine(text: string): string {
  return text.replace(/\s+/g, ' ').trim()
}

/** The first sentence, for a list where the rest is noise. */
export function firstSentence(text: string): string {
  return /^.*?[.!?](?=\s|$)/.exec(oneLine(text))?.[0] ?? oneLine(text)
}
