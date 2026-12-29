import { codeTokenClass, highlightCode } from '@refraction-ui/shared'
import { escapeExact, parseInline, referenceName } from './parse-inline.js'
import type { Footnotes, InlineOptions, LinkReferences } from './parse-inline.js'

export interface BlockOptions extends Omit<InlineOptions, 'references' | 'footnotes'> {
  headingIds?: boolean
  /** Marks up code of the languages that `highlightCode` knows. */
  highlight?: boolean
}

interface Context {
  options: InlineOptions
  highlight: boolean
  headingId?: (html: string) => string
}

/** A block, and what it says when it is a paragraph: in a list without gaps that stands without a `<p>`. */
interface Block {
  html: string
  text?: string
}

/** Quotes and lists in one another. What is deeper is read as text. */
const maxDepth = 16

/** Tabs reach to the next of the stops, which are four apart. The text starts in `column`. */
function widenIndent(text: string, column = 0): string {
  let width = 0
  let index = 0
  for (; text[index] === ' ' || text[index] === '\t'; index++) {
    width += text[index] === '\t' ? 4 - ((column + width) % 4) : 1
  }
  return width === index ? text : ' '.repeat(width) + text.slice(index)
}

const indentOf = (line: string) => line.length - line.trimStart().length

const isBlank = (line: string) => line.trim() === ''

// Consume each whitespace run once; never split it between regex groups.
function markerBody(line: string, markerEnd: number): string | null {
  const separator = line[markerEnd]
  if (separator === undefined || separator.trim() !== '') return null
  const body = line.slice(markerEnd).trimStart()
  return body.length > 0 ? body : null
}

function heading(line: string): { level: number; text: string } | null {
  let level = 0
  while (level < line.length && line[level] === '#') level++
  if (level < 1 || level > 6) return null
  const text = markerBody(line, level)?.trimEnd()
  if (text === undefined) return null
  // The marks that may close a heading: `## Title ##`.
  let end = text.length
  while (text[end - 1] === '#') end--
  return { level, text: end > 0 && end < text.length && isBlank(text[end - 1]) ? text.slice(0, end).trimEnd() : text }
}

interface Marker {
  /** The marker itself: `-`, `*`, `+`, `.` or `)`. Another one starts another list. */
  mark: string
  number: number | null
  /** The column its text starts in, which what belongs to it is indented to. */
  column: number
  body: string
}

function listMarker(line: string): Marker | null {
  const indent = indentOf(line)
  let end = indent
  while (end - indent < 9 && line[end] >= '0' && line[end] <= '9') end++
  const number = end > indent ? Number(line.slice(indent, end)) : null
  const mark = line[end]
  if (mark === undefined || !(number === null ? '-*+' : '.)').includes(mark)) return null
  end++
  if (end < line.length && !isBlank(line[end])) return null
  const rest = widenIndent(line.slice(end), end)
  const gap = indentOf(rest)
  return { mark, number, column: end + (gap >= 1 && gap <= 4 ? gap : 1), body: rest.trimStart() }
}

function horizontalRule(line: string): boolean {
  const markers = line.replace(/\s/g, '')
  return markers.length >= 3 && [...markers].every((character) => '-*_'.includes(character))
}

interface Fence {
  mark: string
  length: number
  indent: number
  language: string
}

function fence(line: string): Fence | null {
  const indent = indentOf(line)
  const mark = line[indent]
  if (mark !== '`' && mark !== '~') return null
  let end = indent
  while (line[end] === mark) end++
  const info = line.slice(end).trim()
  // Three backticks may also hold code in a sentence.
  if (end - indent < 3 || (mark === '`' && info.includes('`'))) return null
  return { mark, length: end - indent, indent, language: info.split(/\s/, 1)[0] }
}

function closes(line: string, { mark, length }: Fence): boolean {
  const text = line.trim()
  return text.length >= length && [...text].every((character) => character === mark)
}

/** The cells of a row. A line that belongs to the text is written `\|`. */
function cells(line: string): string[] {
  const row = line.trim()
  const found: string[] = []
  let cell = ''
  for (let index = row[0] === '|' ? 1 : 0; index < row.length; index++) {
    if (row[index] === '\\' && row[index + 1] === '|') {
      cell += '|'
      index++
    } else if (row[index] === '|') {
      found.push(cell.trim())
      cell = ''
    } else {
      cell += row[index]
    }
  }
  if (!isBlank(cell)) found.push(cell.trim())
  return found
}

