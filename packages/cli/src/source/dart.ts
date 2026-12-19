import { readIgnores, type Declaration, type ImportedName } from './scan.js'

export interface Place {
  line: number
  column: number
}

/** What the rules read in a Dart file. It is found without parsing Dart: comments and strings are blanked, then names are matched. */
export interface DartScan {
  /** One for each name after `show`, and one named `*` for a directive that takes everything. */
  imports: ImportedName[]
  /** Each place something with a capitalised name is made or called, such as `ElevatedButton(`. */
  calls: ({ name: string } & Place)[]
  /** Each colour written as a number or picked from Material's palette. */
  colors: ({ text: string } & Place)[]
  classes: Declaration[]
  /** Every name the code mentions. */
  names: Set<string>
  ignoredInFile: Set<string>
  ignoredOnLine: Map<number, Set<string>>
}

export const DART_FILE = /\.dart$/

const DIRECTIVE = /^[ \t]*(import|export)\s+(['"])([^'"\n]+)\2([^;]*);/gm
const SHOWN = /\bshow\s+([^;]*?)(?=\bhide\b|$)/
const PREFIX = /\bas\s+([A-Za-z_$][\w$]*)/
const NAME = /[A-Za-z_$][\w$]*/g
/** `const Name(`, `Name<T>(`, `Name.make(` and `prefix.Name(`. */
const CALL = /(?<![\w$.])(?:[a-z_][\w$]*\.)?([A-Z][\w$]*)(?:<[^<>()]*>)?(?:\.[A-Za-z_$][\w$]*)?\s*\(/g
const CLASS = /^[ \t]*(?:(?:abstract|base|final|interface|sealed|mixin)\s+)*class\s+([A-Za-z_$][\w$]*)/gm
const COLORS = [
  /(?<![\w$.])Color\s*\(\s*0[xX][0-9a-fA-F_]+\s*\)/g,
  /(?<![\w$.])Color\.from(?:ARGB|RGBO)\s*\(\s*[\d.\s,]+\)/g,
  // Transparent is the absence of a colour, and no theme changes it.
  /(?<![\w$.])(?:Colors|CupertinoColors)\.(?!transparent\b)[A-Za-z_]\w*(?:\.shade\d+|\[\d+\])?/g,
]
/** A file that builds a palette is where fixed colours belong. */
const PALETTE = /(?<![\w$.])Refraction(?:Colors|ThemeData)\s*\(/

export function scanDart(source: string): DartScan {
  const { code, text } = blank(source)
  const place = placer(source)
  const scan: DartScan = { imports: [], calls: [], colors: [], classes: [], names: new Set(code.match(NAME)), ignoredInFile: new Set(), ignoredOnLine: new Map() }
  for (const found of text.matchAll(DIRECTIVE)) {
    const [, , , uri, rest] = found
    const { line } = place(found.index + found[0].indexOf(uri))
    const shown = SHOWN.exec(rest)?.[1].match(NAME) ?? []
    const names = shown.length ? shown : ['*']
    for (const name of names) scan.imports.push({ source: uri, name, local: name === '*' ? (PREFIX.exec(rest)?.[1] ?? name) : name, line, typeOnly: false })
  }
  for (const found of code.matchAll(CALL)) scan.calls.push({ name: found[1], ...place(found.index + found[0].indexOf(found[1])) })
  for (const found of code.matchAll(CLASS)) {
    const [, name] = found
    scan.classes.push({ name, ...place(found.index + found[0].lastIndexOf(name)), exported: !name.startsWith('_') })
  }
  if (!PALETTE.test(code)) {
    for (const pattern of COLORS) for (const found of code.matchAll(pattern)) scan.colors.push({ text: found[0].replace(/\s+/g, ' '), ...place(found.index) })
    scan.colors.sort((a, b) => a.line - b.line || a.column - b.column)
  }
  readIgnores(source, scan)
  return scan
}

/** Turns a position in the text into a line and a column, both counted from 1. */
function placer(source: string): (index: number) => Place {
  const starts = [0]
  for (let index = source.indexOf('\n'); index !== -1; index = source.indexOf('\n', index + 1)) starts.push(index + 1)
  return (index) => {
    let low = 0
    let high = starts.length - 1
    while (low < high) {
      const middle = (low + high + 1) >> 1
      if (starts[middle] <= index) low = middle
      else high = middle - 1
    }
    return { line: low + 1, column: index - starts[low] + 1 }
  }
}

/**
 * The source twice, with every position where it was: `text` without its comments, and
 * `code` without its strings too. What a string puts in with `${…}` is blanked with it.
 */
function blank(source: string): { code: string; text: string } {
  const code = source.split('')
  const text = source.split('')
  const hide = (target: string[], from: number, to: number) => {
    for (let index = from; index < to; index++) if (target[index] !== '\n') target[index] = ' '
  }
  const length = source.length

  /** From the opening quote to just after the closing one. */
  const endOfString = (start: number): number => {
    const raw = source[start - 1] === 'r' && !/[\w$]/.test(source[start - 2] ?? '')
    const quote = source[start]
    const close = source.startsWith(quote.repeat(3), start) ? quote.repeat(3) : quote
    let index = start + close.length
    while (index < length) {
      if (source.startsWith(close, index)) return index + close.length
      if (!raw && source[index] === '\\') index += 2
      else if (!raw && source.startsWith('${', index)) index = endOfBlock(index + 2)
      // A string that is not closed on its line is a mistake the Dart analyzer reports.
      else if (close.length === 1 && source[index] === '\n') return index
      else index++
    }
    return length
  }
  /** From inside `${` to just after its `}`. */
  const endOfBlock = (start: number): number => {
    let depth = 1
    let index = start
    while (index < length && depth) {
      const char = source[index]
      if (char === "'" || char === '"') {
        index = endOfString(index)
        continue
      }
      if (char === '{') depth++
      if (char === '}') depth--
      index++
    }
    return index
  }
  /** Dart's block comments can hold block comments. */
  const endOfComment = (start: number): number => {
    let depth = 1
    let index = start + 2
    while (index < length && depth) {
      if (source.startsWith('/*', index)) depth++
      else if (source.startsWith('*/', index)) depth--
      index += source.startsWith('/*', index) || source.startsWith('*/', index) ? 2 : 1
    }
    return index
  }

  for (let index = 0; index < length; ) {
    const char = source[index]
    let end = index + 1
    if (source.startsWith('//', index)) end = source.indexOf('\n', index) === -1 ? length : source.indexOf('\n', index)
    else if (source.startsWith('/*', index)) end = endOfComment(index)
    else if (char === "'" || char === '"') end = endOfString(index)
    if (char === "'" || char === '"') hide(code, index, end)
    else if (end > index + 1) {
      hide(code, index, end)
      hide(text, index, end)
    }
    index = end
  }
  return { code: code.join(''), text: text.join('') }
}
