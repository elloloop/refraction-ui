import {
  CATEGORY_LABELS,
  EMOJI_DATA,
  emojiPickerEmojiButtonStyles,
  emojiPickerEmptyStyles,
  emojiPickerGridStyles,
  emojiPickerSectionLabelStyles,
  emojiPickerStickerButtonStyles,
  emojiPickerStickerGridStyles,
  hasEmojiQuery,
  searchEmojis,
  unicodeEmojiHtml,
  type EmojiCategory,
  type EmojiEntry,
  type StickerItem,
  type StickerSet,
} from '@refraction-ui/emoji-picker'

const escape = (text: string) =>
  text.replace(/[&<>"]/g, (character) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[character]!)

/**
 * The glyph of an emoji: that of the system, or the artwork from `baseUrl`,
 * which is loaded as it comes into view.
 */
export const drawEmoji = (emoji: string, baseUrl?: string): string =>
  `<span>${baseUrl ? unicodeEmojiHtml(emoji, baseUrl).replace('<img ', '<img loading="lazy" ') : escape(emoji)}</span>`

/** What is below the tabs is one stop of the Tab key, the first of it to start with. */
const tabindex = (index: number) => `tabindex="${index === 0 ? 0 : -1}"`

const drawButton = ({ emoji, name, category }: EmojiEntry, index: number, baseUrl?: string) =>
  `<button type="button" role="button" ${tabindex(index)} class="${escape(emojiPickerEmojiButtonStyles)}" aria-label="${escape(name)}" title="${escape(name)}" data-rfr-emoji-btn data-emoji="${escape(emoji)}" data-name="${escape(name)}" data-emoji-category="${escape(category)}">${drawEmoji(emoji, baseUrl)}</button>`

const drawLabel = (text: string) => `<div class="${escape(emojiPickerSectionLabelStyles)}">${escape(text)}</div>`

/** What is below the tabs. The page and the script of the picker both draw it with this. */
export function drawEmojiPanel({
  category,
  search,
  recent,
  baseUrl,
}: {
  category: EmojiCategory
  search: string
  recent: EmojiEntry[]
  baseUrl?: string
}): string {
  const searching = hasEmojiQuery(search)
  const found = searching ? searchEmojis(search) : EMOJI_DATA[category]
  const before = searching ? [] : recent
  const buttons = (emojis: EmojiEntry[], first: number) =>
    emojis.map((emoji, index) => drawButton(emoji, first + index, baseUrl)).join('')
  const recents =
    before.length === 0
      ? ''
      : `<div>${drawLabel('Recent')}<div class="${escape(emojiPickerGridStyles)}">${buttons(before, 0)}</div></div>`
  const grid =
    found.length === 0
      ? `<div class="${escape(emojiPickerEmptyStyles)}">No emojis found</div>`
      : `<div class="${escape(emojiPickerGridStyles)}" role="grid">${buttons(found, before.length)}</div>`
  return `${recents}<div>${searching ? '' : drawLabel(CATEGORY_LABELS[category])}${grid}</div>`
}

function drawSticker({ kind, label, source }: StickerItem): string {
  if (kind === 'svg') return `<span aria-hidden="true" class="block h-full w-full">${source}</span>`
  if (kind === 'image' || /^https?:|^data:/.test(source))
    return `<img src="${escape(source)}" alt="${escape(label)}" loading="lazy" draggable="false" class="pointer-events-none h-full w-full select-none object-contain">`
  return `<span class="line-clamp-2 text-center text-[length:var(--font-size-xs,0.75rem)] leading-4">${escape(label)}</span>`
}

/** The stickers, set by set. */
export function drawStickerPanel(sets: StickerSet[]): string {
  let drawn = 0
  return sets
    .map(({ label, stickers }) => {
      const buttons = stickers.map(
        (sticker) =>
          `<button type="button" ${tabindex(drawn++)} class="${escape(emojiPickerStickerButtonStyles)}" aria-label="${escape(sticker.label)}" title="${escape(sticker.label)}" data-rfr-sticker="${escape(sticker.id)}">${drawSticker(sticker)}</button>`,
      )
      const content =
        stickers.length === 0
          ? `<div class="${escape(emojiPickerEmptyStyles)}">No stickers yet</div>`
          : `<div class="${escape(emojiPickerStickerGridStyles)}">${buttons.join('')}</div>`
      return `<div>${drawLabel(label)}${content}</div>`
    })
    .join('')
}
