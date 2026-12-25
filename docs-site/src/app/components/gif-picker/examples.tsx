'use client'

import * as React from 'react'
import { cast, Face } from '../cast'
import { GifPicker, type GifPickerItem, type GifPickerStatus, type GifPickerTab } from '@refraction-ui/react-gif-picker'

interface GifPickerExamplesProps {
  section: 'basic' | 'states' | 'reduced-motion'
}

/** How long the pretended provider takes, so that the loading state can be seen. */
const DEMO_LATENCY_MS = 600
/** GIFs in one page of its answer. */
const DEMO_PAGE_SIZE = 6

type Move = 'wave' | 'jump' | 'grow'

/** How each face moves, about its own middle. */
const moves: Record<Move, string> = {
  wave: 'type="rotate" values="-14;14;-14"',
  jump: 'type="translate" values="0 10;0 -18;0 10"',
  grow: 'type="scale" values="1;1.15;1"',
}

/** A GIF, drawn: a face that moves, and the same one standing still. Yours come from your provider. */
function drawn(face: string, move: Move | null, from: string, to: string, width: number, height: number): string {
  const motion = move
    ? `<animateTransform attributeName="transform" ${moves[move]} dur="1.1s" repeatCount="indefinite"/>`
    : ''
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="${from}"/><stop offset="1" stop-color="${to}"/></linearGradient></defs><rect width="${width}" height="${height}" fill="url(#g)"/><g transform="translate(${width / 2} ${height / 2})"><g>${motion}<text y="36" font-size="100" text-anchor="middle">${face}</text></g></g></svg>`
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`
}

function gif(
  id: string,
  alt: string,
  face: string,
  move: Move,
  from: string,
  to: string,
  height: number,
  badge?: string,
): GifPickerItem {
  const width = 240
  return {
    id,
    alt,
    title: alt,
    width,
    height,
    badge,
    previewUrl: drawn(face, null, from, to, width, height),
    animatedUrl: drawn(face, move, from, to, width, height),
  }
}

export const CATALOG: GifPickerItem[] = [
  gif('party', 'Party time', '🥳', 'jump', 'gold', 'deeppink', 200),
  gif('wave', 'Waving hello', '👋', 'wave', 'deepskyblue', 'royalblue', 160),
  gif('cat', 'Cat laughing', '😹', 'jump', 'violet', 'rebeccapurple', 220),
  gif('coffee', 'Need coffee', '☕', 'wave', 'sandybrown', 'sienna', 220),
  gif('ship', 'Ship it', '🚀', 'jump', 'slateblue', 'midnightblue', 220),
  gif('clap', 'Bravo', '👏', 'grow', 'mediumspringgreen', 'teal', 160),
  gif('dance', 'Happy dance', '💃', 'wave', 'lightsalmon', 'crimson', 220),
  gif('mind', 'Mind blown', '🤯', 'grow', 'khaki', 'orangered', 180),
  gif('thumbs', 'Thumbs up', '👍', 'jump', 'palegreen', 'seagreen', 200),
  gif('nope', 'Nope', '🙅', 'wave', 'lightpink', 'mediumvioletred', 180),
  gif('love', 'Love it', '😍', 'grow', 'pink', 'hotpink', 220),
  gif('think', 'Thinking', '🤔', 'wave', 'powderblue', 'steelblue', 180),
]

export const OWN_GIFS: GifPickerItem[] = [
  gif('own-launch', 'Our launch day', '🎉', 'jump', 'lightskyblue', 'mediumslateblue', 180),
  gif('own-team', 'Team high five', '🙌', 'grow', 'peachpuff', 'tomato', 220, 'In review'),
  gif('own-dog', 'The office dog', '🐶', 'wave', 'palegoldenrod', 'olivedrab', 200, 'In review'),
]

const RECENT_LIMIT = 9

function matches(item: GifPickerItem, query: string): boolean {
  return query === '' || item.alt.toLowerCase().includes(query.toLowerCase())
}

