import { generateId } from '@refraction-ui/shared'
import {
  EMOJI_DATA,
  EMOJI_CATEGORIES,
  CATEGORY_LABELS,
  getAllEmojis,
  type EmojiCategory,
  type EmojiEntry,
} from './emoji-data.js'

export interface EmojiPickerProps {
  /** Callback when an emoji is selected */
  onSelect?: (emoji: EmojiEntry) => void
  /** Initial search query */
  search?: string
  /** List of recently used emojis */
  recentEmojis?: EmojiEntry[]
  /** How many of the emoji used last are kept. Default 24. */
  maxRecent?: number
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
}

export interface EmojiPickerState {
  search: string
  activeCategory: EmojiCategory
  filteredEmojis: EmojiEntry[]
  recentEmojis: EmojiEntry[]
}

export interface EmojiPickerAPI {
  /** Current state */
  state: EmojiPickerState
  /** Set search query */
  setSearch(query: string): void
  /** Select an emoji */
  select(emoji: EmojiEntry): void
  /** Set active category tab */
  setCategory(category: EmojiCategory): void
  /** Category tabs with labels */
  categoryTabs: { category: EmojiCategory; label: string; emoji: string }[]
  /** ARIA props for the picker container */
  ariaProps: Record<string, string | number | boolean>
  /** ARIA props for the search input */
  searchInputProps: Record<string, unknown>
  /** Get ARIA props for an emoji button */
  getEmojiAriaProps(emoji: EmojiEntry): Record<string, unknown>
  /** Generated IDs */
  ids: {
    container: string
    search: string
    grid: string
    label: string
  }
}

const CATEGORY_ICONS: Record<EmojiCategory, string> = {
  smileys: '\u{1F600}',
  people: '\u{1F44B}',
  nature: '\u{1F436}',
  food: '\u{1F34E}',
  travel: '\u{1F697}',
  activities: '\u26BD',
  objects: '\u{1F4BB}',
  symbols: '\u2764\uFE0F',
  flags: '\u{1F3C1}',
}

/** How many of the emoji used last a picker keeps, unless it is told otherwise. */
export const RECENT_EMOJI_LIMIT = 24

/** The emoji used last after `picked`, the latest first and each of them once. */
export function addRecentEmoji(
  recent: readonly EmojiEntry[],
  picked: EmojiEntry,
  maxRecent = RECENT_EMOJI_LIMIT,
): EmojiEntry[] {
  return [picked, ...recent.filter(({ emoji }) => emoji !== picked.emoji)].slice(0, maxRecent)
}

export function createEmojiPicker(props: EmojiPickerProps = {}): EmojiPickerAPI {
  const {
    onSelect,
    search: initialSearch = '',
    recentEmojis: initialRecent = [],
    maxRecent = RECENT_EMOJI_LIMIT,
  } = props

  let searchQuery = initialSearch
  let activeCategory: EmojiCategory = 'smileys'
  let recentEmojis = [...initialRecent].slice(0, maxRecent)

  const containerId = props.idPrefix ? `${props.idPrefix}-container` : generateId('rfr-emoji-picker')
  const searchId = props.idPrefix ? `${props.idPrefix}-search` : generateId('rfr-emoji-search')
  const gridId = props.idPrefix ? `${props.idPrefix}-grid` : generateId('rfr-emoji-grid')
  const labelId = props.idPrefix ? `${props.idPrefix}-label` : generateId('rfr-emoji-label')

  function getFilteredEmojis(): EmojiEntry[] {
    if (searchQuery.trim()) {
      const query = searchQuery.toLowerCase().trim()
      return getAllEmojis().filter(
        (entry) =>
          entry.name.toLowerCase().includes(query) ||
          entry.keywords.some((kw) => kw.toLowerCase().includes(query)),
      )
    }
    return EMOJI_DATA[activeCategory]
  }

  function setSearch(query: string): void {
    searchQuery = query
  }

  function select(emoji: EmojiEntry): void {
    recentEmojis = addRecentEmoji(recentEmojis, emoji, maxRecent)
    onSelect?.(emoji)
  }

  function setCategory(category: EmojiCategory): void {
    activeCategory = category
    searchQuery = ''
  }

  const categoryTabs = EMOJI_CATEGORIES.map((cat) => ({
    category: cat,
    label: CATEGORY_LABELS[cat],
    emoji: CATEGORY_ICONS[cat],
  }))

  const ariaProps: Record<string, string | number | boolean> = {
    role: 'dialog',
    'aria-labelledby': labelId,
    id: containerId,
  }

  const searchInputProps: Record<string, unknown> = {
    type: 'search',
    role: 'searchbox',
    'aria-label': 'Search emojis',
    id: searchId,
    placeholder: 'Search emojis...',
    autoComplete: 'off',
  }

  function getEmojiAriaProps(emoji: EmojiEntry): Record<string, unknown> {
    return {
      role: 'button',
      'aria-label': emoji.name,
      title: emoji.name,
    }
  }

  return {
    state: {
      search: searchQuery,
      activeCategory,
      filteredEmojis: getFilteredEmojis(),
      recentEmojis,
    },
    setSearch,
    select,
    setCategory,
    categoryTabs,
    ariaProps,
    searchInputProps,
    getEmojiAriaProps,
    ids: {
      container: containerId,
      search: searchId,
      grid: gridId,
      label: labelId,
    },
  }
}

