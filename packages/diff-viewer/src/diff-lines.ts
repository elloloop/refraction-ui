export type DiffLineType = 'same' | 'add' | 'del'

export interface DiffLine {
  type: DiffLineType
  /** Line number in the original, counted from 1; none for an added line. */
  originalNumber?: number
  /** Line number in the modified text, counted from 1; none for a deleted line. */
  modifiedNumber?: number
  content: string
}

export interface DiffRow {
  /** What the original shows on this row; none where only the other side has a line. */
  original?: DiffLine
  /** What the modified text shows on this row. */
  modified?: DiffLine
}

const linesOf = (text: string) => {
  const lines = text.split('\n')
  // A final newline ends the last line; it does not start another.
  if (lines[lines.length - 1] === '') lines.pop()
  return lines
}

/** The lines two texts share, and those only one of them has, in reading order. */
export function computeDiffLines(original: string, modified: string): DiffLine[] {
  const before = linesOf(original)
  const after = linesOf(modified)
  const shared: number[][] = Array.from({ length: before.length + 1 }, () => new Array<number>(after.length + 1).fill(0))
  for (let i = before.length - 1; i >= 0; i--) {
    for (let j = after.length - 1; j >= 0; j--) {
      shared[i][j] = before[i] === after[j] ? shared[i + 1][j + 1] + 1 : Math.max(shared[i + 1][j], shared[i][j + 1])
    }
  }

  const lines: DiffLine[] = []
  let i = 0
  let j = 0
  while (i < before.length || j < after.length) {
    if (i < before.length && j < after.length && before[i] === after[j]) {
      lines.push({ type: 'same', originalNumber: i + 1, modifiedNumber: j + 1, content: before[i] })
      i++
      j++
    } else if (i < before.length && (j === after.length || shared[i + 1][j] >= shared[i][j + 1])) {
      lines.push({ type: 'del', originalNumber: ++i, content: before[i - 1] })
    } else {
      lines.push({ type: 'add', modifiedNumber: ++j, content: after[j - 1] })
    }
  }
  return lines
}

/** The same lines side by side: what was deleted stands next to what replaced it, so both sides stay level. */
export function pairDiffLines(lines: DiffLine[]): DiffRow[] {
  const rows: DiffRow[] = []
  let deleted: DiffLine[] = []
  let added: DiffLine[] = []
  const flush = () => {
    for (let i = 0; i < Math.max(deleted.length, added.length); i++) rows.push({ original: deleted[i], modified: added[i] })
    deleted = []
    added = []
  }
  for (const line of lines) {
    if (line.type === 'del') deleted.push(line)
    else if (line.type === 'add') added.push(line)
    else {
      flush()
      rows.push({ original: line, modified: line })
    }
  }
  flush()
  return rows
}