/** A conversation to answer with a GIF. The provider is pretended; the loading is as in an app. */
function ProviderDemo() {
  // A ref, not state: recording a pick must not re-run the current request.
  const recentRef = React.useRef<GifPickerItem[]>([])
  const [request, setRequest] = React.useState<{ query: string; tab: GifPickerTab; pages: number }>({
    query: '',
    tab: 'popular',
    pages: 1,
  })
  const [status, setStatus] = React.useState<GifPickerStatus>('ready')
  const [results, setResults] = React.useState<GifPickerItem[]>(CATALOG.slice(0, DEMO_PAGE_SIZE))
  const [hasMore, setHasMore] = React.useState(CATALOG.length > DEMO_PAGE_SIZE)
  const [picked, setPicked] = React.useState<GifPickerItem | null>(null)

  React.useEffect(() => {
    const source = request.tab === 'popular' ? CATALOG : request.tab === 'recent' ? recentRef.current : OWN_GIFS
    const found = source.filter((item) => matches(item, request.query))
    const limit = request.pages * DEMO_PAGE_SIZE
    setStatus('loading')
    const handle = window.setTimeout(() => {
      setResults(found.slice(0, limit))
      setHasMore(found.length > limit)
      setStatus('ready')
    }, DEMO_LATENCY_MS)
    return () => window.clearTimeout(handle)
  }, [request])

  const handleSelect = (item: GifPickerItem) => {
    setPicked(item)
    recentRef.current = [item, ...recentRef.current.filter((r) => r.id !== item.id)].slice(0, RECENT_LIMIT)
  }

  return (
    <div className="flex flex-wrap items-stretch gap-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <GifPicker
        className="min-w-0 grow basis-72"
        results={results}
        status={status}
        hasMore={hasMore}
        onSelect={handleSelect}
        onSearch={(query, tab) => {
          setResults([])
          setRequest({ query, tab, pages: 1 })
        }}
        onLoadMore={() => setRequest((prev) => ({ ...prev, pages: prev.pages + 1 }))}
        attribution={<span>Drawn for this page</span>}
      />
      <div className="flex min-w-0 grow basis-56 flex-col gap-4 text-sm">
        <div className="flex items-start gap-2.5">
          <Face who="grace" size="sm" />
          <div className="min-w-0">
            <p className="text-xs text-muted-foreground">{cast.grace}</p>
            <p className="mt-1 rounded-lg bg-muted px-3 py-2 text-foreground">The new site is live. Thank you all!</p>
          </div>
        </div>
        <div className="flex flex-col items-end gap-1" aria-live="polite">
          {picked ? (
            <picture>
              <source media="(prefers-reduced-motion: reduce)" srcSet={picked.previewUrl} />
              <img
                src={picked.animatedUrl}
                alt={`You sent: ${picked.alt}`}
                width={picked.width}
                height={picked.height}
                className="h-auto w-40 rounded-lg"
              />
            </picture>
          ) : (
            <p className="text-muted-foreground">Pick a GIF to answer.</p>
          )}
        </div>
      </div>
    </div>
  )
}

export function GifPickerExamples({ section }: GifPickerExamplesProps) {
  if (section === 'basic') {
    return <ProviderDemo />
  }

  if (section === 'states') {
    return (
      <div className="grid items-start gap-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8 md:grid-cols-2 xl:grid-cols-3">
        <GifPicker results={[]} status="loading" onSelect={() => {}} size="sm" aria-label="GIF picker, loading" />
        <GifPicker
          results={[]}
          status="error"
          onRetry={() => {}}
          onSelect={() => {}}
          size="sm"
          aria-label="GIF picker, failed"
        />
        <GifPicker results={[]} defaultTab="recent" onSelect={() => {}} size="sm" aria-label="GIF picker, empty" />
      </div>
    )
  }

  if (section === 'reduced-motion') {
    return (
      <div className="grid gap-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8 md:grid-cols-2">
        <figure className="space-y-2">
          <figcaption className="text-sm text-muted-foreground">As the reader’s system asks</figcaption>
          <GifPicker results={CATALOG.slice(0, 3)} aria-label="GIF picker, moving" onSelect={() => {}} />
        </figure>
        <figure className="space-y-2">
          <figcaption className="text-sm text-muted-foreground">Always still</figcaption>
          <GifPicker results={CATALOG.slice(0, 3)} reducedMotion aria-label="GIF picker, still" onSelect={() => {}} />
        </figure>
      </div>
    )
  }

  return null
}