/** Where the text of each column stands, when [line] is the one under the head of a table. */
function columns(line: string | undefined): string[] | null {
  if (line === undefined || !line.includes('-') || !line.includes('|')) return null
  const found = cells(line)
  if (found.length === 0 || !found.every((cell) => /^:?-+:?$/.test(cell))) return null
  return found.map((cell) => {
    const end = cell.endsWith(':')
    if (cell.startsWith(':')) return end ? 'center' : 'left'
    return end ? 'right' : ''
  })
}

const startsTable = (lines: string[], index: number) =>
  lines[index].includes('|') && columns(lines[index + 1])?.length === cells(lines[index]).length

/** Whether a line starts something else than the paragraph above it goes on with. */
function interrupts(lines: string[], index: number): boolean {
  const line = lines[index]
  const text = line.trimStart()
  const marker = listMarker(line)
  return (
    text[0] === '>' ||
    heading(text) !== null ||
    horizontalRule(line) ||
    fence(line) !== null ||
    // A line that happens to start with a year is no list.
    (marker !== null && marker.body !== '' && (marker.number === null || marker.number === 1)) ||
    startsTable(lines, index)
  )
}

const definition = /^\[([^[\]]+)\]:\s*(?:<([^<>\s]+)>|([^\s<]\S*))(?:\s+(?:"([^"]*)"|'([^']*)'|\(([^()]*)\)))?$/

const footnoteDefinition = /^ {0,3}\[\^([^[\]\s]+)\]:(.*)$/

/** Takes `[^name]: text` out of the lines, with the indented lines that go on with it. */
function takeFootnotes(lines: string[]): { lines: string[]; texts: Footnotes['texts'] } {
  const rest: string[] = []
  const texts: Footnotes['texts'] = new Map()
  let open: Fence | null = null
  for (let index = 0; index < lines.length; index++) {
    const line = lines[index]
    const match = open ? null : footnoteDefinition.exec(line)
    if (!match) {
      open = open ? (closes(line, open) ? null : open) : fence(line)
      rest.push(line)
      continue
    }
    const words = [match[2].trim()]
    while (index + 1 < lines.length && indentOf(lines[index + 1]) >= 2 && !isBlank(lines[index + 1])) {
      words.push(lines[++index].trim())
    }
    if (!texts.has(match[1])) texts.set(match[1], words.join('\n').trim())
  }
  return { lines: rest, texts }
}

/** What the footnotes that are pointed to say, numbered, each with the way back. */
function footnoteSection(footnotes: Footnotes, options: InlineOptions): string {
  const items: string[] = []
  // One footnote may point to another, which adds to the list while it is read.
  // A map is walked in the order of its entries, with those added on the way.
  for (const [name, found] of footnotes.used) {
    const { number } = found
    const words = parseInline(footnotes.texts.get(name) ?? '', options)
    const back = Array.from({ length: found.times }, (_, time) => {
      const id = time > 0 ? `fnref-${number}-${time + 1}` : `fnref-${number}`
      const count = time > 0 ? `<sup>${time + 1}</sup>` : ''
      return `<a href="#${id}" class="footnote-backref" aria-label="Back to reference ${number}">\u21a9\ufe0e${count}</a>`
    }).join(' ')
    items.push(`<li id="fn-${number}">\n<p>${words} ${back}</p>\n</li>`)
  }
  return items.length > 0 ? `\n<section class="footnotes">\n<ol>\n${items.join('\n')}\n</ol>\n</section>` : ''
}

/** Collects `[name]: address "title"`, which may stand after the text that uses it. */
function findReferences(lines: string[]): LinkReferences {
  const found: LinkReferences = new Map()
  let open: Fence | null = null
  for (const line of lines) {
    if (open) {
      if (closes(line, open)) open = null
      continue
    }
    open = fence(line)
    const match = line.includes(']:') ? definition.exec(line.trim()) : null
    if (!match) continue
    const name = referenceName(match[1])
    if (!found.has(name)) found.set(name, { url: match[2] ?? match[3], title: match[4] ?? match[5] ?? match[6] })
  }
  return found
}

function codeBlock(code: string, language: string, highlight: boolean): Block {
  const body = highlight
    ? highlightCode(code, language)
        .map(({ text, kind }) => (kind ? `<span class="${codeTokenClass(kind)}">${escapeExact(text)}</span>` : escapeExact(text)))
        .join('')
    : escapeExact(code)
  return { html: `<pre><code${language ? ` class="language-${escapeExact(language)}"` : ''}>${body}</code></pre>` }
}

function headingBlock(level: number, text: string, { options, headingId }: Context): Block {
  const html = parseInline(text, options)
  return { html: `<h${level}${headingId?.(html) ?? ''}>${html}</h${level}>` }
}

