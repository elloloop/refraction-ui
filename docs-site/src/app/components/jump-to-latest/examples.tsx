'use client'

import * as React from 'react'
import { JumpToLatest, useJumpToLatest } from '@refraction-ui/react-jump-to-latest'
import { VirtualList, type VirtualListHandle } from '@refraction-ui/react-virtual-list'
import { Button } from '@refraction-ui/react-button'
import { Face, cast, type CastMember } from '../cast'

interface JumpToLatestExamplesProps {
  section: 'plain' | 'virtual-list' | 'first-unread'
}

interface Message {
  id: number
  who: CastMember
  text: string
}

/** A team on the evening of a release. What arrives later goes on from the top. */
const lines: [CastMember, string][] = [
  ['ada', 'The new search is on the test site. Could two of you have a look before we ship it?'],
  ['grace', 'On it.'],
  ['katherine', 'It finds “trainers” now when I type “sneakers”. Lovely.'],
  ['alan', 'Results come back in 80 milliseconds here, it was 400 last week.'],
  ['grace', 'One thing: the filters jump to the top when I pick a second color. I have written down the steps.'],
  ['ada', 'Good catch, I can see it too. Give me ten minutes.'],
  ['margaret', 'The release notes are ready. I left out the filters until we know.'],
  ['ada', 'Fixed. It was scrolling to the wrong heading.'],
  ['grace', 'Tried again on my phone and on the tablet. All good now.'],
  ['katherine', 'Same here.'],
  ['margaret', 'Then I will add the filters to the notes.'],
  ['alan', 'Shipping it to one shop in ten first. I will watch the numbers for half an hour.'],
  ['alan', 'No errors so far, and people use the filters twice as much.'],
  ['ada', 'Shall we open it to everybody?'],
  ['alan', 'Yes, going out now.'],
  ['margaret', 'The notes are live. Thank you all, this was a good one.'],
]

function makeMessages(count: number, first = 0): Message[] {
  return Array.from({ length: count }, (_, i) => {
    const [who, text] = lines[(first + i) % lines.length]
    return { id: first + i, who, text }
  })
}

function receive(current: Message[], count: number): Message[] {
  return [...current, ...makeMessages(count, current.length)]
}

const FRAME_CLASS = 'space-y-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4'
const SCROLLER_CLASS = [
  'relative h-80 overflow-y-auto rounded-[calc(var(--radius)-2px)] border border-border bg-background',
  'focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px]',
].join(' ')
/** Centres the pill over the bottom of its list. */
const PILL_POSITION = 'absolute bottom-4 left-1/2 -translate-x-1/2'

function MessageRow({ message }: { message: Message }) {
  return (
    <div className="flex gap-3 px-4 py-2.5 text-sm" data-message-id={message.id}>
      <Face who={message.who} size="sm" />
      <div className="min-w-0">
        <p className="font-medium text-foreground">{cast[message.who]}</p>
        <p className="text-muted-foreground">{message.text}</p>
      </div>
    </div>
  )
}

/** Buttons that stand for other people writing. */
function ArrivalControls({
  onReceive,
  children,
}: {
  onReceive: (count: number) => void
  children?: React.ReactNode
}) {
  return (
    <div className="flex flex-wrap items-center gap-2">
      <Button size="sm" variant="outline" onClick={() => onReceive(1)}>
        Receive a message
      </Button>
      <Button size="sm" variant="outline" onClick={() => onReceive(3)}>
        Receive three
      </Button>
      {children}
    </div>
  )
}

const ANSWER =
  'Here is the week in short. The new search is live for everybody, and people use the filters twice as much as before. Results come back in 80 milliseconds, down from 400. One bug came up on the way: the filters jumped to the top when somebody picked a second color. It is fixed, and there is a test for it now. The release notes are out. Next week the team looks at saved searches, and at why the first page of results is slow on older tablets.'
const ANSWER_WORDS = ANSWER.split(' ')
const WORD_DELAY_MS = 60

/** Writes the answer word by word, each time it is started. */
function useWrittenAnswer() {
  const [count, setCount] = React.useState(ANSWER_WORDS.length)
  const writing = count < ANSWER_WORDS.length
  React.useEffect(() => {
    if (!writing) return
    const timer = setTimeout(() => setCount(count + 1), WORD_DELAY_MS)
    return () => clearTimeout(timer)
  }, [writing, count])
  return { text: ANSWER_WORDS.slice(0, count).join(' '), writing, start: () => setCount(1) }
}

export function JumpToLatestExamples({ section }: JumpToLatestExamplesProps) {
  if (section === 'plain') return <PlainScrollerExample />
  if (section === 'virtual-list') return <VirtualListExample />
  if (section === 'first-unread') return <FirstUnreadExample />
  return null
}

/** Opens a plain scroller on an earlier message, as somebody who scrolled back has it. */
function useOpenScrolledBack(scrollRef: React.RefObject<HTMLDivElement | null>, messageId: number) {
  React.useLayoutEffect(() => {
    const scroller = scrollRef.current
    const message = scroller?.querySelector<HTMLElement>(`[data-message-id="${messageId}"]`)
    if (scroller && message) scroller.scrollTop = message.offsetTop
  }, [scrollRef, messageId])
}

