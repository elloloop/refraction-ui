import { escapeHtml } from './serialization.js'

/** What a button of the toolbar does to the text. */
export type RichEditorAction =
  | 'bold'
  | 'italic'
  | 'strikethrough'
  | 'code'
  | 'link'
  | 'heading'
  | 'blockquote'
  | 'list-item'
  | 'ordered-list'
  | 'undo'
  | 'redo'

export interface RichEditorTool {
  action: RichEditorAction
  /** Its name. */
  label: string
  /** Its name with its keys, shown under the pointer. */
  title: string
  /** Whether it is on while the text at the caret has its format. */
  toggles: boolean
}

const tool = (action: RichEditorAction, label: string, keys?: string, toggles = true): RichEditorTool => ({
  action,
  label,
  title: keys ? `${label} (${keys})` : label,
  toggles,
})

/** The buttons of the toolbar, in their groups. */
export const richEditorTools: readonly (readonly RichEditorTool[])[] = [
  [
    tool('bold', 'Bold', 'Ctrl+B'),
    tool('italic', 'Italic', 'Ctrl+I'),
    tool('strikethrough', 'Strikethrough'),
    tool('code', 'Code'),
    tool('link', 'Link'),
  ],
  [
    tool('heading', 'Heading'),
    tool('blockquote', 'Quote'),
    tool('list-item', 'Bullet List'),
    tool('ordered-list', 'Numbered List'),
  ],
  [tool('undo', 'Undo', 'Ctrl+Z', false), tool('redo', 'Redo', 'Ctrl+Y', false)],
]

/** The words of a rich editor that are no button of its toolbar. */
export const richEditorLabels = {
  toolbar: 'Formatting options',
  text: 'Rich text',
  placeholder: 'Start typing...',
  linkAddress: 'Link address',
  linkPlaceholder: 'https://',
  applyLink: 'Apply',
  removeLink: 'Remove',
} as const

const counted = (count: number, unit: string) => `${count} ${unit}${count === 1 ? '' : 's'}`

/** The words of the count below a text: how many characters it has, and how many words. */
export function countRichText(text: string): { chars: string; words: string } {
  const words = text.trim()
  return {
    chars: counted(text.length, 'char'),
    words: counted(words === '' ? 0 : words.split(/\s+/).length, 'word'),
  }
}

/**
 * What a person typed as the address of a link, as an `href`: `example.com` gets its `https://` and
 * `me@example.com` its `mailto:`. `null` for one that would run a script or open a file.
 */
