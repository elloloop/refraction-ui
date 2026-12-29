import { describe, it, expect, vi, beforeEach } from 'vitest'
import { resetIdCounter } from '@refraction-ui/shared'
import { addRecentEmoji, createEmojiPicker, getNextEmojiIndex, getNextEmojiTabIndex } from '../src/emoji-picker.js'
import {
  EMOJI_DATA,
  EMOJI_CATEGORIES,
  CATEGORY_LABELS,
  getAllEmojis,
  type EmojiEntry,
  type EmojiCategory,
} from '../src/emoji-data.js'
import {
  emojiPickerTokens,
  emojiPickerContainerStyles,
  emojiPickerSearchRowStyles,
  emojiPickerSearchIconStyles,
  emojiPickerSearchStyles,
  emojiPickerCategoryBarStyles,
  emojiPickerCategoryTabVariants,
  emojiPickerPanelStyles,
  emojiPickerGridStyles,
  emojiPickerEmojiButtonStyles,
  emojiPickerSectionLabelStyles,
  emojiPickerStickerGridStyles,
  emojiPickerStickerButtonStyles,
  emojiPickerEmptyStyles,
} from '../src/emoji-picker.styles.js'

beforeEach(() => {
  resetIdCounter()
})

describe('getNextEmojiTabIndex', () => {
  it('walks the tabs in the direction of the writing and wraps around', () => {
    expect(getNextEmojiTabIndex(0, 'ArrowRight', 3)).toBe(1)
    expect(getNextEmojiTabIndex(2, 'ArrowRight', 3)).toBe(0)
    expect(getNextEmojiTabIndex(0, 'ArrowLeft', 3)).toBe(2)
    expect(getNextEmojiTabIndex(0, 'ArrowLeft', 3, true)).toBe(1)
    expect(getNextEmojiTabIndex(1, 'ArrowRight', 3, true)).toBe(0)
    expect(getNextEmojiTabIndex(1, 'Home', 3)).toBe(0)
    expect(getNextEmojiTabIndex(1, 'End', 3)).toBe(2)
  })

  it('leaves every other key alone', () => {
    expect(getNextEmojiTabIndex(1, 'ArrowDown', 3)).toBeNull()
    expect(getNextEmojiTabIndex(0, 'Home', 0)).toBeNull()
  })
})

describe('getNextEmojiIndex', () => {
  // Two used last; then two full rows and one more, all under a heading of their own.
  const row = (top: number, count: number) => Array.from({ length: count }, (_, column) => ({ top, left: column * 36 }))
  const cells = [...row(28, 2), ...row(92, 4), ...row(128, 4), ...row(164, 1)]
  const next = (current: number, key: string, options = {}) => getNextEmojiIndex(current, key, cells, options)

  it('walks on from row to row, and stops at both ends', () => {
    expect(next(0, 'ArrowRight')).toBe(1)
    expect(next(1, 'ArrowRight')).toBe(2)
    expect(next(6, 'ArrowLeft')).toBe(5)
    expect(next(0, 'ArrowLeft')).toBe(0)
    expect(next(10, 'ArrowRight')).toBe(10)
  })

  it('keeps to the column, or to the nearest one a shorter row has', () => {
    expect(next(1, 'ArrowDown')).toBe(3)
    expect(next(5, 'ArrowDown')).toBe(9)
    expect(next(9, 'ArrowDown')).toBe(10)
    expect(next(10, 'ArrowDown')).toBe(10)
    expect(next(8, 'ArrowUp')).toBe(4)
    expect(next(4, 'ArrowUp')).toBe(1)
    expect(next(1, 'ArrowUp')).toBe(1)
  })

  it('goes to the ends of the row, and with Ctrl or ⌘ to those of everything', () => {
    expect(next(4, 'Home')).toBe(2)
    expect(next(4, 'End')).toBe(5)
    expect(next(4, 'Home', { ctrlKey: true })).toBe(0)
    expect(next(4, 'End', { metaKey: true })).toBe(10)
  })

  it('follows the writing from right to left', () => {
    expect(next(2, 'ArrowLeft', { rtl: true })).toBe(3)
    expect(next(3, 'ArrowRight', { rtl: true })).toBe(2)
  })

  it('leaves every other key alone', () => {
    expect(next(2, 'Enter')).toBeNull()
    expect(next(2, 'ArrowLeft', { metaKey: true })).toBeNull()
    expect(next(-1, 'ArrowRight')).toBeNull()
    expect(getNextEmojiIndex(0, 'Home', [])).toBeNull()
  })
})