function tableBlock(rows: string[], aligns: string[], { options }: Context): Block {
  const row = (line: string, tag: 'th' | 'td') => {
    const found = cells(line)
    return `<tr>${aligns
      .map((align, column) => `<${tag}${align ? ` align="${align}"` : ''}>${parseInline(found[column] ?? '', options)}</${tag}>`)
      .join('')}</tr>`
  }
  const [head, ...body] = rows
  const filled = body.length > 0 ? `\n<tbody>\n${body.map((line) => row(line, 'td')).join('\n')}\n</tbody>` : ''
  return { html: `<table>\n<thead>\n${row(head, 'th')}\n</thead>${filled}\n</table>` }
}

const toHtml = (blocks: Block[], tight = false) =>
  blocks.map((block) => (tight ? (block.text ?? block.html) : block.html)).join('\n')

/** An item, with the box of a task: `[ ] to do`, `[x] done`. */
function listItem(lines: string[], context: Context, depth: number): { blocks: Block[]; loose: boolean; task: boolean } {
  const task = /^\[([ xX])\]\s+(?=\S)/.exec(lines[0])
  if (!task) return { ...parseBlocks(lines, context, depth), task: false }
  const { blocks, loose } = parseBlocks([lines[0].slice(task[0].length), ...lines.slice(1)], context, depth)
  const [first, ...rest] = blocks
  if (first?.text === undefined) return { blocks, loose, task: false }
  const text = `<label><input type="checkbox" disabled${task[1] === ' ' ? '' : ' checked'} /> ${first.text}</label>`
  return { blocks: [{ html: `<p>${text}</p>`, text }, ...rest], loose, task: true }
}

/** The lines of a quote or of an item in a list. */
class Container {
  readonly lines: string[] = []
  private open: Fence | null = null

  constructor(first: string) {
    this.add(first)
  }

  add(line: string) {
    this.lines.push(line)
    this.open = this.open ? (closes(line, this.open) ? null : this.open) : fence(line)
  }

  /** Whether the next line may go on with the text of the last one, without the sign or the indent. */
  get endsInText(): boolean {
    const last = this.lines[this.lines.length - 1]
    return !(this.open || isBlank(last) || fence(last) || horizontalRule(last) || heading(last.trimStart()))
  }
}

/** Reads a list that starts at `index`, and tells where it ends. */
function listBlock(
  lines: string[],
  index: number,
  first: Marker,
  context: Context,
  depth: number,
): { block: Block; end: number; gap: boolean } {
  const items: ReturnType<typeof listItem>[] = []
  let loose = false
  let gap = false
  while (index < lines.length) {
    const marker = listMarker(lines[index])
    if (!marker || marker.mark !== first.mark || horizontalRule(lines[index])) break
    if (gap) loose = true
    gap = false
    const own = new Container(marker.body)
    for (index++; index < lines.length; index++) {
      const line = lines[index]
      if (isBlank(line)) own.add('')
      else if (indentOf(line) >= marker.column) own.add(line.slice(marker.column))
      else if (own.endsInText && !interrupts(lines, index) && !listMarker(line)) own.add(line.trimStart())
      else break
      gap = isBlank(line)
    }
    const item = listItem(own.lines, context, depth + 1)
    loose ||= item.loose
    items.push(item)
  }
  const tag = first.number === null ? 'ul' : 'ol'
  const start = first.number === null || first.number === 1 ? '' : ` start="${first.number}"`
  const inner = items.map(({ blocks, task }) => `<li${task ? ' class="task-list-item"' : ''}>${toHtml(blocks, !loose)}</li>`)
  return { block: { html: `<${tag}${start}>\n${inner.join('\n')}\n</${tag}>` }, end: index, gap }
}

/** A line of a quote without its `>`, and without the space after that. */
const withoutSign = (line: string) => widenIndent(line.slice(1), 1).replace(/^ /, '')