/**
 * The tab a key moves to in the row of categories, or null for any other key.
 * It wraps around at both ends.
 */
export function getNextEmojiTabIndex(
  current: number,
  key: string,
  count: number,
  rtl = false,
): number | null {
  if (count === 0) return null
  switch (key) {
    case rtl ? 'ArrowLeft' : 'ArrowRight':
      return (current + 1) % count
    case rtl ? 'ArrowRight' : 'ArrowLeft':
      return current <= 0 ? count - 1 : current - 1
    case 'Home':
      return 0
    case 'End':
      return count - 1
    default:
      return null
  }
}

/** Where an emoji stands, as `getBoundingClientRect` tells it. */
export interface EmojiCellPosition {
  top: number
  left: number
}

export interface EmojiGridKeyOptions {
  /** Whether the page is written from right to left. */
  rtl?: boolean
  /** With Ctrl or ⌘, Home and End go to the ends of everything there is, not of the row. */
  ctrlKey?: boolean
  metaKey?: boolean
}

/**
 * The emoji or sticker a key moves to below the tabs, or null for a key that
 * does not move. As many as fit stand in a row, in groups one below the other,
 * so rows and columns are read from where each one stands. At an edge the
 * index stays the same: the key is taken, and does not scroll the page.
 */
export function getNextEmojiIndex(
  current: number,
  key: string,
  cells: readonly EmojiCellPosition[],
  { rtl = false, ctrlKey = false, metaKey = false }: EmojiGridKeyOptions = {},
): number | null {
  const from = cells[current]
  if (!from) return null
  const last = cells.length - 1
  const all = cells.map((_, index) => index)
  const row = (top: number) => all.filter((index) => Math.abs(cells[index].top - top) < 1)
  const away = (index: number) => Math.abs(cells[index].left - from.left)
  const nearest = (tops: number[], pick: (...tops: number[]) => number) =>
    tops.length === 0 ? current : row(pick(...tops)).reduce((best, index) => (away(index) < away(best) ? index : best))
  const tops = cells.map((cell) => cell.top)

  if (ctrlKey || metaKey) return key === 'Home' ? 0 : key === 'End' ? last : null
  switch (key) {
    case rtl ? 'ArrowLeft' : 'ArrowRight':
      return Math.min(current + 1, last)
    case rtl ? 'ArrowRight' : 'ArrowLeft':
      return Math.max(current - 1, 0)
    case 'ArrowDown':
      return nearest(tops.filter((top) => top >= from.top + 1), Math.min)
    case 'ArrowUp':
      return nearest(tops.filter((top) => top <= from.top - 1), Math.max)
    case 'Home':
      return row(from.top)[0]
    case 'End':
      return row(from.top).at(-1)!
    default:
      return null
  }
}