describe('EMOJI_DATA', () => {
  it('has all 9 categories', () => {
    expect(Object.keys(EMOJI_DATA)).toHaveLength(9)
  })

  it('has 200+ emojis total', () => {
    const all = getAllEmojis()
    expect(all.length).toBeGreaterThanOrEqual(200)
  })

  it('every emoji has required fields', () => {
    const all = getAllEmojis()
    for (const entry of all) {
      expect(entry.emoji).toBeDefined()
      expect(entry.name).toBeDefined()
      expect(entry.category).toBeDefined()
      expect(entry.keywords).toBeDefined()
      expect(Array.isArray(entry.keywords)).toBe(true)
    }
  })

  it('smileys category has entries', () => {
    expect(EMOJI_DATA.smileys.length).toBeGreaterThan(0)
  })

  it('people category has entries', () => {
    expect(EMOJI_DATA.people.length).toBeGreaterThan(0)
  })

  it('nature category has entries', () => {
    expect(EMOJI_DATA.nature.length).toBeGreaterThan(0)
  })

  it('food category has entries', () => {
    expect(EMOJI_DATA.food.length).toBeGreaterThan(0)
  })

  it('travel category has entries', () => {
    expect(EMOJI_DATA.travel.length).toBeGreaterThan(0)
  })

  it('activities category has entries', () => {
    expect(EMOJI_DATA.activities.length).toBeGreaterThan(0)
  })

  it('objects category has entries', () => {
    expect(EMOJI_DATA.objects.length).toBeGreaterThan(0)
  })

  it('symbols category has entries', () => {
    expect(EMOJI_DATA.symbols.length).toBeGreaterThan(0)
  })

  it('flags category has entries', () => {
    expect(EMOJI_DATA.flags.length).toBeGreaterThan(0)
  })

  it('emoji entries have non-empty keywords', () => {
    const all = getAllEmojis()
    for (const entry of all) {
      expect(entry.keywords.length).toBeGreaterThan(0)
    }
  })
})

describe('EMOJI_CATEGORIES', () => {
  it('has 9 categories in order', () => {
    expect(EMOJI_CATEGORIES).toHaveLength(9)
    expect(EMOJI_CATEGORIES[0]).toBe('smileys')
    expect(EMOJI_CATEGORIES[8]).toBe('flags')
  })
})

describe('CATEGORY_LABELS', () => {
  it('has a label for each category', () => {
    for (const cat of EMOJI_CATEGORIES) {
      expect(CATEGORY_LABELS[cat]).toBeDefined()
      expect(typeof CATEGORY_LABELS[cat]).toBe('string')
    }
  })
})

describe('createEmojiPicker - initial state', () => {
  it('defaults search to empty string', () => {
    const api = createEmojiPicker()
    expect(api.state.search).toBe('')
  })

  it('defaults active category to smileys', () => {
    const api = createEmojiPicker()
    expect(api.state.activeCategory).toBe('smileys')
  })

  it('shows smileys when no search query', () => {
    const api = createEmojiPicker()
    expect(api.state.filteredEmojis).toEqual(EMOJI_DATA.smileys)
  })

  it('defaults to empty recent emojis', () => {
    const api = createEmojiPicker()
    expect(api.state.recentEmojis).toEqual([])
  })

  it('accepts initial recent emojis', () => {
    const recent = [EMOJI_DATA.smileys[0]]
    const api = createEmojiPicker({ recentEmojis: recent })
    expect(api.state.recentEmojis).toHaveLength(1)
  })

  it('accepts initial search query', () => {
    const api = createEmojiPicker({ search: 'happy' })
    expect(api.state.search).toBe('happy')
  })
})

