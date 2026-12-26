'use client'

import * as React from 'react'
import {
  VirtualList,
  type VirtualListAlign,
  type VirtualListHandle,
} from '@refraction-ui/react-virtual-list'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Face, cast, type CastMember } from '../cast'

interface VirtualListExamplesProps {
  section: 'basic' | 'chat' | 'scroll-to' | 'branded'
}

interface Message {
  /** Its place in the whole conversation, from 1. */
  id: number
  who: CastMember
  text: string
}

const MESSAGE_COUNT = 10_000
const CHAT_HISTORY_SIZE = 2_000
const CHAT_INITIAL_LOADED = 100
const CHAT_PAGE_SIZE = 50

/** A conversation whose messages differ in length. It starts again when it is over. */
const LINES: [CastMember, string][] = [
  ['ada', 'Good morning! The new search is live for half of our readers.'],
  [
    'grace',
    'I already see fewer empty results. People who made a typing mistake in a name used to get nothing. Now most of them find the page at the first try, and nobody has written to us about it since yesterday.',
  ],
  ['alan', 'Nice.'],
  [
    'katherine',
    'Numbers from the first hour: four in five searches end with a click, up from three in five last week. I will look again tonight, when most people are online.',
  ],
  ['barbara', 'Does it look in the archive too?'],
  ['ada', 'Not yet. The archive is next, and it needs more work, because the old pages have no summaries.'],
  ['edsger', 'I can write those. How many are there?'],
  ['ada', 'About 1,200.'],
  [
    'margaret',
    'Let us share them. I take everything before 2015, and whoever is done first starts on the pictures.',
  ],
  ['alan', 'I will do the pictures. The tool from our last move still works.'],
  [
    'katherine',
    'One more thing: on a small phone the filter covers the first result. I put a picture of it in the folder, with the steps to see it yourself.',
  ],
  ['barbara', 'Fixed. It goes out with the next release.'],
  ['edsger', 'That was quick!'],
  [
    'ada',
    'Then we switch it on for everybody on Thursday, unless somebody sees a reason to wait. Please say so here by Wednesday evening.',
  ],
  ['grace', 'Thursday is good for me.'],
]

function makeMessage(id: number): Message {
  const [who, text] = LINES[(id - 1) % LINES.length]
  return { id, who, text }
}

/** The messages from `first` up to and including `last`. */
function range(first: number, last: number): Message[] {
  return Array.from({ length: Math.max(0, last - first + 1) }, (_, i) => makeMessage(first + i))
}

/** One message, with a line under each but the last, where the frame has its own. */
function MessageRow({ message, last }: { message: Message; last: boolean }) {
  return (
    <div className={`flex gap-3 border-border px-4 py-3 ${last ? '' : 'border-b'}`}>
      <Face who={message.who} size="sm" />
      <div className="min-w-0 flex-1 text-sm">
        <p className="flex items-baseline justify-between gap-4">
          <span className="font-medium text-foreground">{cast[message.who]}</span>
          <span className="text-xs tabular-nums text-muted-foreground">
            {message.id.toLocaleString('en')}
          </span>
        </p>
        <p className="text-muted-foreground">{message.text}</p>
      </div>
    </div>
  )
}

const MESSAGES = range(1, MESSAGE_COUNT)

/** Ten thousand messages, and which of them are in view. */
function BasicExample() {
  const [view, setView] = React.useState({ start: 0, end: 0 })
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <p className="flex items-baseline justify-between gap-4 border-b border-border px-4 py-3 text-sm font-semibold text-foreground">
        Search project
        <span className="text-xs font-normal tabular-nums text-muted-foreground">
          {view.end > 0
            ? `${(view.start + 1).toLocaleString('en')} to ${view.end.toLocaleString('en')} of ${MESSAGE_COUNT.toLocaleString('en')}`
            : `${MESSAGE_COUNT.toLocaleString('en')} messages`}
        </span>
      </p>
      <VirtualList
        items={MESSAGES}
        getItemKey={(m) => m.id}
        renderItem={(m) => <MessageRow message={m} last={m === MESSAGES.at(-1)} />}
        estimatedItemSize={72}
        onRangeChange={setView}
        className="h-96 rounded-b-[var(--card-radius,var(--radius))]"
        aria-label="Messages of the search project"
      />
    </div>
  )
}

export function VirtualListExamples({ section }: VirtualListExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'chat') return <ChatExample />
  if (section === 'scroll-to') return <ScrollToExample />
  if (section === 'branded') return <BrandedExample />
  return null
}

