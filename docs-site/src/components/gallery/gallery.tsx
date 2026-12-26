'use client'

import { memo, useCallback, useDeferredValue, useEffect, useMemo, useRef, useState } from 'react'
import { useRouter } from 'next/navigation'
import { Button } from '@refraction-ui/react-button'
import { EmptyState } from '@refraction-ui/react-empty-state'
import { Input } from '@refraction-ui/react-input'
import { Keycap } from '@refraction-ui/react-keycap'
import {
  categories,
  components,
  hrefOf,
  searchCatalog,
  searchTerms,
  type CatalogCategory,
} from '@/app/components/catalog'
import { Icon } from '../icons'
import { Board } from './board'
import { ThemePrism } from './theme-prism'
import { Tile } from './tile'

/** Four columns, which every category fills to its last row. */
const grid = 'grid grid-flow-dense gap-x-5 gap-y-8 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 2xl:gap-x-6 2xl:gap-y-10'

/** Every other large tile stands at the end of its row, to change the pace of the page. */
const onTheRight = new Set(
  components
    .filter(({ size }) => size === 'lead')
    .filter((_, i) => i % 2 === 0)
    .map(({ slug }) => slug),
)

const Section = memo(function Section({ category }: { category: CatalogCategory }) {
  const [all, setAll] = useState(false)

  return (
    <section id={category.id} aria-labelledby={`${category.id}-name`} className="scroll-mt-8 pt-10 sm:pt-16 sm:first:pt-10">
      <div className="mb-5 flex items-end justify-between gap-4 sm:mb-6">
        <div className="sm:flex sm:items-baseline sm:gap-3">
          <h2
            id={`${category.id}-name`}
            className="text-2xl tracking-tight text-foreground [font-family:var(--font-heading)]"
          >
            {category.name}
          </h2>
          <p className="text-sm text-muted-foreground sm:text-[0.9375rem]">{category.about}</p>
        </div>
        <Button
          variant="ghost"
          size="sm"
          onClick={() => setAll(!all)}
          aria-expanded={all}
          className="-mr-3 shrink-0 sm:hidden"
        >
          {all ? 'Show fewer' : `See all ${category.components.length}`}
        </Button>
      </div>
      {/* On a phone a category is a row to swipe through, until it is asked for whole. It does not
          snap to a tile: with scroll snapping here, Chrome can stop answering swipes on the whole page. */}
      <ul
        data-layout={all ? 'list' : 'row'}
        className={`${grid} max-sm:data-[layout=row]:-mx-4 max-sm:data-[layout=row]:flex max-sm:data-[layout=row]:scroll-px-4 max-sm:data-[layout=row]:gap-3 max-sm:data-[layout=row]:overflow-x-auto max-sm:data-[layout=row]:px-4 max-sm:data-[layout=row]:pb-2 max-sm:data-[layout=row]:[scrollbar-width:none]`}
      >
        {category.components.map((component) => (
          <Tile key={component.slug} component={component} right={onTheRight.has(component.slug)} />
        ))}
      </ul>
    </section>
  )
})

/** The category that is being looked at. */
function useCurrentCategory(paused: boolean) {
  const [current, setCurrent] = useState<string>()

  useEffect(() => {
    if (paused) return
    const visible = new Set<string>()
    const observer = new IntersectionObserver(
      (entries) => {
        for (const { target, isIntersecting } of entries) {
          if (isIntersecting) visible.add(target.id)
          else visible.delete(target.id)
        }
        setCurrent(categories.find(({ id }) => visible.has(id))?.id)
      },
      { rootMargin: '-140px 0px -65% 0px' },
    )
    for (const { id } of categories) {
      const section = document.getElementById(id)
      if (section) observer.observe(section)
    }
    return () => observer.disconnect()
  }, [paused])

  return current
}

function CategoryLinks({ current, onGo }: { current?: string; onGo: (event: React.MouseEvent, id: string) => void }) {
  const row = useRef<HTMLDivElement>(null)

  useEffect(() => {
    const box = row.current
    if (!box) return
    const link = box.querySelector<HTMLElement>('[aria-current]')
    if (link) box.scrollTo({ left: link.offsetLeft - (box.clientWidth - link.offsetWidth) / 2 })
    // Back above the first category: the row starts at its beginning again.
    else if (box.getBoundingClientRect().top > 80) box.scrollTo({ left: 0 })
  }, [current])

  return (
    <nav
      ref={row}
      aria-label="Categories"
      className="relative flex min-w-0 flex-1 items-center gap-1 overflow-x-auto [scrollbar-width:none] [mask-image:linear-gradient(to_right,transparent,black_1rem,black_calc(100%-1.5rem),transparent)] pl-2 pr-6 max-sm:group-focus-within/bar:hidden max-sm:group-data-[searching=true]/bar:hidden"
    >
      {categories.map(({ id, short }) => (
        <a
          key={id}
          href={`#${id}`}
          onClick={(event) => onGo(event, id)}
          aria-current={id === current ? 'true' : undefined}
          className="relative flex h-9 shrink-0 items-center rounded-[calc(var(--radius)-2px)] px-2.5 text-sm text-muted-foreground transition-colors after:absolute after:inset-x-2.5 after:bottom-0.5 after:h-0.5 after:-skew-x-[40deg] after:bg-primary after:opacity-0 after:transition-opacity hover:text-foreground focus-visible:[outline-offset:-2px] aria-[current]:font-medium aria-[current]:text-foreground aria-[current]:after:opacity-100"
        >
          {short}
        </a>
      ))}
    </nav>
  )
}

