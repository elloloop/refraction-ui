import {
  emojiPickerCategoryTabVariants,
  getAllEmojis,
  getNextEmojiIndex,
  getNextEmojiTabIndex,
  hydrateUnicodeEmojiArtwork,
  type EmojiCategory,
  type EmojiEntry,
} from '@refraction-ui/emoji-picker'
import { drawEmojiPanel } from './emoji-panel.js'

const RECENT_LIMIT = 20
/** An emoji or a sticker. */
const CELL = '[data-rfr-emoji-btn], [data-rfr-sticker]'

/** Lets every emoji picker on the page search, change its category and tell what is picked. */
export function initEmojiPickers(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-emoji-picker]').forEach((root) => {
    if (root.hasAttribute('data-rfr-emoji-init')) return
    root.setAttribute('data-rfr-emoji-init', '')

    const search = root.querySelector<HTMLInputElement>('[data-rfr-emoji-search]')!
    const bar = root.querySelector<HTMLElement>('[data-rfr-emoji-categories]')!
    const tabs = [...bar.querySelectorAll<HTMLElement>('[role=tab]')]
    const stickers = root.querySelector<HTMLTemplateElement>('template[data-rfr-emoji-stickers]')
    const baseUrl = root.dataset.rfrEmojiNativeOnly === 'true' ? undefined : root.dataset.rfrEmojiBaseUrl
    let panel = root.querySelector<HTMLElement>('[data-rfr-emoji-panel]')!
    let recent: EmojiEntry[] = JSON.parse(root.dataset.rfrEmojiRecent ?? '[]')
    // The tab whose panel is shown: a category, or the stickers.
    let shown = root.dataset.rfrEmojiCategory!

    const showsStickers = () => shown === 'sticker' && !search.value

    function fill() {
      if (showsStickers()) panel.replaceChildren(stickers!.content.cloneNode(true))
      else panel.innerHTML = drawEmojiPanel({ category: shown as EmojiCategory, search: search.value, recent, baseUrl })
      hydrateUnicodeEmojiArtwork(panel)
      if (matchMedia('(prefers-reduced-motion: reduce)').matches)
        panel.querySelectorAll('svg').forEach((svg) => svg.pauseAnimations?.())
    }

    function show() {
      root.dataset.rfrEmojiCategory = shown
      bar.hidden = search.value !== ''
      for (const tab of tabs) {
        const chosen = tab.dataset.rfrEmojiCategoryTab === shown
        tab.setAttribute('aria-selected', String(chosen))
        tab.tabIndex = chosen ? 0 : -1
        tab.className = emojiPickerCategoryTabVariants({ state: chosen ? 'active' : 'inactive' })
      }
      // A new element, so that it starts at the top and fades in.
      const next = panel.cloneNode() as HTMLElement
      panel.replaceWith(next)
      panel = next
      fill()
    }

    hydrateUnicodeEmojiArtwork(root)
    search.addEventListener('input', () => {
      // A search looks through the emoji, and ends on them.
      if (search.value && shown === 'sticker') shown = 'smileys'
      show()
    })
    bar.addEventListener('click', (event) => {
      const tab = (event.target as Element).closest<HTMLElement>('[role=tab]')
      if (!tab) return
      shown = tab.dataset.rfrEmojiCategoryTab!
      search.value = ''
      show()
    })
    bar.addEventListener('keydown', (event) => {
      if (event.altKey || event.ctrlKey || event.metaKey) return
      const rtl = getComputedStyle(bar).direction === 'rtl'
      const next = getNextEmojiTabIndex(tabs.indexOf(event.target as HTMLElement), event.key, tabs.length, rtl)
      if (next === null) return
      event.preventDefault()
      tabs[next].focus()
      tabs[next].click()
    })
    // What is below the tabs is one stop of the Tab key, which comes back to where the focus was last.
    root.addEventListener('focusin', (event) => {
      if (!(event.target as Element).matches(CELL)) return
      for (const cell of panel.querySelectorAll<HTMLElement>(CELL)) cell.tabIndex = cell === event.target ? 0 : -1
    })
    root.addEventListener('keydown', (event) => {
      if (event.altKey) return
      const cells = [...panel.querySelectorAll<HTMLElement>(CELL)]
      const next = getNextEmojiIndex(
        cells.indexOf(event.target as HTMLElement),
        event.key,
        cells.map((cell) => cell.getBoundingClientRect()),
        { rtl: getComputedStyle(panel).direction === 'rtl', ctrlKey: event.ctrlKey, metaKey: event.metaKey },
      )
      if (next === null) return
      event.preventDefault()
      cells[next].focus()
    })
    root.addEventListener('click', (event) => {
      const button = (event.target as Element).closest<HTMLElement>(CELL)
      if (!button) return
      if (button.dataset.rfrSticker !== undefined) {
        const detail = { id: button.dataset.rfrSticker, label: button.getAttribute('aria-label') }
        root.dispatchEvent(new CustomEvent('rfr-sticker-select', { detail, bubbles: true }))
        return
      }
      const { emoji = '', name = '', emojiCategory = '' } = button.dataset
      const entry =
        getAllEmojis().find((one) => one.emoji === emoji) ??
        ({ emoji, name, category: emojiCategory as EmojiCategory, keywords: [], shortcode: '' })
      recent = [entry, ...recent.filter((one) => one.emoji !== emoji)].slice(0, RECENT_LIMIT)
      root.dispatchEvent(new CustomEvent('rfr-emoji-select', { detail: { emoji, name, category: emojiCategory }, bubbles: true }))
      if (search.value) return
      // The pressed emoji may be drawn anew, and the keyboard stays with it.
      const { scrollTop } = panel
      const inRecent = button.closest('[role=grid]') === null
      const focused = document.activeElement === button
      fill()
      panel.scrollTop = scrollTop
      const again = panel.querySelectorAll<HTMLElement>(`${inRecent ? '' : '[role=grid] '}[data-emoji="${CSS.escape(emoji)}"]`)[0]
      if (focused) again?.focus({ preventScroll: true })
    })
  })
}
