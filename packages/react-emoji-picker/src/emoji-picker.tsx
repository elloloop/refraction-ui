import * as React from 'react'
import {
  RECENT_EMOJI_LIMIT,
  addRecentEmoji,
  createEmojiPicker,
  getAllEmojis,
  getNextEmojiIndex,
  getNextEmojiTabIndex,
  EMOJI_DATA,
  CATEGORY_LABELS,
  hasEmojiQuery,
  searchEmojis,
  unicodeEmojiRuns,
  DEFAULT_TWEMOJI_BASE_URL,
  STARTER_STICKER_SET,
  emojiPickerContainerStyles,
  emojiPickerSearchRowStyles,
  emojiPickerSearchIconStyles,
  emojiPickerSearchStyles,
  emojiPickerSearchClearRoomStyles,
  emojiPickerSearchClearStyles,
  emojiPickerCategoryBarStyles,
  emojiPickerCategoryTabVariants,
  emojiPickerGridStyles,
  emojiPickerEmojiButtonStyles,
  emojiPickerSectionLabelStyles,
  emojiPickerPanelStyles,
  emojiPickerStickerGridStyles,
  emojiPickerStickerButtonStyles,
  emojiPickerEmptyStyles,
  type EmojiCategory,
  type EmojiEntry,
  type StickerItem,
  type StickerSet,
} from '@refraction-ui/emoji-picker'
import { cn } from '@refraction-ui/shared'

/**
 * The emoji render seam: maps an emoji entry to a React node. Swap it to change
 * how glyphs are painted (native, Twemoji, Noto, Fluent, a Lottie player, …)
 * WITHOUT touching the data or the picker. The default is `twemojiRenderer`,
 * which lazily loads one small uniform SVG per glyph (WhatsApp-style "one look
 * everywhere"); `nativeEmojiRenderer` falls back to the OS glyph.
 */
export type EmojiRenderer = (emoji: EmojiEntry) => React.ReactNode

/** The sticker render seam: maps a sticker item to a React node. */
export type StickerRenderer = (sticker: StickerItem) => React.ReactNode

/** Renders the OS-native glyph (non-uniform across platforms). */
export const nativeEmojiRenderer: EmojiRenderer = (emoji) => emoji.emoji

/**
 * Renders a uniform Twemoji SVG (CC-BY 4.0 — attribution required, see the
 * package README). Unicode remains selectable text. The native glyph stays
 * visible until the artwork loads and returns if loading fails (e.g. offline).
 */
export function createTwemojiRenderer(baseUrl: string = DEFAULT_TWEMOJI_BASE_URL): EmojiRenderer {
  return (entry) => {
    const run = unicodeEmojiRuns(entry.emoji, baseUrl)[0]
    if (!run || run.emoji !== entry.emoji) return entry.emoji
    return <TwemojiGlyph key={run.url} emoji={entry.emoji} url={run.url} />
  }
}

function TwemojiGlyph({ emoji, url }: { emoji: string; url: string }) {
  const [loaded, setLoaded] = React.useState(false)
  const imageRef = React.useRef<HTMLImageElement>(null)
  React.useEffect(() => {
    // SSR images can finish loading before React attaches its load listener.
    const image = imageRef.current
    if (image?.complete) setLoaded(image.naturalWidth > 0)
  }, [url])
  return <span style={{ position: 'relative', display: 'inline-block' }}>
    <span style={{ opacity: loaded ? 0 : 1 }}>{emoji}</span>
    <img ref={imageRef} src={url} alt="" aria-hidden="true" referrerPolicy="no-referrer" draggable={false} loading="lazy"
      onLoad={() => setLoaded(true)} onError={() => setLoaded(false)}
      style={{ position: 'absolute', inset: 0, margin: 'auto', width: '1em', height: '1em', opacity: loaded ? 1 : 0 }}
      className="pointer-events-none select-none" />
  </span>
}

