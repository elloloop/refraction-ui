/** Escapes what would end or start a piece of HTML. */
export function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

/**
 * Escapes what has to arrive as it was written: code, and the values of
 * attributes. `sanitizeMarkdownHtml` takes away what looks like the attribute
 * of a script, such as ` onClick={…}`; behind an entity it does not.
 */
export function escapeExact(text: string): string {
  return escapeHtml(text).replace(/((?:^|[\s/])on\w+\s*|(?:href|src)\s*(?==\s*javascript))=/gi, '$1&#61;')
}

/** Escapes words, so that `either/on=1` is not cleaned away as the attribute of a script. */
const escapeText = (text: string) => escapeHtml(text).replace(/(\/on\w+\s*)=/gi, '$1&#61;')

/** The addresses that `[text][name]` and `[name]` lead to, by their name in small letters. */
export type LinkReferences = Map<string, { url: string; title?: string }>

export interface InlineOptions {
  linkResolver?: (url: string) => string
  /** Starts a new line for each one in the text. */
  lineBreaks?: boolean
  /** Shows pictures. Else each is a link of its description. */
  images?: boolean
  /** Whether the picture at this address is shown. Else it is a link of its description. */
  allowImage?: (url: string) => boolean
  references?: LinkReferences
  footnotes?: Footnotes
}

/** The footnotes of a text: what each says, and how often each has been pointed to. */
export interface Footnotes {
  texts: Map<string, string>
  /** In the order they are first pointed to, which numbers them. */
  used: Map<string, { number: number; times: number }>
}

/** A piece of the line that is read, and the marks for bold, italic or struck text that stand in it. */
interface Piece {
  /** What is finished: HTML that no mark changes any more. */
  html: string
  mark?: '*' | '_' | '~'
  /** How many of the marks are not used yet, and how many there were. */
  left: number
  length: number
  opens: boolean
  closes: boolean
  /** The tags that the marks became. */
  closing: string
  opening: string
}

const piece = (html: string): Piece => ({
  html,
  left: 0,
  length: 0,
  opens: false,
  closes: false,
  closing: '',
  opening: '',
})

const isSpace = (character: string) => /\s/.test(character)
const isPunctuation = (character: string) => /[!-/:-@[-`{-~]|\p{P}|\p{S}/u.test(character)

/** Marks open before a word and close after one. An underscore inside a word does neither. */
function marks(text: string, start: number, end: number): Piece {
  const mark = text[start] as '*' | '_' | '~'
  const before = text[start - 1] ?? ' '
  const after = text[end] ?? ' '
  const left = !isSpace(after) && (!isPunctuation(after) || isSpace(before) || isPunctuation(before))
  const right = !isSpace(before) && (!isPunctuation(before) || isSpace(after) || isPunctuation(after))
  const length = end - start
  return {
    ...piece(''),
    mark,
    left: length,
    length,
    opens: left && (mark !== '_' || !right || isPunctuation(before)),
    closes: right && (mark !== '_' || !left || isPunctuation(after)),
  }
}

function pairs(opener: Piece, closer: Piece): boolean {
  if (opener.mark !== closer.mark) return false
  if (opener.mark === '~') return opener.left === closer.left && opener.left <= 2
  // `**a*b**`: the mark in the middle belongs to neither side.
  const both = (opener.closes || closer.opens) && (opener.length + closer.length) % 3 === 0
  return !both || (opener.length % 3 === 0 && closer.length % 3 === 0)
}

/** Joins the pieces, with the tags of the marks that belong together. */
function join(pieces: Piece[]): string {
  const openers: number[] = []
  // Where the search for the first mark of a pair has ended in vain before.
  const floors: Record<string, number> = {}
  pieces.forEach((closer, index) => {
    if (!closer.mark) return
    while (closer.closes && closer.left > 0) {
      const kind = `${closer.mark}${closer.opens}${closer.mark === '~' ? closer.left : closer.length % 3}`
      const floor = floors[kind] ?? 0
      let at = openers.length - 1
      while (at >= 0 && openers[at] >= floor && !pairs(pieces[openers[at]], closer)) at--
      if (at < 0 || openers[at] < floor) {
        floors[kind] = index
        break
      }
      openers.length = at + 1
      const opener = pieces[openers[at]]
      const size = closer.mark === '~' ? closer.left : Math.min(opener.left, closer.left, 2)
      const tag = closer.mark === '~' ? 'del' : size === 2 ? 'strong' : 'em'
      opener.opening = `<${tag}>${opener.opening}`
      closer.closing += `</${tag}>`
      opener.left -= size
      closer.left -= size
      if (opener.left === 0) openers.pop()
    }
    if (closer.opens && closer.left > 0) openers.push(index)
  })
  return pieces
    .map(({ html, mark = '', left, closing, opening }) => closing + mark.repeat(left) + opening + html)
    .join('')
}

/** A script behind an address runs with the rights of the page, also behind characters nobody sees. */
const runsScript = (url: string) =>
  // eslint-disable-next-line no-control-regex
  /^(?:javascript|vbscript):/i.test(url.replace(/[\u0000-\u0020\u007f-\u009f]/g, ''))

const withoutEscapes = (text: string) => text.replace(/\\([!-/:-@[-`{-~])/g, '$1')

