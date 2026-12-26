import {
  countRichText,
  createRichText,
  richEditorLinkAddress,
  type RichEditorAction,
  type RichTextOptions,
} from '@refraction-ui/rich-editor'

/** What a script of the page finds at an editor, as `__rfr_editor`. */
export interface RichEditorElementAPI {
  getHTML: () => string
  getText: () => string
  setContent: (html: string) => void
  clear: () => void
}

const editors = new WeakSet<Element>()

function initRichEditor(editor: HTMLElement): void {
  const content = editor.querySelector<HTMLElement>('[data-rfr-editor-content]')
  if (!content || editors.has(editor)) return
  editors.add(editor)

  const part = <T extends Element>(name: string) => editor.querySelector<T>(`[data-rfr-editor-${name}]`)
  const toolbar = part('toolbar')
  const linkButton = toolbar?.querySelector('[data-rfr-editor-action=link]')
  const linkRow = part<HTMLElement>('link')
  const linkAddress = part<HTMLInputElement>('link-address')
  const linkRemove = part<HTMLElement>('link-remove')
  const input = part<HTMLInputElement>('input')
  const chars = part('char-count')
  const words = part('word-count')
  const config: RichTextOptions = JSON.parse(editor.dataset.rfrRichEditorConfig ?? '{}')

  const text = createRichText(content, () => ({
    ...config,
    onActive: (active) => {
      for (const button of toolbar?.querySelectorAll<HTMLElement>('[aria-pressed]') ?? [])
        button.setAttribute('aria-pressed', String(active.includes(button.dataset.rfrEditorAction as RichEditorAction)))
    },
    onChange: (change) => {
      sync()
      editor.dispatchEvent(new CustomEvent('rfr:editor:change', { detail: change, bubbles: true }))
    },
  }))

  function showCount() {
    const count = countRichText(text.getText())
    if (chars) chars.textContent = count.chars
    if (words) words.textContent = count.words
  }

  function sync() {
    showCount()
    if (input) input.value = text.getHTML()
  }

  function showLinkRow(isShown: boolean) {
    if (linkRow) linkRow.hidden = !isShown
    linkButton?.setAttribute('aria-expanded', String(isShown))
  }

  function openLink() {
    if (!linkAddress || !linkRemove) return
    linkAddress.value = text.startLink()
    linkAddress.removeAttribute('aria-invalid')
    linkRemove.hidden = linkButton?.getAttribute('aria-pressed') !== 'true'
    showLinkRow(true)
    linkAddress.focus()
    linkAddress.select()
  }

  function closeLink(address?: string) {
    showLinkRow(false)
    text.endLink(address)
  }

  function applyLink() {
    if (!linkAddress) return
    const address = richEditorLinkAddress(linkAddress.value)
    if (address !== null) return closeLink(address)
    linkAddress.setAttribute('aria-invalid', 'true')
    linkAddress.focus()
  }

  // The selection stays in the text while a button is pressed.
  toolbar?.addEventListener('mousedown', (event) => event.preventDefault())

  toolbar?.addEventListener('click', (event) => {
    const button = (event.target as Element).closest<HTMLElement>('[data-rfr-editor-action]')
    if (!button) return
    const action = button.dataset.rfrEditorAction as RichEditorAction
    if (action !== 'link') text.run(action)
    else if (linkRow?.hidden) openLink()
    else closeLink()
  })

  part('link-apply')?.addEventListener('click', applyLink)
  linkRemove?.addEventListener('click', () => closeLink(''))
  linkAddress?.addEventListener('input', () => linkAddress.removeAttribute('aria-invalid'))
  linkAddress?.addEventListener('keydown', (event) => {
    // Neither the form nor the dialog around the editor hears of these.
    if (event.key === 'Enter') applyLink()
    else if (event.key === 'Escape') closeLink()
    else return
    event.preventDefault()
    event.stopPropagation()
  })
  content.addEventListener('focus', () => showLinkRow(false))

  const setContent = (html: string) => {
    text.setContent(html)
    sync()
  }
  const api: RichEditorElementAPI = { getHTML: text.getHTML, getText: text.getText, setContent, clear: () => setContent('') }
  Object.assign(editor, { __rfr_editor: api })

  showCount()
}

/** Lets the Astro `RichEditor` be written in: its text, its toolbar, its count and its field in a form. */
export function initRichEditors(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-rich-editor]').forEach(initRichEditor)
}