export const twemojiRenderer: EmojiRenderer = createTwemojiRenderer()

/** An inline SVG sticker. One that animates itself holds still for a person who asked for less motion. */
function SvgSticker({ source }: { source: string }) {
  const ref = React.useRef<HTMLSpanElement>(null)
  // React writes the picture again for a new object, which would start its animation over.
  const html = React.useMemo(() => ({ __html: source }), [source])
  React.useEffect(() => {
    if (!window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return
    ref.current?.querySelector('svg')?.pauseAnimations?.()
  }, [source])
  return (
    <span
      ref={ref}
      aria-hidden="true"
      className="block h-full w-full"
      dangerouslySetInnerHTML={html}
    />
  )
}

/**
 * Default sticker renderer. Handles inline SVG (`svg`, may self-animate via
 * SMIL) and image/animated-WebP URLs (`image`). For `lottie`, a host must
 * supply its own `stickerRenderer` with a Lottie player; the default shows the
 * static poster if `source` is a URL, else the label.
 */
export const defaultStickerRenderer: StickerRenderer = (sticker) => {
  if (sticker.kind === 'svg') return <SvgSticker source={sticker.source} />
  if (sticker.kind === 'image' || /^https?:|^data:/.test(sticker.source)) {
    return (
      <img
        src={sticker.source}
        alt={sticker.label}
        loading="lazy"
        draggable={false}
        className="pointer-events-none h-full w-full select-none object-contain"
      />
    )
  }
  return (
    <span className="line-clamp-2 text-center text-[length:var(--font-size-xs,0.75rem)] leading-4">
      {sticker.label}
    </span>
  )
}

export interface EmojiPickerProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect' | 'children'> {
  /** Fired with the selected emoji entry. */
  onSelect?: (emoji: EmojiEntry) => void
  /** Fired with the selected sticker. */
  onStickerSelect?: (sticker: StickerItem) => void
  /** What it searches for to start with. A new value takes the place of what is typed. */
  search?: string
  /**
   * The ones used last (most-recent-first), to start with. What is picked is
   * added, and shows on the next change of category or search, so that nothing
   * moves under the pointer.
   */
  recentEmojis?: EmojiEntry[]
  /** How many of the ones used last are kept. Default 24. */
  maxRecent?: number
  /** Emoji render seam. Default: uniform Twemoji. */
  emojiRenderer?: EmojiRenderer
  /** Base URL for Twemoji assets (self-host to avoid the public CDN). */
  twemojiBaseUrl?: string
  /**
   * Sticker sets for the sticker tab. Defaults to the bundled starter pack
   * where `onStickerSelect` is given, and to no sticker tab without it; pass
   * `[]` to hide the sticker tab entirely.
   */
  stickerSets?: StickerSet[]
  /** Sticker render seam. Default: `defaultStickerRenderer`. */
  stickerRenderer?: StickerRenderer
}

/** One emoji. There are hundreds, and as the focus moves only the two it concerns are drawn again. */
const EmojiCell = React.memo(function EmojiCell({
  id,
  isStop,
  onReach,
  emoji,
  render,
  onPick,
  getAriaProps,
}: {
  /** Tells it from every other one in the panel. */
  id: string
  /** Whether the Tab key stops here. */
  isStop: boolean
  /** Called with its `id` as it takes the focus. */
  onReach: (id: string) => void
  emoji: EmojiEntry
  render: EmojiRenderer
  onPick: (emoji: EmojiEntry) => void
  getAriaProps: (emoji: EmojiEntry) => Record<string, unknown>
}) {
  return (
    <button
      type="button"
      tabIndex={isStop ? 0 : -1}
      className={emojiPickerEmojiButtonStyles}
      onClick={() => onPick(emoji)}
      onFocus={() => onReach(id)}
      {...getAriaProps(emoji)}
    >
      <span>{render(emoji)}</span>
    </button>
  )
})

const stickerId = (set: StickerSet, sticker: StickerItem) => `sticker-${set.id}-${sticker.id}`