function ChatExample() {
  const listRef = React.useRef<VirtualListHandle>(null)
  // The newest CHAT_INITIAL_LOADED messages of a CHAT_HISTORY_SIZE history.
  const [messages, setMessages] = React.useState(() =>
    range(CHAT_HISTORY_SIZE - CHAT_INITIAL_LOADED + 1, CHAT_HISTORY_SIZE),
  )
  const [atEnd, setAtEnd] = React.useState(true)
  const [unread, setUnread] = React.useState(0)
  const oldest = messages[0]?.id ?? 1

  const loadOlder = React.useCallback(() => {
    setMessages((current) => {
      const first = current[0]?.id ?? 1
      if (first === 1) return current
      return [...range(Math.max(1, first - CHAT_PAGE_SIZE), first - 1), ...current]
    })
  }, [])

  const send = () => {
    setMessages((current) => [...current, makeMessage((current.at(-1)?.id ?? 0) + 1)])
    if (!atEnd) setUnread((n) => n + 1)
  }

  const handleAtEndChange = (next: boolean) => {
    setAtEnd(next)
    if (next) setUnread(0)
  }

  return (
    <div className="space-y-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4">
      <VirtualList
        ref={listRef}
        items={messages}
        getItemKey={(m) => m.id}
        renderItem={(m) => <MessageRow message={m} last={m === messages.at(-1)} />}
        estimatedItemSize={72}
        anchor="end"
        role="log"
        onAtEndChange={handleAtEndChange}
        onRangeChange={({ start }) => {
          if (start === 0) loadOlder()
        }}
        className="h-80 rounded-[calc(var(--radius)-2px)] border border-border bg-background"
        aria-label="Team conversation"
      />
      <div className="flex flex-wrap items-center gap-2">
        <Button size="sm" onClick={send}>
          Send a message
        </Button>
        <Button size="sm" variant="outline" onClick={loadOlder} disabled={oldest === 1}>
          Load older
        </Button>
        <Button
          size="sm"
          variant="outline"
          onClick={() => listRef.current?.scrollToEnd({ behavior: 'smooth' })}
          disabled={atEnd}
        >
          {unread > 0 ? `Jump to latest (${unread} new)` : 'Jump to latest'}
        </Button>
        <span className="text-sm text-muted-foreground" aria-live="polite">
          {atEnd ? 'Following new messages' : 'Paused while you read back'}
        </span>
      </div>
      <p className="text-xs text-muted-foreground">
        {`${messages.length.toLocaleString('en')} messages loaded, ${(oldest - 1).toLocaleString('en')} older ones to go`}
      </p>
    </div>
  )
}

const ALIGNS: [VirtualListAlign, string][] = [
  ['start', 'To the top'],
  ['center', 'To the middle'],
  ['end', 'To the bottom'],
  ['auto', 'Just into view'],
]

function ScrollToExample() {
  const listRef = React.useRef<VirtualListHandle>(null)
  const [number, setNumber] = React.useState(5000)
  const inputId = React.useId()

  return (
    <div className="space-y-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4">
      <div className="flex flex-wrap items-end gap-2">
        <div className="space-y-1">
          <label htmlFor={inputId} className="block text-sm font-medium text-foreground">
            Message
          </label>
          <Input
            id={inputId}
            type="number"
            size="sm"
            min={1}
            max={MESSAGE_COUNT}
            value={number}
            onChange={(e) => setNumber(Number(e.target.value))}
            className="w-28"
          />
        </div>
        {ALIGNS.map(([align, label]) => (
          <Button
            key={align}
            size="sm"
            variant="outline"
            onClick={() => listRef.current?.scrollToIndex(number - 1, { align, behavior: 'smooth' })}
          >
            {label}
          </Button>
        ))}
      </div>
      <VirtualList
        ref={listRef}
        items={MESSAGES}
        getItemKey={(m) => m.id}
        renderItem={(m) => <MessageRow message={m} last={m === MESSAGES.at(-1)} />}
        estimatedItemSize={72}
        className="h-80 rounded-[calc(var(--radius)-2px)] border border-border bg-background"
        aria-label="Messages to jump in"
      />
    </div>
  )
}

/** Rows and a frame of one's own: messages as bubbles, on a tinted ground. */
function BrandedExample() {
  return (
    <div style={{ '--rfr-virtual-list-ring': 'hsl(var(--primary))' } as React.CSSProperties}>
      <VirtualList
        items={MESSAGES}
        getItemKey={(m) => m.id}
        renderItem={(m) => (
          <div className="flex items-end gap-2 px-4 py-2">
            <Face who={m.who} size="sm" />
            <p className="max-w-md rounded-2xl rounded-es-none bg-card px-4 py-2.5 text-sm text-card-foreground shadow-sm">
              {m.text}
            </p>
          </div>
        )}
        estimatedItemSize={60}
        className="h-80 rounded-2xl bg-primary/15"
        aria-label="Messages as bubbles"
      />
    </div>
  )
}