/** The tile an arrow key leads to: the closest one that way, by where they are on the screen. */
function neighbour(from: HTMLElement, key: string, tiles: HTMLElement[]) {
  const box = (tile: HTMLElement) => tile.closest('li')!.getBoundingClientRect()
  const here = box(from)
  let best: HTMLElement | undefined
  let least = Infinity
  for (const tile of tiles) {
    if (tile === from) continue
    const there = box(tile)
    const dx = there.left + there.width / 2 - (here.left + here.width / 2)
    const dy = there.top + there.height / 2 - (here.top + here.height / 2)
    const overlapsRow = there.top < here.bottom && there.bottom > here.top
    const ahead = {
      ArrowRight: overlapsRow && there.left >= here.right - 1,
      ArrowLeft: overlapsRow && there.right <= here.left + 1,
      ArrowDown: there.top >= here.bottom - 1,
      ArrowUp: there.bottom <= here.top + 1,
    }[key]
    if (!ahead) continue
    const sideways = key === 'ArrowLeft' || key === 'ArrowRight'
    const distance = sideways ? Math.abs(dx) + Math.abs(dy) * 2 : Math.abs(dy) * 3 + Math.abs(dx)
    if (distance < least) [best, least] = [tile, distance]
  }
  return best
}

const isTyping = (target: EventTarget | null) =>
  target instanceof HTMLElement && (target.isContentEditable || /^(input|textarea|select)$/i.test(target.tagName))