/** Reads lines into blocks. They are loose when an empty line stands between two of them. */
function parseBlocks(lines: string[], context: Context, depth: number): { blocks: Block[]; loose: boolean } {
  const blocks: Block[] = []
  let loose = false
  let gap = false
  let index = 0
  const add = (block: Block) => {
    if (gap && blocks.length > 0) loose = true
    gap = false
    blocks.push(block)
  }

  while (index < lines.length) {
    const line = lines[index]
    if (isBlank(line)) {
      gap = true
      index++
      continue
    }

    const open = fence(line)
    if (open) {
      const code: string[] = []
      for (index++; index < lines.length && !closes(lines[index], open); index++) {
        code.push(lines[index].slice(Math.min(open.indent, indentOf(lines[index]))))
      }
      index++
      add(codeBlock(code.join('\n'), open.language, context.highlight))
      continue
    }

    if (horizontalRule(line)) {
      add({ html: '<hr />' })
      index++
      continue
    }

    const marker = depth < maxDepth ? listMarker(line) : null
    if (marker && marker.body !== '') {
      const list = listBlock(lines, index, marker, context, depth)
      add(list.block)
      index = list.end
      gap = list.gap
      continue
    }

    if (indentOf(line) >= 4) {
      const code: string[] = []
      for (; index < lines.length && (isBlank(lines[index]) || indentOf(lines[index]) >= 4); index++) {
        code.push(lines[index].slice(4))
      }
      let end = code.length
      while (isBlank(code[end - 1])) end--
      add(codeBlock(code.slice(0, end).join('\n'), '', false))
      gap = end < code.length
      continue
    }

    const text = line.trimStart()
    const title = heading(text)
    if (title) {
      add(headingBlock(title.level, title.text, context))
      index++
      continue
    }

    if (text[0] === '>' && depth < maxDepth) {
      const quoted = new Container(withoutSign(text))
      for (index++; index < lines.length && !isBlank(lines[index]); index++) {
        const next = lines[index].trimStart()
        if (next[0] === '>') quoted.add(withoutSign(next))
        else if (quoted.endsInText && !interrupts(lines, index)) quoted.add(next)
        else break
      }
      const inner = toHtml(parseBlocks(quoted.lines, context, depth + 1).blocks)
      add({ html: `<blockquote>${inner ? `\n${inner}` : ''}\n</blockquote>` })
      continue
    }

    if (startsTable(lines, index)) {
      const aligns = columns(lines[index + 1])!
      const rows = [line]
      for (index += 2; index < lines.length && !isBlank(lines[index]) && !interrupts([lines[index]], 0); index++) {
        rows.push(lines[index])
      }
      add(tableBlock(rows, aligns, context))
      continue
    }

    if (definition.test(line.trim())) {
      index++
      continue
    }

    const words = [text]
    let level = 0
    for (index++; index < lines.length && !isBlank(lines[index]); index++) {
      const under = lines[index].trim()
      if (indentOf(lines[index]) < 4 && /^(?:=+|-+)$/.test(under)) {
        level = under[0] === '=' ? 1 : 2
        index++
        break
      }
      if (interrupts(lines, index)) break
      words.push(lines[index].trimStart())
    }
    const content = words.join('\n').trimEnd()
    if (level > 0) {
      add(headingBlock(level, content, context))
    } else {
      const inner = parseInline(content, context.options)
      add({ html: `<p>${inner}</p>`, text: inner })
    }
  }
  return { blocks, loose }
}

/** A text that is indented as a whole, such as one in the middle of code, is read as if it were not. */
function withoutCommonIndent(lines: string[]): string[] {
  let indent = Infinity
  for (const line of lines) if (!isBlank(line)) indent = Math.min(indent, indentOf(line))
  return indent > 0 && indent < Infinity ? lines.map((line) => line.slice(Math.min(indent, indentOf(line)))) : lines
}

/** The text a reader sees in a piece of HTML made by `parseInline`. */
function textOf(html: string): string {
  return html
    .replace(/<img [^>]*alt="([^"]*)"[^>]*>/g, '$1')
    .split(/<[^>]*>/)
    .join('')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&#61;/g, '=')
    .replace(/&amp;/g, '&')
}

/** Makes the ids that `parseHeadings` of the table of contents makes too, with a number after one that comes again. */
function headingIdAttribute(): (html: string) => string {
  const used = new Set<string>()
  return (html) => {
    const slug = textOf(html).toLowerCase().replace(/\s+/g, '-')
    let id = slug
    for (let again = 1; used.has(id); again++) id = `${slug}-${again}`
    used.add(id)
    return ` id="${escapeExact(id)}"`
  }
}

/** Reads Markdown, with the tables, tasks and struck text that GitHub adds to it, and writes HTML. */
export function parseMarkdown(content: string, options: BlockOptions = {}): string {
  const { headingIds, highlight = false, ...inline } = options
  const { lines, texts } = takeFootnotes(
    withoutCommonIndent(content.split(/\r\n?|\n/).map((line) => widenIndent(line))),
  )
  const footnotes: Footnotes = { texts, used: new Map() }
  const context: Context = {
    options: { ...inline, references: findReferences(lines), footnotes },
    highlight,
    headingId: headingIds ? headingIdAttribute() : undefined,
  }
  const body = toHtml(parseBlocks(lines, context, 0).blocks)
  return body + footnoteSection(footnotes, context.options)
}