/** What a tab gives the render seam: the entry of its emoji, so that the tabs match the emoji below them. */
function tabEntry(glyph: string, label: string, among: readonly EmojiEntry[]): EmojiEntry {
  return (
    among.find(({ emoji }) => emoji === glyph) ?? {
      emoji: glyph,
      name: label,
      category: 'symbols',
      keywords: [],
      shortcode: '',
    }
  )
}

const STARTER_SETS = [STARTER_STICKER_SET]
const NO_SETS: StickerSet[] = []

export const EmojiPicker = React.forwardRef<HTMLDivElement, EmojiPickerProps>(
  function EmojiPicker(
    {
      onSelect,
      onStickerSelect,
      search: givenSearch = '',
      recentEmojis: initialRecent = [],
      maxRecent = RECENT_EMOJI_LIMIT,
      className,
      emojiRenderer,
      twemojiBaseUrl,
      stickerSets = onStickerSelect ? STARTER_SETS : NO_SETS,
      stickerRenderer = defaultStickerRenderer,
      ...props
    }: EmojiPickerProps,
    ref,
  ) {
  const searchRef = React.useRef<HTMLInputElement>(null)
  const [search, setSearch] = React.useState(givenSearch)
  const [lastGivenSearch, setLastGivenSearch] = React.useState(givenSearch)
  const [activeCategory, setActiveCategory] = React.useState<EmojiCategory>('smileys')
  const [chosenMode, setMode] = React.useState<'emoji' | 'sticker'>('emoji')
  const [recentEmojis, setRecentEmojis] = React.useState<EmojiEntry[]>(() => initialRecent.slice(0, maxRecent))
  // What is drawn of them: how they were at the last change of category or search.
  const [shownRecent, setShownRecent] = React.useState(recentEmojis)
  // The one that had the focus last. The Tab key comes back to it.
  const [reached, setReached] = React.useState<string>()

  // Stable renderer: an explicit prop wins, else a Twemoji renderer bound to
  // the (optional) custom base URL.
  const renderEmoji = React.useMemo<EmojiRenderer>(
    () => emojiRenderer ?? createTwemojiRenderer(twemojiBaseUrl),
    [emojiRenderer, twemojiBaseUrl],
  )

  // Headless core drives ARIA + ids only; the grid data is derived here so the
  // full-set fuzzy search (`searchEmojis`) can rank results.
  const idPrefix = `rfr-emoji-${React.useId()}`
  const api = React.useMemo(() => createEmojiPicker({ idPrefix }), [idPrefix])

  const searching = hasEmojiQuery(search)
  const filteredEmojis = React.useMemo(
    () => (searching ? searchEmojis(search) : EMOJI_DATA[activeCategory]),
    [searching, search, activeCategory],
  )

  const handleSelect = React.useCallback((emoji: EmojiEntry) => {
    setRecentEmojis((prev) => addRecentEmoji(prev, emoji, maxRecent))
    onSelect?.(emoji)
  }, [onSelect, maxRecent])

  const searchFor = (query: string) => {
    setSearch(query)
    setReached(undefined)
    setShownRecent(recentEmojis)
    // A search looks through the emoji, and ends on them.
    if (hasEmojiQuery(query)) setMode('emoji')
  }

  if (givenSearch !== lastGivenSearch) {
    setLastGivenSearch(givenSearch)
    searchFor(givenSearch)
  }

  const handleCategoryClick = (cat: EmojiCategory) => {
    searchFor('')
    setMode('emoji')
    setActiveCategory(cat)
  }

  const handleTabKeyDown = (event: React.KeyboardEvent<HTMLElement>) => {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const tabs = Array.from(event.currentTarget.querySelectorAll<HTMLElement>('[role="tab"]'))
    const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
    const next = getNextEmojiTabIndex(tabs.indexOf(event.target as HTMLElement), event.key, tabs.length, rtl)
    if (next === null) return
    event.preventDefault()
    tabs[next].focus()
    tabs[next].click()
  }

  const handlePanelKeyDown = (event: React.KeyboardEvent<HTMLElement>) => {
    if (event.altKey) return
    const cells = Array.from(event.currentTarget.querySelectorAll('button'))
    const next = getNextEmojiIndex(
      cells.indexOf(event.target as HTMLButtonElement),
      event.key,
      cells.map((cell) => cell.getBoundingClientRect()),
      {
        rtl: getComputedStyle(event.currentTarget).direction === 'rtl',
        ctrlKey: event.ctrlKey,
        metaKey: event.metaKey,
      },
    )
    if (next === null) return
    event.preventDefault()
    cells[next].focus()
  }

  const hasStickers = stickerSets.length > 0
  const mode = hasStickers ? chosenMode : 'emoji'
  const showStickers = mode === 'sticker' && !searching
  const stickerIcon = stickerSets[0]?.icon ?? '⭐'
  const stickerTab = React.useMemo(() => tabEntry(stickerIcon, 'Stickers', getAllEmojis()), [stickerIcon])
  const panelKey = searching ? 'search' : mode === 'sticker' ? 'sticker' : activeCategory

  // What is below the tabs is one stop of the Tab key; the arrow keys move inside it.
  const recentIds = searching ? [] : shownRecent.map((_, i) => `recent-${i}`)
  const ids = showStickers
    ? stickerSets.flatMap((set) => set.stickers.map((sticker) => stickerId(set, sticker)))
    : [...recentIds, ...filteredEmojis.map((_, i) => `emoji-${i}`)]
  const stop = reached !== undefined && ids.includes(reached) ? reached : ids[0]

  return (
    <div
      ref={ref}
      className={cn(emojiPickerContainerStyles, className)}
      {...api.ariaProps}
      aria-labelledby={props['aria-label'] ? undefined : api.ids.label}
      {...props}
    >
      <span id={api.ids.label} className="sr-only">Emoji picker</span>
      <div className={emojiPickerSearchRowStyles}>
        <input
          {...api.searchInputProps}
          ref={searchRef}
          className={cn(emojiPickerSearchStyles, search !== '' && emojiPickerSearchClearRoomStyles)}
          value={search}
          onChange={(e: React.ChangeEvent<HTMLInputElement>) => searchFor(e.target.value)}
          onKeyDown={(event: React.KeyboardEvent<HTMLInputElement>) => {
            if (event.key !== 'Escape' || search === '') return
            // Escape empties the field, and only that.
            event.preventDefault()
            event.stopPropagation()
            searchFor('')
          }}
        />
        <svg
          aria-hidden="true"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          className={emojiPickerSearchIconStyles}
        >
          <circle cx="11" cy="11" r="8" />
          <path d="m21 21-4.3-4.3" />
        </svg>
        {search !== '' && (
          <button
            type="button"
            aria-label="Clear search"
            className={emojiPickerSearchClearStyles}
            onClick={() => {
              searchFor('')
              searchRef.current?.focus()
            }}
          >
            <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M18 6 6 18M6 6l12 12" />
            </svg>
          </button>
        )}
      </div>

      {!searching && (
        <div
          className={emojiPickerCategoryBarStyles}
          role="tablist"
          aria-label="Emoji categories"
          onKeyDown={handleTabKeyDown}
        >
          {api.categoryTabs.map((tab) => (
            <button
              key={tab.category}
              type="button"
              role="tab"
              aria-selected={mode === 'emoji' && tab.category === activeCategory}
              // The row is one stop of the Tab key; the arrow keys move inside it.
              tabIndex={mode === 'emoji' && tab.category === activeCategory ? 0 : -1}
              className={emojiPickerCategoryTabVariants({
                state: mode === 'emoji' && tab.category === activeCategory ? 'active' : 'inactive',
              })}
              onClick={() => handleCategoryClick(tab.category)}
              title={tab.label}
              aria-label={tab.label}
            >
              <span>{renderEmoji(tabEntry(tab.emoji, tab.label, EMOJI_DATA[tab.category]))}</span>
            </button>
          ))}
          {hasStickers && (
            <button
              type="button"
              role="tab"
              aria-selected={mode === 'sticker'}
              tabIndex={mode === 'sticker' ? 0 : -1}
              className={emojiPickerCategoryTabVariants({
                state: mode === 'sticker' ? 'active' : 'inactive',
              })}
              onClick={() => {
                searchFor('')
                setMode('sticker')
              }}
              title="Stickers"
              aria-label="Stickers"
            >
              <span>{renderEmoji(stickerTab)}</span>
            </button>
          )}
        </div>
      )}

      {/* Keyed, so that a change of category, mode or search starts at the top and fades in. */}
      <div key={panelKey} className={emojiPickerPanelStyles} onKeyDown={handlePanelKeyDown}>
        {showStickers ? (
          <StickerPanel
            stickerSets={stickerSets}
            render={stickerRenderer}
            onPick={(s) => onStickerSelect?.(s)}
            stop={stop}
            onReach={setReached}
          />
        ) : (
          <>
            {recentIds.length > 0 && (
              <div>
                <div className={emojiPickerSectionLabelStyles}>Recent</div>
                <div className={emojiPickerGridStyles}>
                  {shownRecent.map((emoji, i) => (
                    <EmojiCell
                      key={recentIds[i]}
                      id={recentIds[i]}
                      isStop={recentIds[i] === stop}
                      onReach={setReached}
                      emoji={emoji}
                      render={renderEmoji}
                      onPick={handleSelect}
                      getAriaProps={api.getEmojiAriaProps}
                    />
                  ))}
                </div>
              </div>
            )}

            <div>
              {!searching && (
                <div className={emojiPickerSectionLabelStyles}>{CATEGORY_LABELS[activeCategory]}</div>
              )}
              {filteredEmojis.length === 0 ? (
                <div className={emojiPickerEmptyStyles}>No emojis found</div>
              ) : (
                <div className={emojiPickerGridStyles} role="grid">
                  {filteredEmojis.map((emoji, i) => (
                    <EmojiCell
                      key={`${emoji.emoji}-${i}`}
                      id={`emoji-${i}`}
                      isStop={`emoji-${i}` === stop}
                      onReach={setReached}
                      emoji={emoji}
                      render={renderEmoji}
                      onPick={handleSelect}
                      getAriaProps={api.getEmojiAriaProps}
                    />
                  ))}
                </div>
              )}
            </div>
          </>
        )}
      </div>
    </div>
  )
  },
)

function StickerPanel({
  stickerSets,
  render,
  onPick,
  stop,
  onReach,
}: {
  stickerSets: StickerSet[]
  render: StickerRenderer
  onPick: (sticker: StickerItem) => void
  /** The id of the sticker where the Tab key stops. */
  stop?: string
  onReach: (id: string) => void
}) {
  return (
    <>
      {stickerSets.map((set) => (
        <div key={set.id}>
          <div className={emojiPickerSectionLabelStyles}>{set.label}</div>
          {set.stickers.length === 0 ? (
            <div className={emojiPickerEmptyStyles}>No stickers yet</div>
          ) : (
            <div className={emojiPickerStickerGridStyles}>
              {set.stickers.map((sticker) => (
                <button
                  key={sticker.id}
                  type="button"
                  tabIndex={stickerId(set, sticker) === stop ? 0 : -1}
                  className={emojiPickerStickerButtonStyles}
                  onClick={() => onPick(sticker)}
                  onFocus={() => onReach(stickerId(set, sticker))}
                  aria-label={sticker.label}
                  title={sticker.label}
                >
                  {render(sticker)}
                </button>
              ))}
            </div>
          )}
        </div>
      ))}
    </>
  )
}