export function Gallery() {
  const router = useRouter()
  const field = useRef<HTMLInputElement>(null)
  const body = useRef<HTMLDivElement>(null)
  const bar = useRef<HTMLDivElement>(null)
  /** Where the page was before the search, to go back to. */
  const before = useRef(0)
  /** The category a click asked for while a search hid it. */
  const wanted = useRef<string>(undefined)
  const [query, setQuery] = useState('')
  const asked = useDeferredValue(query)
  const terms = useMemo(() => searchTerms(asked), [asked])
  const matches = useMemo(() => searchCatalog(asked), [asked])
  const searching = terms.length > 0
  const current = useCurrentCategory(searching)

  const search = useCallback((next: string) => {
    setQuery((last) => {
      if (!last.trim() && next.trim()) before.current = window.scrollY
      return next
    })
    const url = new URL(window.location.href)
    if (next.trim()) url.searchParams.set('q', next)
    else url.searchParams.delete('q')
    window.history.replaceState(window.history.state, '', url)
  }, [])

  useEffect(() => {
    const shared = new URLSearchParams(window.location.search).get('q')
    if (shared) setQuery(shared)
  }, [])

  // The results start under the bar, wherever the page had been scrolled to.
  const wasSearching = useRef(false)
  useEffect(() => {
    if (searching === wasSearching.current) return
    wasSearching.current = searching
    const top = (body.current?.offsetTop ?? 0) - 56 - (bar.current?.offsetHeight ?? 0)
    if (searching) {
      if (window.scrollY > top) window.scrollTo({ top, behavior: 'instant' })
    } else if (wanted.current) {
      window.location.hash = wanted.current
      wanted.current = undefined
    } else if (before.current > top) window.scrollTo({ top: before.current, behavior: 'instant' })
  }, [searching])

  const go = (event: React.MouseEvent, id: string) => {
    if (!searching) return
    event.preventDefault()
    wanted.current = id
    search('')
  }

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      const slash = event.key === '/' && !event.metaKey && !event.ctrlKey && !event.altKey && !isTyping(event.target)
      const palette = event.key.toLowerCase() === 'k' && (event.metaKey || event.ctrlKey) && !event.shiftKey
      if (!slash && !palette) return
      event.preventDefault()
      field.current?.focus({ preventScroll: true })
      field.current?.select()
    }
    document.addEventListener('keydown', onKeyDown)
    return () => document.removeEventListener('keydown', onKeyDown)
  }, [])

  const tiles = () =>
    Array.from(body.current?.querySelectorAll<HTMLElement>('[data-tile]') ?? []).filter(
      (tile) => tile.offsetParent !== null,
    )

  const onFieldKeyDown = (event: React.KeyboardEvent) => {
    if (event.key === 'Escape') {
      event.preventDefault()
      if (query) search('')
      else field.current?.blur()
    } else if (event.key === 'ArrowDown') {
      event.preventDefault()
      const shown = tiles()
      // Without a search, on from what is on the screen and not from the top.
      const next = searching ? shown[0] : shown.find((tile) => tile.closest('li')!.getBoundingClientRect().top > 100)
      next?.focus()
    } else if (event.key === 'Enter' && matches[0]) {
      event.preventDefault()
      router.push(hrefOf(matches[0].component))
    }
  }

  const onTilesKeyDown = (event: React.KeyboardEvent) => {
    const from = event.target as HTMLElement
    if (!from.matches('[data-tile]') || event.metaKey || event.ctrlKey || event.altKey) return
    if (event.key === 'Escape') {
      field.current?.focus({ preventScroll: true })
      return
    }
    if (!event.key.startsWith('Arrow')) return
    const next = neighbour(from, event.key, tiles())
    if (!next && event.key !== 'ArrowUp') return
    event.preventDefault()
    if (next) next.focus()
    else field.current?.focus()
  }

  return (
    <div className="mx-auto max-w-[1720px] px-4 pb-24 sm:px-6 lg:px-10">
      <div className="grid items-end gap-6 pb-2 pt-2 sm:pt-4 lg:grid-cols-2 lg:gap-16 lg:pb-8 lg:pt-6">
        {/* Room for two lines, so that a theme with wide letters does not move the page. */}
        <div className="flex min-h-[8.5rem] flex-col justify-end sm:min-h-[10.5rem]">
          <h1 className="text-balance text-[clamp(1.75rem,8.9vw,3.75rem)] leading-[1.06] text-foreground [font-family:var(--font-heading)] lg:text-[2.875rem] xl:text-[3.75rem]">
            Every component, live
          </h1>
          <p className="mt-3 max-w-[36rem] text-balance text-base text-muted-foreground sm:text-lg">
            {components.length} components in {categories.length} families. Pick a theme, and all of them wear it.
          </p>
        </div>
        <ThemePrism />
      </div>
      <Board />

      <div
        ref={bar}
        data-searching={Boolean(query)}
        className="group/bar sticky top-14 z-30 -mx-4 border-b border-border bg-background px-4 sm:-mx-6 sm:px-6 lg:-mx-10 lg:px-10"
      >
        <div className="flex h-14 items-center gap-3">
          <div
            role="search"
            className="relative w-10 shrink-0 transition-[width] duration-200 focus-within:w-full group-data-[searching=true]/bar:w-full motion-reduce:transition-none sm:w-64 sm:focus-within:w-64 sm:group-data-[searching=true]/bar:w-64"
          >
            <Input
              ref={field}
              type="search"
              value={query}
              onChange={(event) => search(event.target.value)}
              onKeyDown={onFieldKeyDown}
              leadingIcon={<Icon name="search" />}
              aria-label="Search components"
              aria-describedby="found"
              placeholder="Search components"
              autoComplete="off"
              spellCheck={false}
              className="[--rfr-input-height:2.25rem] group-data-[searching=true]/bar:pr-9 max-sm:pr-0 max-sm:[--rfr-input-font-size:1rem] max-sm:[--rfr-input-height:2.5rem] max-sm:not-focus:placeholder:text-transparent [&::-webkit-search-cancel-button]:hidden"
            />
            {query ? (
              <button
                type="button"
                onClick={() => {
                  search('')
                  field.current?.focus({ preventScroll: true })
                }}
                aria-label="Clear the search"
                className="absolute inset-y-0 right-0 flex w-9 items-center justify-center rounded-[calc(var(--radius)-2px)] text-muted-foreground hover:text-foreground focus-visible:[outline-offset:-2px]"
              >
                <Icon name="close" width={14} height={14} />
              </button>
            ) : (
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-y-0 right-2 hidden items-center sm:flex"
              >
                <Keycap size="sm" legend="/" />
              </span>
            )}
          </div>
          <CategoryLinks current={current} onGo={go} />
        </div>
      </div>

      <div ref={body} onKeyDown={onTilesKeyDown}>
        <p id="found" role="status" className={searching && matches.length ? 'pb-5 pt-8 text-sm text-muted-foreground' : 'sr-only'}>
          {searching && (
            <>
              <span className="font-medium text-foreground">
                {matches.length === 1 ? '1 component' : `${matches.length} components`}
              </span>{' '}
              for “{asked.trim()}”
              {matches[0] && (
                <span className="max-sm:hidden">
                  . <Keycap size="sm" legend="Enter" /> opens {matches[0].component.name}
                </span>
              )}
            </>
          )}
        </p>

        {searching && matches.length > 0 && (
          <ul data-layout="list" className={`${grid} site-search`}>
            {matches.map(({ component, category, because }) => (
              <Tile key={component.slug} component={component} found={{ terms, because, category: category.name }} />
            ))}
          </ul>
        )}

        {searching && matches.length === 0 && (
          <EmptyState
            className="py-24"
            icon={<Icon name="search" width={20} height={20} />}
            title={`Nothing for “${asked.trim()}”`}
            description="Try what it does, such as “pick a date” or “chat”."
            actions={
              <Button variant="outline" onClick={() => search('')}>
                Show every component
              </Button>
            }
          />
        )}

        {/* Kept while a search is on, so that nothing has to be drawn again after it. */}
        <div hidden={searching}>
          {categories.map((category) => (
            <Section key={category.id} category={category} />
          ))}
        </div>
      </div>
    </div>
  )
}