export function richEditorLinkAddress(typed: string): string | null {
  const address = typed.trim()
  if (address === '' || /^(https?:\/\/|mailto:|tel:|[/#?.])/i.test(address)) return address
  // `example.com:8080` is a host with its port, and no scheme.
  if (/^[a-z][a-z\d+.-]*:(?!\d)/i.test(address)) return null
  return /^[^\s/@]+@[^\s/@]+$/.test(address) ? `mailto:${address}` : `https://${address}`
}

export interface RichTextChange {
  html: string
  /** The text as it reads, without its formats. */
  text: string
}

export interface RichTextOptions {
  /** The text cannot be changed. */
  readOnly?: boolean
  /** The most characters it takes. */
  maxLength?: number
  /** Told of each change that a person makes. */
  onChange?: (change: RichTextChange) => void
  /** Told which formats the text at the caret has, when that changes. */
  onActive?: (active: readonly RichEditorAction[]) => void
}

/** The text of an editor, in an element with `contenteditable`. */
export interface RichText {
  /** Does what a button of the toolbar does. `link` needs an address: see `startLink`. */
  run: (action: Exclude<RichEditorAction, 'link'>) => void
  /** Remembers what is selected, for as long as the address is typed elsewhere. The address of the link that is there, or ''. */
  startLink: () => string
  /** Goes back to what was selected, and links it. '' takes the link away; without an address everything stays. */
  endLink: (address?: string) => void
  getHTML: () => string
  getText: () => string
  /** Puts another text in its place. The caret stays where it is. */
  setContent: (html: string) => void
  destroy: () => void
}

const HEADINGS = 'h1, h2, h3, h4, h5, h6'
/** These show where the text goes, also while they are empty. */
const SHOWS_WITHOUT_TEXT = `img, hr, ul, ol, pre, blockquote, ${HEADINGS}`
/** What a key does together with Ctrl or Command. */
const KEYS: Record<string, string | undefined> = { b: 'bold', i: 'italic', z: 'undo', y: 'redo' }
/** NodeFilter.SHOW_TEXT */
const TEXT_NODES = 4

/**
 * Makes `content`, an element with `contenteditable`, the text of a rich editor: its formats, its keys,
 * its most characters, and `data-empty` while there is nothing in it. The adapters share it.
 */
export function createRichText(content: HTMLElement, options: () => RichTextOptions): RichText {
  const doc = content.ownerDocument
  /** What was selected when an address began to be typed. */
  let linked: Range | null = null
  let reported = ''

  const command = (name: string, value?: string) => {
    doc.execCommand?.(name, false, value)
  }

  const isOn = (name: string) => doc.queryCommandState?.(name) ?? false

  /** The text as it reads. A browser leaves a line break behind when all of it is deleted. */
  const getText = () => (content.textContent ? (content.innerText ?? content.textContent) : '')

  function showPlaceholder() {
    content.toggleAttribute('data-empty', getText().trim() === '' && !content.querySelector(SHOWS_WITHOUT_TEXT))
  }

  /** What is selected, while it is in this text. */
  function selected(): Range | null {
    const selection = doc.getSelection()
    if (!selection || selection.rangeCount === 0) return null
    const range = selection.getRangeAt(0)
    return content.contains(range.commonAncestorContainer) ? range : null
  }

  function select(range: Range) {
    const selection = doc.getSelection()
    selection?.removeAllRanges()
    selection?.addRange(range)
  }

  function selectAllOf(element: Node) {
    const range = doc.createRange()
    range.selectNodeContents(element)
    select(range)
  }

  /** The nearest element around the caret that matches, inside this text. */
  function around(selector: string): HTMLElement | null {
    const node = doc.getSelection()?.anchorNode
    if (!node || !content.contains(node)) return null
    const found = (node.nodeType === 1 ? (node as Element) : node.parentElement)?.closest<HTMLElement>(selector)
    return found && found !== content && content.contains(found) ? found : null
  }

  const states: [RichEditorAction, () => boolean][] = [
    ['bold', () => isOn('bold')],
    ['italic', () => isOn('italic')],
    ['strikethrough', () => isOn('strikeThrough')],
    ['code', () => around('code, pre') !== null],
    ['link', () => around('a') !== null],
    ['heading', () => around(HEADINGS) !== null],
    ['blockquote', () => around('blockquote') !== null],
    ['list-item', () => around('ul, ol')?.localName === 'ul'],
    ['ordered-list', () => around('ul, ol')?.localName === 'ol'],
  ]

  function reportActive() {
    if (!content.isConnected) return destroy()
    if (!selected()) return
    const active = states.filter(([, isActive]) => isActive()).map(([action]) => action)
    if (active.join() === reported) return
    reported = active.join()
    options().onActive?.(active)
  }

  function enforceMaxLength() {
    const { maxLength } = options()
    const text = getText()
    if (!maxLength || text.length <= maxLength) return
    content.innerText = text.slice(0, maxLength)
    selectAllOf(content)
    doc.getSelection()?.collapseToEnd()
  }

  function changed() {
    enforceMaxLength()
    showPlaceholder()
    options().onChange?.({ html: content.innerHTML, text: getText() })
  }

  // Cutting a text that is too long loses its formats, so a key that would make it so does nothing.
  function onBeforeInput(event: InputEvent) {
    const { maxLength } = options()
    const typed = ['insertText', 'insertParagraph', 'insertLineBreak'].includes(event.inputType)
    if (!typed || !maxLength || !doc.getSelection()?.isCollapsed) return
    if (getText().length + (event.data?.length ?? 1) > maxLength) event.preventDefault()
  }

  function onKeyDown(event: KeyboardEvent) {
    // Ctrl and Alt together write a character on some keyboards.
    if (options().readOnly || event.altKey || !(event.ctrlKey || event.metaKey)) return
    const key = event.key.toLowerCase()
    const name = key === 'z' && event.shiftKey ? 'redo' : KEYS[key]
    if (!name) return
    event.preventDefault()
    command(name)
    reportActive()
  }

  function toggleCode() {
    const code = around('code')
    const range = selected()
    if (code && !code.closest('pre')) {
      code.replaceWith(...code.childNodes)
      changed()
    } else if (around('pre')) {
      command('formatBlock', 'p')
    } else if (range && !range.collapsed) {
      const inserted = doc.createElement('code')
      try {
        range.surroundContents(inserted)
      } catch {
        return // It begins in one paragraph and ends in another.
      }
      selectAllOf(inserted)
      changed()
    } else {
      command('formatBlock', 'pre')
    }
  }

  /** The focus goes to the text, to what is selected there or was when an address began to be typed. */
  function goBack() {
    const range = linked ?? selected()?.cloneRange()
    content.focus()
    if (range) select(range)
    linked = null
  }

  /** Someone who goes back on their own chooses another place. */
  function forgetLinked() {
    linked = null
  }

  function run(action: Exclude<RichEditorAction, 'link'>) {
    goBack()
    switch (action) {
      case 'code':
        toggleCode()
        break
      case 'heading':
        command('formatBlock', around(HEADINGS) ? 'p' : 'h2')
        break
      case 'blockquote':
        if (around('blockquote')) command('outdent')
        else command('formatBlock', 'blockquote')
        break
      case 'strikethrough':
        command('strikeThrough')
        break
      case 'list-item':
        command('insertUnorderedList')
        break
      case 'ordered-list':
        command('insertOrderedList')
        break
      default:
        command(action)
    }
    showPlaceholder()
    reportActive()
  }

  function startLink() {
    linked = selected()?.cloneRange() ?? null
    return around('a')?.getAttribute('href') ?? ''
  }

  function endLink(address?: string) {
    goBack()
    if (address === undefined) return
    const link = around('a')
    if (link) selectAllOf(link)
    if (address === '') command('unlink')
    else if (selected()?.collapsed ?? true) command('insertHTML', `<a href="${escapeHtml(address)}">${escapeHtml(address)}</a>`)
    else command('createLink', address)
    showPlaceholder()
    reportActive()
  }

  /** How many characters lie before the caret. */
  function caretOffset(): number | null {
    const range = selected()
    if (!range) return null
    const before = doc.createRange()
    before.selectNodeContents(content)
    before.setEnd(range.endContainer, range.endOffset)
    return before.toString().length
  }

  function placeCaret(offset: number) {
    const range = doc.createRange()
    range.selectNodeContents(content)
    range.collapse(false)
    const texts = doc.createTreeWalker(content, TEXT_NODES)
    let left = offset
    for (let node = texts.nextNode(); node; node = texts.nextNode()) {
      const { length } = node as Text
      if (left <= length) {
        range.setStart(node, left)
        range.collapse(true)
        break
      }
      left -= length
    }
    select(range)
  }

  function setContent(html: string) {
    const caret = caretOffset()
    content.innerHTML = html
    linked = null
    if (caret !== null) placeCaret(caret)
    showPlaceholder()
  }

  function destroy() {
    content.removeEventListener('focus', forgetLinked)
    content.removeEventListener('input', changed)
    content.removeEventListener('beforeinput', onBeforeInput)
    content.removeEventListener('keydown', onKeyDown)
    doc.removeEventListener('selectionchange', reportActive)
  }

  content.addEventListener('focus', forgetLinked)
  content.addEventListener('input', changed)
  content.addEventListener('beforeinput', onBeforeInput)
  content.addEventListener('keydown', onKeyDown)
  doc.addEventListener('selectionchange', reportActive)
  showPlaceholder()

  return { run, startLink, endLink, getHTML: () => content.innerHTML, getText, setContent, destroy }
}