/** The conversation, and what came in while the reader looked at its start. */
const HISTORY = 12
const MISSED = 3

function PlainScrollerExample() {
  const scrollRef = React.useRef<HTMLDivElement>(null)
  const [messages, setMessages] = React.useState(() => makeMessages(HISTORY))
  const [answerId, setAnswerId] = React.useState<number | null>(null)
  const answer = useWrittenAnswer()
  const jtl = useJumpToLatest({
    scrollRef,
    keys: messages.map((m) => m.id),
    stickToEnd: true,
  })
  useOpenScrolledBack(scrollRef, 2)
  React.useEffect(() => setMessages(makeMessages(HISTORY + MISSED)), [])

  const ask = () => {
    const id = messages.length
    setMessages([...messages, { id, who: 'ada', text: ANSWER }])
    setAnswerId(id)
    answer.start()
    jtl.jump()
  }

  return (
    <div className={FRAME_CLASS}>
      <div className="relative">
        {/* A live log only while the reader is at the end; away from it the pill announces. */}
        <div
          ref={scrollRef}
          role="log"
          aria-live={jtl.atEnd ? 'polite' : 'off'}
          aria-busy={answer.writing}
          aria-label="Team chat"
          tabIndex={0}
          className={SCROLLER_CLASS}
        >
          {messages.map((m) => (
            <MessageRow key={m.id} message={m.id === answerId ? { ...m, text: answer.text } : m} />
          ))}
        </div>
        <JumpToLatest controller={jtl} className={PILL_POSITION} />
      </div>
      <ArrivalControls onReceive={(count) => setMessages((current) => receive(current, count))}>
        <Button size="sm" variant="outline" disabled={answer.writing} onClick={ask}>
          Ask for a long answer
        </Button>
      </ArrivalControls>
    </div>
  )
}

const VIRTUAL_COUNT = 2_000

function VirtualListExample() {
  const listRef = React.useRef<VirtualListHandle>(null)
  const [messages, setMessages] = React.useState(() => makeMessages(VIRTUAL_COUNT))
  const jtl = useJumpToLatest({ listRef, keys: messages.map((m) => m.id) })
  React.useEffect(() => listRef.current?.scrollToIndex(VIRTUAL_COUNT - 10, { align: 'start', behavior: 'auto' }), [])

  return (
    <div className={FRAME_CLASS}>
      <div className="relative">
        <VirtualList
          ref={listRef}
          items={messages}
          getItemKey={(m) => m.id}
          renderItem={(m) => <MessageRow message={m} />}
          estimatedItemSize={60}
          anchor="end"
          role="log"
          className="h-80 rounded-[calc(var(--radius)-2px)] border border-border bg-background"
          aria-label="Team chat, 2,000 messages"
        />
        <JumpToLatest controller={jtl} className={PILL_POSITION} />
      </div>
      <ArrivalControls onReceive={(count) => setMessages((current) => receive(current, count))} />
    </div>
  )
}

function formatUnreadReplies(count: number): string {
  return count === 1 ? '1 unread reply' : `${count} unread replies`
}

function FirstUnreadExample() {
  const scrollRef = React.useRef<HTMLDivElement>(null)
  const [messages, setMessages] = React.useState(() => makeMessages(HISTORY))
  const jtl = useJumpToLatest({
    scrollRef,
    keys: messages.map((m) => m.id),
    stickToEnd: true,
    // The scroller is `relative`, so an item's offsetTop is its position inside it.
    scrollToItem: ({ key }, behavior) => {
      const scroller = scrollRef.current
      const item = scroller?.querySelector<HTMLElement>(`[data-message-id="${key}"]`)
      if (scroller && item) scroller.scrollTo({ top: item.offsetTop, behavior })
    },
  })
  useOpenScrolledBack(scrollRef, 3)
  const firstUnread = messages.find((m) => m.id === jtl.firstUnreadKey)

  return (
    <div className={FRAME_CLASS}>
      <div className="relative">
        <div
          ref={scrollRef}
          role="log"
          aria-live={jtl.atEnd ? 'polite' : 'off'}
          aria-label="Replies"
          tabIndex={0}
          className={SCROLLER_CLASS}
        >
          {messages.map((m) => (
            <MessageRow key={m.id} message={m} />
          ))}
        </div>
        <JumpToLatest
          controller={jtl}
          jumpTo="first-unread"
          formatNewCount={formatUnreadReplies}
          latestLabel="Back to newest"
          className={PILL_POSITION}
        />
      </div>
      <ArrivalControls onReceive={(count) => setMessages((current) => receive(current, count))} />
      <p className="text-sm text-muted-foreground">
        {firstUnread
          ? `The pill goes to what ${cast[firstUnread.who]} wrote first while you were away.`
          : 'Nothing is unread, so the pill goes to the end.'}
      </p>
    </div>
  )
}