/** The description of a picture is escaped already. */
const escapeAlt = (html: string) => html.replace(/((?:^|[\s/])on\w+\s*)=/gi, '$1&#61;')

/** Names of addresses are the same in capitals, and with more room between the words. */
export const referenceName = (name: string) => name.trim().replace(/\s+/g, ' ').toLowerCase()

/** `(address "title")` after the text of a link. */
const target = /\(\s*(?:<([^<>\n]+)>|((?:[^\s()<]|\([^\s()]*\))+))(?:\s+(?:"([^"]*)"|'([^']*)'))?\s*\)/y
const reference = /\[([^[\]]*)\]/y
const wrappedAddress = /<((?:https?:\/\/|mailto:)[^\s<>]+|[\w.+-]+@[\w-]+(?:\.[\w-]+)+)>/iy
const bareAddress = /(?:https?:\/\/|www\.)[\p{L}\p{N}[][^\s<]*/iuy
/** The same in the text of a link, which its bracket ends. */
const bareAddressInLink = /(?:https?:\/\/|www\.)[\p{L}\p{N}[][^\s<\]]*/iuy
const entity = /&(?:#\d{1,7}|#x[\da-f]{1,6}|[a-z][a-z\d]{1,31});/iy

function matchAt(pattern: RegExp, text: string, index: number): RegExpExecArray | null {
  pattern.lastIndex = index
  return pattern.exec(text)
}

/** The point at the end of a sentence is no part of the address before it, nor is a bracket around it. */
function trimAddress(address: string): string {
  let end = address.length
  let open = 0
  for (const character of address) open += character === '(' ? 1 : character === ')' ? -1 : 0
  while (end > 0) {
    const last = address[end - 1]
    if (last === ')' && open < 0) open++
    else if (!`?!.,:;*_~'"`.includes(last)) break
    end--
  }
  return address.slice(0, end)
}

const titleAttribute = (title?: string) => (title ? ` title="${escapeExact(title)}"` : '')

/** Pictures in the description of a picture. More than these are read as links. */
const maxOpenImages = 8

/** The most characters in the name of an address. */
const maxNameLength = 999

const footnoteReference = /\[\^([^[\]\s]+)\]/y

/** The raised number that stands where `[^name]` is, and leads to what the footnote says. */
function footnoteNumber({ used }: Footnotes, name: string): string {
  const found = used.get(name) ?? { number: used.size + 1, times: 0 }
  used.set(name, found)
  const times = ++found.times
  const { number } = found
  const id = times > 1 ? `fnref-${number}-${times}` : `fnref-${number}`
  return `<sup class="footnote-ref"><a href="#fn-${number}" id="${id}">${number}</a></sup>`
}

/** The words of a paragraph or a heading as HTML. */
export function parseInline(text: string, options: InlineOptions = {}): string {
  const { linkResolver, lineBreaks = false, images = true, allowImage, references, footnotes } = options
  const pieces: Piece[] = []
  // The brackets that are open: the piece that holds each, and where its text begins.
  const brackets: Array<{ at: number; start: number; image: boolean; active: boolean }> = []
  let openImages = 0
  const unclosedTicks = new Set<number>()
  let plain = ''
  let index = 0

  const flush = () => {
    if (plain) pieces.push(piece(escapeText(plain)))
    plain = ''
  }
  const add = (html: string, end: number) => {
    flush()
    pieces.push(piece(html))
    index = end
  }
  const link = (html: string, url: string, title?: string) =>
    runsScript(url)
      ? html
      : `<a href="${escapeExact(linkResolver ? linkResolver(url) : url)}"${titleAttribute(title)}>${html}</a>`

  /** Turns everything since the last open bracket into a link or a picture. */
  const closeBracket = (url: string, title: string | undefined, end: number) => {
    flush()
    const { at, image } = brackets.pop()!
    // No link stands in another: neither an address in the text of this one …
    const html = join(pieces.splice(at).slice(1)).replace(/<\/?a\b[^>]*>/g, '')
    if (image) {
      openImages--
    } else {
      // … nor this one in the brackets around it.
      for (let around = brackets.length - 1; brackets[around]?.active; around--) {
        brackets[around].active = brackets[around].image
      }
    }
    if (image && images && !runsScript(url) && (!allowImage || allowImage(url))) {
      // Its text is escaped already, so what is between < and > is a tag made here.
      const alt = html.replace(/<img [^>]*alt="([^"]*)"[^>]*>/g, '$1').split(/<[^>]*>/).join('')
      const source = `src="${escapeExact(url)}" alt="${escapeAlt(alt)}"${titleAttribute(title)}`
      add(`<img ${source} loading="lazy" referrerpolicy="no-referrer" />`, end)
    } else {
      add(link(html, url, title), end)
    }
  }
  const dropBracket = () => {
    if (brackets.pop()!.image) openImages--
    plain += ']'
    index++
  }

  while (index < text.length) {
    const character = text[index]
    if (character === '\\') {
      const next = text[index + 1]
      if (next === '\n') {
        add('<br />\n', index + 2)
      } else if (next !== undefined && /[!-/:-@[-`{-~]/.test(next)) {
        plain += next
        index += 2
      } else {
        plain += character
        index++
      }
    } else if (character === '\n') {
      const hard = lineBreaks || plain.endsWith('  ')
      plain = plain.trimEnd()
      add(hard ? '<br />\n' : '\n', index + 1)
    } else if (character === '`') {
      let end = index
      while (text[end] === '`') end++
      const ticks = text.slice(index, end)
      let close = unclosedTicks.has(ticks.length) ? -1 : end
      while (close !== -1) {
        close = text.indexOf(ticks, close)
        if (close === -1) break
        let closeEnd = close
        while (text[closeEnd] === '`') closeEnd++
        if (closeEnd - close === ticks.length) break
        close = closeEnd
      }
      if (close === -1) {
        unclosedTicks.add(ticks.length)
        plain += ticks
        index = end
      } else {
        const code = text.slice(end, close).replace(/\n/g, ' ')
        // The spaces that keep a backtick of the code away from those around it.
        const spaced = code.startsWith(' ') && code.endsWith(' ') && code.trim() !== ''
        add(`<code>${escapeExact(spaced ? code.slice(1, -1) : code)}</code>`, close + ticks.length)
      }
    } else if (character === '*' || character === '_' || character === '~') {
      let end = index
      while (text[end] === character) end++
      flush()
      pieces.push(marks(text, index, end))
      index = end
    } else if (
      character === '[' &&
      text[index + 1] === '^' &&
      footnotes?.texts.has(matchAt(footnoteReference, text, index)?.[1] ?? '')
    ) {
      const name = matchAt(footnoteReference, text, index)![1]
      add(footnoteNumber(footnotes, name), footnoteReference.lastIndex)
    } else if (character === '[' || (character === '!' && text[index + 1] === '[')) {
      const image = character === '!' && openImages < maxOpenImages
      flush()
      index += character === '!' ? 2 : 1
      brackets.push({ at: pieces.length, start: index, image, active: true })
      pieces.push(piece(character === '!' ? '![' : '['))
      if (image) openImages++
    } else if (character === ']' && brackets.length > 0) {
      const { start, active } = brackets[brackets.length - 1]
      const match = active ? matchAt(target, text, index + 1) : null
      const named = active && !match ? matchAt(reference, text, index + 1) : null
      if (match) {
        closeBracket(withoutEscapes(match[1] ?? match[2]), match[3] ?? match[4], target.lastIndex)
      } else {
        const own = index - start <= maxNameLength ? text.slice(start, index) : ''
        const found = active && references?.size ? references.get(referenceName(named?.[1] || own)) : undefined
        if (found) closeBracket(found.url, found.title, named ? reference.lastIndex : index + 1)
        else dropBracket()
      }
    } else if (character === '<') {
      const match = matchAt(wrappedAddress, text, index)
      if (match) {
        const url = match[1].includes(':') ? match[1] : `mailto:${match[1]}`
        add(link(escapeText(match[1]), url), wrappedAddress.lastIndex)
      } else {
        plain += character
        index++
      }
    } else if (character === '&') {
      const match = matchAt(entity, text, index)
      if (match) {
        add(match[0], entity.lastIndex)
      } else {
        plain += character
        index++
      }
    } else if (/[hw]/i.test(character) && !/[\w/@.-]/.test(text[index - 1] ?? ' ')) {
      const match = matchAt(brackets.length > 0 ? bareAddressInLink : bareAddress, text, index)
      if (match) {
        const address = trimAddress(match[0])
        add(link(escapeText(address), /^www\./i.test(address) ? `http://${address}` : address), index + address.length)
      } else {
        plain += character
        index++
      }
    } else {
      plain += character
      index++
    }
  }
  flush()
  return join(pieces)
}