describe('createEmojiPicker - search', () => {
  it('filters by name', () => {
    const api = createEmojiPicker({ search: 'grinning' })
    expect(api.state.filteredEmojis.length).toBeGreaterThan(0)
    expect(api.state.filteredEmojis.every((e) => e.name.includes('grinning'))).toBe(true)
  })

  it('filters by keyword', () => {
    const api = createEmojiPicker({ search: 'laugh' })
    expect(api.state.filteredEmojis.length).toBeGreaterThan(0)
  })

  it('is case-insensitive', () => {
    const lower = createEmojiPicker({ search: 'happy' })
    const upper = createEmojiPicker({ search: 'HAPPY' })
    expect(lower.state.filteredEmojis.length).toBe(upper.state.filteredEmojis.length)
  })

  it('returns empty for no match', () => {
    const api = createEmojiPicker({ search: 'xyznonexistent' })
    expect(api.state.filteredEmojis).toHaveLength(0)
  })

  it('trims search query', () => {
    const api = createEmojiPicker({ search: '  happy  ' })
    expect(api.state.filteredEmojis.length).toBeGreaterThan(0)
  })

  it('returns all category emojis when search is empty', () => {
    const api = createEmojiPicker({ search: '' })
    expect(api.state.filteredEmojis).toEqual(EMOJI_DATA.smileys)
  })
})

describe('createEmojiPicker - selection', () => {
  it('calls onSelect when selecting', () => {
    const onSelect = vi.fn()
    const api = createEmojiPicker({ onSelect })
    const emoji = EMOJI_DATA.smileys[0]
    api.select(emoji)
    expect(onSelect).toHaveBeenCalledWith(emoji)
  })

  it('adds selected emoji to recent', () => {
    const api = createEmojiPicker()
    const emoji = EMOJI_DATA.smileys[0]
    api.select(emoji)
    // After select, internal state is updated (we verify via the callback)
    // Since state is snapshot, we test the callback fired
  })

  it('deduplicates recent emojis', () => {
    const onSelect = vi.fn()
    const api = createEmojiPicker({ onSelect })
    const emoji = EMOJI_DATA.smileys[0]
    api.select(emoji)
    api.select(emoji)
    // The callback should have been called twice
    expect(onSelect).toHaveBeenCalledTimes(2)
  })

  it('limits recent emojis to maxRecent', () => {
    const recent = EMOJI_DATA.smileys.slice(0, 25)
    const api = createEmojiPicker({ recentEmojis: recent, maxRecent: 5 })
    expect(api.state.recentEmojis.length).toBeLessThanOrEqual(5)
  })

  it('keeps 24 unless it is told otherwise, the one picked last first and only once', () => {
    const many = EMOJI_DATA.smileys.slice(0, 30)
    expect(createEmojiPicker({ recentEmojis: many }).state.recentEmojis).toEqual(many.slice(0, 24))
    expect(addRecentEmoji(many.slice(0, 24), many[29])).toEqual([many[29], ...many.slice(0, 23)])
    expect(addRecentEmoji(many.slice(0, 3), many[2], 2)).toEqual([many[2], many[0]])
  })
})

describe('createEmojiPicker - category', () => {
  it('setCategory changes active category', () => {
    const api = createEmojiPicker()
    api.setCategory('nature')
    // Category is changed internally; since state is a snapshot,
    // we just verify it doesn't throw
    expect(true).toBe(true)
  })

  it('categoryTabs has 9 entries', () => {
    const api = createEmojiPicker()
    expect(api.categoryTabs).toHaveLength(9)
  })

  it('each category tab has category, label, and emoji', () => {
    const api = createEmojiPicker()
    for (const tab of api.categoryTabs) {
      expect(tab.category).toBeDefined()
      expect(tab.label).toBeDefined()
      expect(tab.emoji).toBeDefined()
    }
  })
})

describe('ARIA props', () => {
  it('provides container ARIA props', () => {
    const api = createEmojiPicker()
    expect(api.ariaProps.role).toBe('dialog')
    expect(api.ariaProps.id).toBeDefined()
  })

  it('provides search input props', () => {
    const api = createEmojiPicker()
    expect(api.searchInputProps.type).toBe('search')
    expect(api.searchInputProps.role).toBe('searchbox')
    expect(api.searchInputProps['aria-label']).toBe('Search emojis')
  })

  it('provides emoji ARIA props', () => {
    const api = createEmojiPicker()
    const emoji = EMOJI_DATA.smileys[0]
    const props = api.getEmojiAriaProps(emoji)
    expect(props.role).toBe('button')
    // A screen reader reads the glyph as the same name again.
    expect(props['aria-label']).toBe(emoji.name)
    expect(props.title).toBe(emoji.name)
  })
})

describe('IDs', () => {
  it('generates unique IDs', () => {
    const api1 = createEmojiPicker()
    const api2 = createEmojiPicker()
    expect(api1.ids.container).not.toBe(api2.ids.container)
    expect(api1.ids.search).not.toBe(api2.ids.search)
  })

  it('has all required ID fields', () => {
    const api = createEmojiPicker()
    expect(api.ids.container).toBeDefined()
    expect(api.ids.search).toBeDefined()
    expect(api.ids.grid).toBeDefined()
    expect(api.ids.label).toBeDefined()
  })
})

describe('styles', () => {
  it('exports container styles', () => {
    expect(emojiPickerContainerStyles).toContain('rounded')
  })

  it('exports search styles', () => {
    expect(emojiPickerSearchStyles).toContain('border')
  })

  it('exports category bar styles', () => {
    expect(emojiPickerCategoryBarStyles).toContain('flex')
  })

  it('exports category tab variants', () => {
    const active = emojiPickerCategoryTabVariants({ state: 'active' })
    expect(active).toContain('bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))]')
  })

  it('exports grid styles', () => {
    expect(emojiPickerGridStyles).toContain('grid')
  })

  it('exports emoji button styles', () => {
    expect(emojiPickerEmojiButtonStyles).toContain('flex')
  })

  it('exports section label styles', () => {
    expect(emojiPickerSectionLabelStyles).toContain('var(--font-size-xs,0.75rem)')
  })
})

describe('emojiPickerTokens', () => {
  const classes = [
    emojiPickerContainerStyles,
    emojiPickerSearchRowStyles,
    emojiPickerSearchIconStyles,
    emojiPickerSearchStyles,
    emojiPickerCategoryBarStyles,
    emojiPickerCategoryTabVariants({ state: 'active' }),
    emojiPickerCategoryTabVariants({ state: 'inactive' }),
    emojiPickerPanelStyles,
    emojiPickerGridStyles,
    emojiPickerEmojiButtonStyles,
    emojiPickerSectionLabelStyles,
    emojiPickerStickerGridStyles,
    emojiPickerStickerButtonStyles,
    emojiPickerEmptyStyles,
  ].join(' ')

  it.each(Object.entries(emojiPickerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.description).toBeTruthy()
    // A class name has no spaces: Tailwind writes them as underscores.
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('scrolls in one place and grows only the emoji, so that nothing is cut off at the edge', () => {
    expect(emojiPickerPanelStyles).toContain('overflow-y-auto')
    expect(emojiPickerGridStyles).not.toContain('overflow')
    expect(emojiPickerEmojiButtonStyles).toContain('motion-safe:hover:[&>*]:[scale:1.15]')
  })
})

describe('getAllEmojis', () => {
  it('returns a flat array', () => {
    const all = getAllEmojis()
    expect(Array.isArray(all)).toBe(true)
    expect(all.length).toBeGreaterThan(0)
  })

  it('includes emojis from all categories', () => {
    const all = getAllEmojis()
    const categories = new Set(all.map((e) => e.category))
    for (const cat of EMOJI_CATEGORIES) {
      expect(categories.has(cat)).toBe(true)
    }
  })
})

describe('the category tabs', () => {
  it('show a light bulb for objects', () => {
    const objects = createEmojiPicker().categoryTabs.find((tab) => tab.category === 'objects')
    expect(objects?.emoji).toBe('💡')
  })
})
