'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Badge,
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  EmptyState,
  IconButton,
  JumpToLatest,
  ListItem,
  ListItemGroup,
  LiveDot,
  MarkdownRenderer,
  MessageRow,
  PaneHeader,
  ReactionBar,
  RefractionComposer,
  SearchBar,
  Separator,
  Sheet,
  SheetContent,
  SheetTitle,
  Skeleton,
  ThreadSummary,
  cn,
  getInitials,
  useJumpToLatest,
} from '@refraction-ui/react'

/* ─── Sample data ─────────────────────────────────────────────────────────── */

const PEOPLE = {
  you: { name: 'Sam Okafor', about: 'You' },
  maya: { name: 'Maya Lindqvist', about: 'Online · Project lead', presence: 'online' },
  tomas: { name: 'Tomas Reyes', about: 'Online · Photographer', presence: 'online' },
  ines: { name: 'Ines Costa', about: 'Away · Customer support', presence: 'away' },
  jonas: { name: 'Jonas Weber', about: 'Offline · Warehouse', presence: 'offline' },
  leila: { name: 'Leila Haddad', about: 'Online · Customer support', presence: 'online' },
  assistant: { name: 'Assistant', about: 'Answers from your help pages. Check what matters.' },
} as const

type PersonId = keyof typeof PEOPLE

/** Oldest first, so that the place in the list is the order in time. */
const DAYS = [
  { label: 'Monday 14 April', short: 'Mon' },
  { label: 'Yesterday', short: 'Yesterday' },
  { label: 'Today', short: '' },
]
const TODAY = DAYS.length - 1
/** Your app takes the time of a new message from the clock. */
const NOW = at('10:12')

interface Message {
  id: string
  from: PersonId
  day: number
  /** Minutes since midnight. */
  minute: number
  text: string
  /** Nothing means that it arrived. */
  status?: 'sending' | 'failed' | 'writing' | 'stopped'
  /** While an answer is being written: how many of its words there are. */
  words?: number
  reactions?: Record<string, PersonId[]>
}

interface Conversation {
  id: string
  /** Everybody but you. */
  people: PersonId[]
  /** A group has a name of its own. */
  name?: string
}

const CONVERSATIONS: Conversation[] = [
  { id: 'relaunch', name: 'Website relaunch', people: ['maya', 'tomas', 'ines'] },
  { id: 'assistant', people: ['assistant'] },
  { id: 'rota', name: 'Support rota', people: ['ines', 'jonas'] },
  { id: 'maya', people: ['maya'] },
  { id: 'jonas', people: ['jonas'] },
]

/** The messages of each conversation, and the replies to a message under the id of that message. */
const MESSAGES: Record<string, Message[]> = {
  relaunch: [
    message('r1', 'maya', 1, '16:02', 'The new product pages are ready to check. The address and the password are the same as last week.'),
    message('r2', 'maya', 1, '16:03', 'Please read the delivery text most of all. It is what people ask about.'),
    message('r3', 'tomas', 1, '16:20', 'I checked on my phone. The size table is cut off on the right.', { reactions: { '👀': ['maya'] } }),
    message('r4', 'you', 1, '16:41', 'I will rewrite the delivery text tonight.', { reactions: { '👍': ['maya', 'ines'] } }),
    message('r5', 'you', 2, '08:55', 'The delivery text is in. It says 3 to 5 working days now, and what we do for islands.'),
    message('r6', 'you', 2, '08:57', 'I also changed the returns page. Can somebody read it before noon?', { status: 'failed' }),
    message('r7', 'ines', 2, '09:32', 'The delivery text is much clearer, thank you.', { reactions: { '👍': ['maya'] } }),
    message('r8', 'ines', 2, '09:33', 'I would move the part about islands to the top. We get that question every day.'),
    message('r9', 'tomas', 2, '09:50', 'The photos for the front page are coming at 11.'),
    message('r10', 'maya', 2, '10:05', 'Then we go live at 14:00. Is there any reason not to?'),
  ],
  r3: [
    message('t1', 'maya', 1, '16:24', 'Which phone is it?'),
    message('t2', 'tomas', 1, '16:26', 'A small one, 375 wide.'),
    message('t3', 'maya', 1, '16:58', 'Fixed. The table now scrolls inside its own box.', { reactions: { '🎉': ['tomas'] } }),
  ],
  assistant: [
    message('a1', 'you', 2, '09:58', 'A customer wants to return a lamp after 40 days. What can we offer?'),
    message(
      'a2',
      'assistant',
      2,
      '09:58',
      'Returns are free for 30 days, so this one is 10 days late. The help page "Returns" allows two things after that:\n\n1. An exchange, if the lamp is unused and still in its box.\n2. A voucher for the price, without the cost of shipping.\n\nAsk for a photo of the box first. If you tell me which one you prefer, I will write the reply to the customer.',
      { status: 'writing', words: 24 },
    ),
  ],
  rota: [
    message('s1', 'ines', 1, '17:15', 'Who can take Friday afternoon?'),
    message('s2', 'jonas', 2, '08:20', 'I can, from 13:00.'),
    message('s3', 'ines', 2, '08:21', 'Great. I changed the plan.'),
  ],
  maya: [
    message('m1', 'maya', 1, '11:30', 'Do you have ten minutes for the launch plan tomorrow?'),
    message('m2', 'you', 1, '11:42', 'Yes, at 10:30.'),
  ],
  jonas: [
    message('j1', 'you', 0, '15:05', 'How many of the oak chairs are left?'),
    message('j2', 'jonas', 0, '15:20', 'There are 12 here, and 30 more on Thursday.'),
  ],
}

/** The first message that has not been read, for each conversation that has one. */
const UNREAD: Record<string, string | undefined> = { relaunch: 'r7', rota: 's2' }

const ANSWERS = [
  'Here is a reply you can send:\n\n> Thank you for writing to us. The 30 days for a free return are over, but we can exchange the lamp if it is unused and in its box. Could you send us a photo of the box?\n\nIt takes the customer to the exchange, because that costs you less than a voucher.',
  'I did not find that on your help pages. Ines Costa answered most questions about orders this month, so that is a good person to ask.',
]

/** What a conversation without messages says about the person, and ways to begin. */
const FACTS: Partial<Record<PersonId, string>> = { leila: 'Leila joined customer support today.' }
const OPENERS = ['Do you have everything you need for today?', 'Can you help me with something?', 'Shall we have lunch at 12:30?']

function message(id: string, from: PersonId, day: number, time: string, text: string, more?: Partial<Message>): Message {
  return { id, from, day, minute: at(time), text, ...more }
}

/* ─── Words and times ─────────────────────────────────────────────────────── */

function at(time: string): number {
  const [hours, minutes] = time.split(':').map(Number)
  return hours * 60 + minutes
}

function clock(minute: number): string {
  return `${String(Math.floor(minute / 60)).padStart(2, '0')}:${String(minute % 60).padStart(2, '0')}`
}

function firstName(id: PersonId): string {
  return PEOPLE[id].name.split(' ')[0]
}

function nameOf({ name, people }: Conversation): string {
  return name ?? PEOPLE[people[0]].name
}

function aboutOf({ name, people }: Conversation): string {
  return name ? `${people.map(firstName).join(', ')} and you` : PEOPLE[people[0]].about
}

/** What there is to read: an answer that is still being written shows the words so far. */
function shownText({ text, words }: Message): string {
  return words === undefined ? text : text.split(' ').slice(0, words).join(' ')
}

/** The same person within 5 minutes: the avatar and the name are not shown again. */
function continues(current: Message, previous: Message | undefined): boolean {
  return previous !== undefined && previous.from === current.from && previous.day === current.day && current.minute - previous.minute < 5
}

function count(number: number, one: string, many: string): string {
  return `${number} ${number === 1 ? one : many}`
}

/** The messages of all conversations, with one of them changed. */
function withChange(all: Record<string, Message[]>, place: string, id: string, next: (message: Message) => Message) {
  return { ...all, [place]: (all[place] ?? []).map((one) => (one.id === id ? next(one) : one)) }
}

/** The next word of an answer. With the last one it is complete. */
function withNextWord(answer: Message): Message {
  if (answer.status !== 'writing') return answer
  const words = (answer.words ?? 0) + 1
  return words < answer.text.split(' ').length ? { ...answer, words } : { ...answer, words: undefined, status: undefined }
}

/* ─── The screen ──────────────────────────────────────────────────────────── */

type Pane = 'list' | 'conversation' | 'thread'

export interface ConversationScreenProps {
  /** `empty` is a new conversation, before its first message. */
  state?: 'ready' | 'loading' | 'empty' | 'error'
}

/** Messages between people, or with an assistant: conversations, messages, and replies at the side. */
export default function ConversationScreen({ state = 'ready' }: ConversationScreenProps) {
  return <Screen key={state} initial={state} />
}

function Screen({ initial }: { initial: 'ready' | 'loading' | 'empty' | 'error' }) {
  const [view, setView] = React.useState(initial)
  const [conversations, setConversations] = React.useState<Conversation[]>(() =>
    initial === 'empty' ? [{ id: 'leila', people: ['leila'] }, ...CONVERSATIONS] : CONVERSATIONS,
  )
  const [messages, setMessages] = React.useState(MESSAGES)
  const [unread, setUnread] = React.useState(UNREAD)
  const [drafts, setDrafts] = React.useState<Record<string, string>>({})
  const [notice, setNotice] = React.useState('')
  const [choosing, setChoosing] = React.useState(false)
  const [menu, setMenu] = React.useState<{ about: Message; actions: MessageAction[] } | null>(null)

  // In your app the address holds these three, so that Back and a link work.
  const [openId, setOpenId] = React.useState(initial === 'empty' ? 'leila' : 'relaunch')
  const [threadId, setThreadId] = React.useState<string>()
  const [pane, setPane] = React.useState<Pane>('conversation')

  const root = React.useRef<HTMLElement>(null)
  const listPane = React.useRef<HTMLDivElement>(null)
  const field = React.useRef<HTMLTextAreaElement>(null)
  const conversationPane = React.useRef<HTMLElement>(null)
  const threadPane = React.useRef<HTMLElement>(null)
  const focusNext = React.useRef<(() => HTMLElement | null | undefined) | null>(null)
  // On a phone the list covers the conversation, so nobody reads what comes in then.
  const readingNow = React.useRef<string | undefined>(undefined)
  readingNow.current = pane === 'list' ? undefined : openId
  const made = React.useRef(0)
  const later = useLater()
  useHeightAboveKeyboard(root)

  // A pane that goes away on a phone takes the focus with it, so each move says where it goes.
  React.useEffect(() => {
    focusNext.current?.()?.focus({ preventScroll: true })
    focusNext.current = null
  })

  const conversation = conversations.find(({ id }) => id === openId) ?? conversations[0]
  const title = nameOf(conversation)
  const written = messages[openId] ?? []
  const threadStart = written.find(({ id }) => id === threadId)
  const writing = written.find(({ status }) => status === 'writing')

  /* The answers of the assistant arrive word by word. */
  const writingId = view === 'ready' || view === 'empty' ? writing?.id : undefined
  React.useEffect(() => {
    if (!writingId) return
    const timer = setInterval(() => setMessages((all) => withChange(all, openId, writingId, withNextWord)), 80)
    return () => clearInterval(timer)
  }, [openId, writingId])

  function change(place: string, id: string, next: (message: Message) => Message) {
    setMessages((all) => withChange(all, place, id, next))
  }

  function add(place: string, from: PersonId, text: string, more?: Partial<Message>): string {
    made.current += 1
    const id = `new-${made.current}`
    setMessages((all) => ({ ...all, [place]: [...(all[place] ?? []), { id, from, day: TODAY, minute: NOW, text, ...more }] }))
    return id
  }

  function deliver(place: string, id: string) {
    change(place, id, (one) => ({ ...one, status: 'sending' }))
    later(() => {
      const arrived = navigator.onLine
      change(place, id, (one) => ({ ...one, status: arrived ? undefined : 'failed' }))
      if (arrived) answer(place, id)
    }, 700)
  }

  /** What the others in the sample write back. */
  function answer(place: string, id: string) {
    if (place === 'assistant') {
      add(place, 'assistant', ANSWERS[Math.floor(made.current / 2) % ANSWERS.length], { status: 'writing', words: 0 })
    } else if (place === 'relaunch' && id === 'new-1') {
      setNotice('Maya is writing…')
      later(() => {
        setNotice('')
        const reply = add(place, 'maya', 'Good, then 14:00 it is. I will write here when it is live.')
        if (readingNow.current !== place) setUnread((all) => ({ ...all, [place]: all[place] ?? reply }))
      }, 2200)
    }
  }

  function send(place: string, text: string) {
    deliver(place, add(place, 'you', text.trim(), { status: 'sending' }))
  }

  function open(id: string) {
    setOpenId(id)
    setThreadId(undefined)
    setPane('conversation')
    setNotice('')
    // With a mouse the next thing is to type. On a phone that would open the keyboard over the messages.
    const mouse = window.matchMedia?.('(pointer: fine)').matches
    focusNext.current = () => (mouse && !field.current?.disabled ? field.current : conversationPane.current)
  }

  function backToList() {
    setPane('list')
    setThreadId(undefined)
    focusNext.current = () => listPane.current?.querySelector<HTMLElement>('[aria-current]')
  }

  function openThread(id: string) {
    setThreadId(id)
    setPane('thread')
    focusNext.current = () => threadPane.current
  }

  function closeThread() {
    const id = threadId
    setThreadId(undefined)
    setPane('conversation')
    focusNext.current = () => conversationPane.current?.querySelector<HTMLElement>(`[data-message-id="${id}"] [data-thread]`) ?? conversationPane.current
  }

  function startWith(person: PersonId) {
    setChoosing(false)
    const existing = conversations.find(({ name, people }) => !name && people[0] === person)
    if (!existing) setConversations((all) => [{ id: person, people: [person] }, ...all])
    open(existing?.id ?? person)
  }

  function loadAgain() {
    setView('loading')
    later(() => setView('ready'), 900)
  }

  function actionsFor(place: string): MessageActions {
    // A button that goes away when it is pressed leaves the focus in its pane.
    const stay = () => {
      focusNext.current = () => (place === openId ? conversationPane.current : threadPane.current)
    }
    return {
      onReact: (id, emoji) =>
        change(place, id, (one) => {
          const before = one.reactions?.[emoji] ?? []
          const after = before.includes('you') ? before.filter((who) => who !== 'you') : [...before, 'you' as const]
          return { ...one, reactions: { ...one.reactions, [emoji]: after } }
        }),
      onCopy: (text) => {
        void navigator.clipboard?.writeText(text)
        setNotice('Message copied')
        later(() => setNotice((now) => (now === 'Message copied' ? '' : now)), 2500)
      },
      onRetry: (id) => {
        deliver(place, id)
        stay()
      },
      onDelete: (id) => {
        setMessages((all) => ({ ...all, [place]: all[place].filter((one) => one.id !== id) }))
        stay()
      },
      onContinue: (id) => {
        change(place, id, (one) => ({ ...one, status: 'writing' }))
        stay()
      },
      onMenu: (about, actions) => setMenu({ about, actions }),
    }
  }

  const draftOf = (place: string) => ({
    value: drafts[place] ?? '',
    onChange: (text: string) => setDrafts((all) => ({ ...all, [place]: text })),
    onSend: (text: string) => send(place, text),
  })
  const level = (of: Pane) => (of === pane ? 1 : 2)

  return (
    <main
      ref={root}
      className="flex h-dvh w-full overflow-hidden bg-background text-foreground max-md:[--rfr-composer-font-size:1rem] max-md:[--rfr-search-bar-font-size:1rem]"
    >
      <div
        ref={listPane}
        className={cn('w-full min-w-0 flex-col border-border md:flex md:w-80 md:shrink-0 md:border-e', pane === 'list' ? 'flex' : 'hidden')}
      >
        <PaneHeader
          title="Messages"
          headingLevel={level('list')}
          actions={<IconButton icon={<Icon name="write" />} label="New conversation" showTooltip onClick={() => setChoosing(true)} />}
        />
        {view === 'loading' && initial === 'loading' ? (
          <LoadingList />
        ) : (
          <ConversationList
            conversations={conversations}
            messages={messages}
            unread={unread}
            drafts={drafts}
            openId={openId}
            onOpen={open}
          />
        )}
      </div>

      <section
        ref={conversationPane}
        aria-label={title}
        tabIndex={-1}
        className={cn(
          'min-w-0 flex-1 flex-col outline-none',
          pane === 'conversation' ? 'flex' : pane === 'list' ? 'hidden md:flex' : 'hidden xl:flex',
        )}
      >
        <PaneHeader
          title={title}
          subtitle={aboutOf(conversation)}
          headingLevel={level('conversation')}
          leading={
            <span className="md:hidden">
              <IconButton icon={<Icon name="back" />} label="Back to conversations" onClick={backToList} />
            </span>
          }
          avatar={<Face of={conversation} size="sm" />}
        />
        {view === 'loading' ? (
          <LoadingMessages />
        ) : view === 'error' ? (
          <div className="flex min-h-0 flex-1 items-center justify-center overflow-y-auto">
            <EmptyState
              icon={<Icon name="alert" />}
              tone="danger"
              title="The messages did not load"
              description="Check your connection and try again. Nothing is lost."
              actions={
                <Button className={TOUCH_HEIGHT} onClick={loadAgain}>
                  Try again
                </Button>
              }
            />
          </div>
        ) : (
          <MessageList
            key={openId}
            label={`Messages in ${title}`}
            messages={written}
            unreadFrom={unread[openId]}
            repliesTo={(id) => messages[id]}
            actions={{ ...actionsFor(openId), onOpenThread: openThread }}
            onReadAll={
              pane === 'list' ? undefined : () => setUnread((all) => (all[openId] ? { ...all, [openId]: undefined } : all))
            }
          >
            {written.length === 0 && (
              <EmptyState
                icon={<Icon name="wave" />}
                title={`Say hello to ${firstName(conversation.people[0])}`}
                description={`${FACTS[conversation.people[0]] ?? ''} Only the two of you can read this conversation.`.trim()}
                actions={OPENERS.map((opener) => (
                  <Button
                    key={opener}
                    variant="outline"
                    className={TOUCH_HEIGHT}
                    onClick={() => {
                      draftOf(openId).onChange(opener)
                      focusNext.current = () => field.current
                    }}
                  >
                    {opener}
                  </Button>
                ))}
              />
            )}
          </MessageList>
        )}
        <Write
          key={`write-${openId}`}
          ref={field}
          {...draftOf(openId)}
          placeholder={openId === 'assistant' ? 'Ask a question' : `Message ${title}`}
          notice={notice}
          disabled={view === 'loading' || view === 'error'}
          busy={writing !== undefined}
          onStop={() => writing && change(openId, writing.id, (one) => ({ ...one, status: 'stopped' }))}
        />
      </section>

      {threadStart && (
        <aside
          ref={threadPane}
          aria-label="Thread"
          tabIndex={-1}
          className="flex min-w-0 flex-1 flex-col border-border outline-none xl:max-w-[22.5rem] xl:border-s"
          onKeyDown={(event) => {
            if (event.key === 'Escape' && !event.defaultPrevented) closeThread()
          }}
        >
          <PaneHeader
            title="Thread"
            subtitle={title}
            headingLevel={level('thread')}
            leading={
              <span className="xl:hidden">
                <IconButton icon={<Icon name="back" />} label={`Back to ${title}`} onClick={closeThread} />
              </span>
            }
            actions={
              <span className="hidden xl:inline-flex">
                <IconButton icon={<Icon name="close" />} label="Close thread" onClick={closeThread} />
              </span>
            }
          />
          <MessageList key={threadStart.id} label="Replies" messages={messages[threadStart.id] ?? []} actions={actionsFor(threadStart.id)}>
            <Row message={threadStart} actions={actionsFor(openId)} />
            <Separator
              className="my-2 px-4"
              label={messages[threadStart.id]?.length ? count(messages[threadStart.id].length, 'reply', 'replies') : 'No replies yet'}
            />
          </MessageList>
          <Write
            key={`reply-${threadStart.id}`}
            {...draftOf(threadStart.id)}
            placeholder="Reply"
            strings={REPLY_STRINGS}
          />
        </aside>
      )}

      <Dialog open={choosing} onOpenChange={setChoosing}>
        <DialogOverlay>
          <DialogContent className="max-w-sm">
            <DialogHeader>
              <DialogTitle>New conversation</DialogTitle>
              <DialogDescription>Who do you want to write to?</DialogDescription>
            </DialogHeader>
            <nav aria-label="People">
              <ListItemGroup context="navigation">
                {(['ines', 'jonas', 'leila', 'maya', 'tomas'] as const).map((id) => (
                  <ListItem
                    key={id}
                    leading={<Face of={{ id, people: [id] }} />}
                    title={PEOPLE[id].name}
                    subtitle={PEOPLE[id].about}
                    onTap={() => startWith(id)}
                  />
                ))}
              </ListItemGroup>
            </nav>
          </DialogContent>
        </DialogOverlay>
      </Dialog>

      {/* On touch nothing hovers: a long press opens the actions of a message here. */}
      <Sheet side="bottom" open={menu !== null} onOpenChange={(isOpen) => !isOpen && setMenu(null)}>
        <SheetContent>
          <SheetTitle className="truncate">{menu ? `Message from ${firstName(menu.about.from)}` : 'Message'}</SheetTitle>
          <div className="flex flex-col">
            {menu?.actions.map(({ label, icon, onSelected }) => (
              <Button
                key={label}
                variant="ghost"
                className="min-h-12 w-full !justify-start gap-3"
                onClick={() => {
                  setMenu(null)
                  onSelected()
                }}
              >
                {icon}
                {label}
              </Button>
            ))}
          </div>
        </SheetContent>
      </Sheet>
    </main>
  )
}

/* ─── The list of conversations ───────────────────────────────────────────── */

interface ConversationListProps {
  conversations: Conversation[]
  messages: Record<string, Message[]>
  unread: Record<string, string | undefined>
  drafts: Record<string, string>
  openId: string
  onOpen: (id: string) => void
}

function ConversationList({ conversations, messages, unread, drafts, openId, onOpen }: ConversationListProps) {
  const [search, setSearch] = React.useState('')
  const wanted = search.trim().toLowerCase()
  const rows = conversations
    .filter((one) => [nameOf(one), ...one.people.map((id) => PEOPLE[id].name)].some((name) => name.toLowerCase().includes(wanted)))
    .map((one) => ({ one, written: messages[one.id] ?? [] }))
    .sort((a, b) => when(b.written.at(-1)) - when(a.written.at(-1)))

  return (
    <>
      <div className="shrink-0 p-3">
        <SearchBar aria-label="Search conversations" placeholder="Search by name" value={search} onValueChange={setSearch} />
      </div>
      <div className="relative min-h-0 flex-1 overflow-y-auto overscroll-contain px-2 pb-2">
        {rows.length === 0 ? (
          <EmptyState
            title={`No conversation matches “${search.trim()}”`}
            description="Search for the name of a person or a group."
            actions={
              <Button variant="outline" className={TOUCH_HEIGHT} onClick={() => setSearch('')}>
                Clear search
              </Button>
            }
          />
        ) : (
          <nav aria-label="Conversations">
            <ListItemGroup context="navigation">
              {rows.map(({ one, written }) => {
                const last = written.at(-1)
                const missed = unread[one.id] ? written.length - written.findIndex(({ id }) => id === unread[one.id]) : 0
                return (
                  <ListItem
                    key={one.id}
                    leading={<Face of={one} />}
                    title={nameOf(one)}
                    subtitle={<Preview conversation={one} written={written} draft={one.id === openId ? '' : (drafts[one.id] ?? '')} />}
                    meta={last && (last.day === TODAY ? clock(last.minute) : DAYS[last.day].short)}
                    trailing={
                      missed > 0 ? (
                        <Badge>
                          <span aria-hidden="true">{missed}</span>
                          <span className="sr-only">{count(missed, 'new message', 'new messages')}</span>
                        </Badge>
                      ) : undefined
                    }
                    emphasized={missed > 0}
                    selected={one.id === openId}
                    onTap={() => onOpen(one.id)}
                  />
                )
              })}
            </ListItemGroup>
          </nav>
        )}
      </div>
    </>
  )
}

/** A conversation without messages was just made, so it comes first. */
function when(last: Message | undefined): number {
  return last ? last.day * 24 * 60 + last.minute : Number.MAX_SAFE_INTEGER
}

function Preview({ conversation, written, draft }: { conversation: Conversation; written: Message[]; draft: string }) {
  const last = written.at(-1)
  if (draft.trim()) return <>{`Draft: ${draft}`}</>
  if (!last) return <>No messages yet</>
  if (last.status === 'writing') return <>Writing…</>
  const who = last.from === 'you' ? 'You: ' : conversation.name ? `${firstName(last.from)}: ` : ''
  return (
    <>
      {written.some(({ status }) => status === 'failed') && <span className={cn('font-medium', DANGER_TEXT)}>{'Not sent · '}</span>}
      {`${who}${last.text.split('\n')[0]}`}
    </>
  )
}

/* ─── The messages ────────────────────────────────────────────────────────── */

type MessageAction = NonNullable<React.ComponentProps<typeof MessageRow>['actions']>[number]

interface MessageActions {
  onReact: (id: string, emoji: string) => void
  onCopy: (text: string) => void
  onRetry: (id: string) => void
  onDelete: (id: string) => void
  onContinue: (id: string) => void
  onMenu: (about: Message, actions: MessageAction[]) => void
  /** Left out inside a thread: a reply has no thread of its own. */
  onOpenThread?: (id: string) => void
}

interface MessageListProps {
  label: string
  messages: Message[]
  unreadFrom?: string
  repliesTo?: (id: string) => Message[] | undefined
  actions: MessageActions
  onReadAll?: () => void
  /** Comes before the messages, and scrolls with them. */
  children?: React.ReactNode
}

/** How far from the end still counts as the end, in px. */
const NEAR_END = 32

function MessageList({ label, messages, unreadFrom, repliesTo, actions, onReadAll, children }: MessageListProps) {
  const scroller = React.useRef<HTMLDivElement>(null)
  const content = React.useRef<HTMLDivElement>(null)
  // The line stays where it was when the conversation was opened, although the messages count as read by then.
  const [newFrom, setNewFrom] = React.useState<string | undefined>(unreadFrom)

  // Open at the first new message, or at the end. This goes before the hook, which measures where that is.
  useBeforePaint(() => {
    const line = scroller.current?.querySelector<HTMLElement>('[data-new]')
    if (scroller.current) scroller.current.scrollTop = line ? line.offsetTop - 16 : scroller.current.scrollHeight
  }, [])

  const latest = useJumpToLatest({
    scrollRef: scroller,
    keys: messages.map(({ id }) => id),
    threshold: NEAR_END,
    stickToEnd: true,
    scrollToItem: ({ key }, behavior) => {
      const row = scroller.current?.querySelector<HTMLElement>(`[data-message-id="${key}"]`)
      if (row) scroller.current?.scrollTo?.({ top: row.offsetTop - 48, behavior })
    },
  })
  const atEnd = React.useRef(true)
  atEnd.current = latest.atEnd
  const toEnd = React.useRef(latest.jump)
  toEnd.current = latest.jump

  // At the end, stay there: while an answer grows, the composer gets a line or the keyboard opens.
  React.useEffect(() => {
    const [outer, inner] = [scroller.current, content.current]
    if (!outer || !inner || typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(() => {
      if (atEnd.current) outer.scrollTop = outer.scrollHeight
    })
    observer.observe(outer)
    observer.observe(inner)
    return () => observer.disconnect()
  }, [])

  // Your own message takes you to the end, wherever you were reading.
  const last = messages.at(-1)
  const sending = last?.from === 'you' && last.status === 'sending' ? last.id : undefined
  useBeforePaint(() => {
    if (!sending) return
    toEnd.current({ behavior: 'auto' })
    setNewFrom(undefined)
  }, [sending])

  // Messages that come while you read older ones get the line too.
  const missedFrom = messages.find(({ id, from }) => id === latest.firstUnreadKey && from !== 'you')?.id
  React.useEffect(() => {
    if (missedFrom) setNewFrom(missedFrom)
  }, [missedFrom])

  // And those that came while the conversation was not in view.
  React.useEffect(() => {
    if (unreadFrom) setNewFrom(unreadFrom)
  }, [unreadFrom])

  const isRead = onReadAll !== undefined
  const readAll = React.useRef(onReadAll)
  readAll.current = onReadAll
  React.useEffect(() => {
    const list = scroller.current
    if (list && list.scrollHeight - list.scrollTop - list.clientHeight <= NEAR_END) readAll.current?.()
  }, [latest.atEnd, messages.length, isRead])

  return (
    <div className="relative flex min-h-0 flex-1 flex-col">
      <div
        ref={scroller}
        role="log"
        aria-label={label}
        aria-live={latest.atEnd ? 'polite' : 'off'}
        // An answer that grows is read once, when it is complete.
        aria-busy={messages.some(({ status }) => status === 'writing')}
        tabIndex={0}
        className="relative flex min-h-0 flex-1 flex-col overflow-y-auto overscroll-contain focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:-2px]"
      >
        {/* A short conversation sits at the composer, a thread starts at the top. */}
        <div ref={content} className={cn('mx-auto w-full max-w-[45rem] pb-2 pt-5', repliesTo && (messages.length ? 'mt-auto' : 'my-auto'))}>
          {children}
          {messages.map((one, index) => {
            const previous = messages[index - 1]
            const startsDay = one.day !== previous?.day
            return (
              <React.Fragment key={one.id}>
                {startsDay && <Separator decorative={false} className="mb-2 mt-4 px-4 first:mt-0" label={DAYS[one.day].label} />}
                {one.id === newFrom && <Separator decorative={false} data-new="" className={NEW_LINE} label="New" />}
                <Row
                  message={one}
                  continuation={one.id !== newFrom && continues(one, previous)}
                  replies={repliesTo?.(one.id)}
                  actions={actions}
                />
              </React.Fragment>
            )
          })}
        </div>
      </div>
      <JumpToLatest controller={latest} jumpTo="first-unread" className="absolute bottom-3 left-1/2 z-10 -translate-x-1/2" />
    </div>
  )
}

interface RowProps {
  message: Message
  continuation?: boolean
  replies?: Message[]
  actions: MessageActions
}

function Row({ message: one, continuation = false, replies = [], actions }: RowProps) {
  const text = shownText(one)
  const reactions = Object.entries(one.reactions ?? {}).filter(([, who]) => who.length > 0)
  const lastReply = replies.at(-1)
  const { onOpenThread } = actions
  const byTouch = React.useRef(false)

  const choices: MessageAction[] = one.status
    ? []
    : [
        { label: 'Agree', icon: <Icon name="agree" />, onSelected: () => actions.onReact(one.id, '👍') },
        ...(onOpenThread ? [{ label: 'Reply in thread', icon: <Icon name="reply" />, onSelected: () => onOpenThread(one.id) }] : []),
        { label: 'Copy text', icon: <Icon name="copy" />, onSelected: () => actions.onCopy(one.text) },
      ]

  return (
    <MessageRow
      data-message-id={one.id}
      className={continuation ? undefined : 'mt-2'}
      authorName={PEOPLE[one.from].name}
      avatar={<Face of={{ id: one.from, people: [one.from] }} plain />}
      timestamp={clock(one.minute)}
      continuation={continuation}
      body={one.from === 'assistant' ? <MarkdownRenderer size="sm" className="whitespace-normal" content={text} /> : text}
      status={
        one.status === 'sending' ? (
          'Sending…'
        ) : one.status === 'writing' ? (
          <span className="inline-flex items-center gap-1.5">
            <LiveDot live size="xs" />
            Writing…
          </span>
        ) : undefined
      }
      actions={choices}
      // A mouse that is held down selects text, and has the buttons over the message.
      onPointerDown={(event) => {
        byTouch.current = event.pointerType === 'touch'
      }}
      onLongPress={() => {
        if (byTouch.current && choices.length > 0) actions.onMenu(one, choices)
      }}
      footer={
        one.status === 'failed' ? (
          <div className="flex flex-wrap items-center gap-1">
            <span className={cn('me-1 inline-flex items-center gap-1 text-xs font-medium', DANGER_TEXT)}>
              <Icon name="alert" size={14} />
              Not sent
            </span>
            <Button variant="outline" size="xs" className={TOUCH_HEIGHT} onClick={() => actions.onRetry(one.id)}>
              Try again
            </Button>
            <Button variant="ghost" size="xs" className={TOUCH_HEIGHT} onClick={() => actions.onDelete(one.id)}>
              Delete
            </Button>
          </div>
        ) : one.status === 'stopped' ? (
          <div className="flex items-center gap-2 text-xs text-muted-foreground">
            You stopped this answer.
            <Button variant="outline" size="xs" className={TOUCH_HEIGHT} onClick={() => actions.onContinue(one.id)}>
              Continue
            </Button>
          </div>
        ) : reactions.length > 0 || lastReply ? (
          <div className="flex flex-col items-start gap-1.5">
            {reactions.length > 0 && (
              <ReactionBar
                showAddButton={false}
                reactions={reactions.map(([emoji, who]) => ({
                  emoji,
                  count: who.length,
                  userReacted: who.includes('you'),
                  reactors: who.map((id) => (id === 'you' ? 'You' : PEOPLE[id].name)),
                }))}
                onToggle={(emoji) => actions.onReact(one.id, emoji)}
              />
            )}
            {lastReply && onOpenThread && (
              <ThreadSummary
                data-thread=""
                className={TOUCH_HEIGHT}
                avatars={[...new Set(replies.map(({ from }) => from))].map((id) => ({ id, name: PEOPLE[id].name }))}
                label={count(replies.length, 'reply', 'replies')}
                detail={`Last reply ${lastReply.day === TODAY ? 'at' : DAYS[lastReply.day].label} ${clock(lastReply.minute)}`}
                onTap={() => onOpenThread(one.id)}
              />
            )}
          </div>
        ) : undefined
      }
    />
  )
}

/* ─── Writing ─────────────────────────────────────────────────────────────── */

const REPLY_STRINGS = { composerLabel: 'Reply in thread', messageLabel: 'Reply', sendLabel: 'Send reply' }

interface WriteProps {
  value: string
  onChange: (text: string) => void
  onSend: (text: string) => void
  placeholder: string
  notice?: string
  disabled?: boolean
  busy?: boolean
  onStop?: () => void
  strings?: typeof REPLY_STRINGS
}

/** A sibling below the messages, never inside them, so that it stays in place while they scroll. */
const Write = React.forwardRef<HTMLTextAreaElement, WriteProps>(function Write({ notice, onSend, ...composer }, ref) {
  return (
    <div className="mx-auto w-full max-w-[45rem] shrink-0 px-4 pb-[max(1rem,env(safe-area-inset-bottom))]">
      {/* The line is there without words too, so that nothing moves when they appear. */}
      <p role="status" className="m-0 h-5 truncate text-xs leading-5 text-muted-foreground">
        {notice}
      </p>
      <RefractionComposer ref={ref} minLines={1} maxLines={6} onSubmit={({ plainText }) => onSend(plainText)} {...composer} />
    </div>
  )
})

/* ─── Loading ─────────────────────────────────────────────────────────────── */

function LoadingList() {
  return (
    <div role="status" aria-label="Loading conversations" className="flex flex-col gap-5 px-4 pt-5">
      {[60, 45, 70, 50, 65, 40].map((width, index) => (
        <div key={index} className="flex items-center gap-3">
          <Skeleton shape="circular" width={40} height={40} className="shrink-0" />
          <div className="flex min-w-0 flex-1 flex-col gap-2">
            <Skeleton height={12} width={`${width}%`} />
            <Skeleton height={12} width="90%" />
          </div>
        </div>
      ))}
    </div>
  )
}

function LoadingMessages() {
  return (
    <div role="status" aria-label="Loading messages" className="flex min-h-0 flex-1 flex-col justify-end overflow-hidden">
      <div className="mx-auto flex w-full max-w-[45rem] flex-col gap-6 px-4 pb-4">
        {[['80%', '45%'], ['55%'], ['90%', '70%', '30%'], ['40%'], ['75%', '50%']].map((lines, index) => (
          <div key={index} className="flex gap-3">
            <Skeleton shape="circular" width={36} height={36} className="shrink-0" />
            <div className="flex min-w-0 flex-1 flex-col gap-2 pt-1">
              <Skeleton height={12} width={120} />
              {lines.map((width) => (
                <Skeleton key={width} height={12} width={width} />
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

/* ─── Small parts ─────────────────────────────────────────────────────────── */

const DANGER_TEXT = 'text-[color:hsl(var(--destructive-text,var(--destructive)))]'
/** A small button is 44 px high where people use a finger. */
const TOUCH_HEIGHT = '[@media(pointer:coarse)]:min-h-11'
const NEW_LINE = 'my-2 px-4 [--rfr-separator-bg:hsl(var(--primary))] [--rfr-separator-label-fg:hsl(var(--primary-text,var(--primary)))]'

interface FaceProps {
  of: Conversation
  size?: 'sm' | 'md'
  /** Without the dot that says whether the person is there. */
  plain?: boolean
}

/** Always beside a name, so it says nothing itself. */
function Face({ of, size = 'md', plain = false }: FaceProps) {
  const person = PEOPLE[of.people[0]]
  const presence = !plain && !of.name && 'presence' in person ? person.presence : undefined
  return (
    <Avatar aria-hidden="true" size={size} shape={of.name ? 'square' : 'circle'} presence={presence}>
      <AvatarFallback>{of.people[0] === 'assistant' ? <Icon name="assistant" size={18} /> : getInitials(nameOf(of))}</AvatarFallback>
    </Avatar>
  )
}

const ICONS = {
  write: 'M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z',
  back: 'M19 12H5M12 19l-7-7 7-7',
  close: 'M18 6 6 18M6 6l12 12',
  reply: 'M21 12a8 8 0 0 1-8 8H4l2.3-2.8A8 8 0 1 1 21 12z',
  copy: 'M9 9h11v11H9zM5 15H4V4h11v1',
  agree: 'M7 11v10H3V11zM7 11l4-8a2.5 2.5 0 0 1 2.5 2.5V9h5.3a2 2 0 0 1 2 2.3l-1.2 8a2 2 0 0 1-2 1.7H7',
  alert: 'M12 8v5M12 16.5v.01M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z',
  assistant: 'M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9zM19 16v4M17 18h4',
  wave: 'M21 11.5a8.4 8.4 0 0 1-12 7.6L3 21l1.9-6A8.5 8.5 0 1 1 21 11.5zM9 13.5a4 4 0 0 0 6 0M9 9.5v.01M15 9.5v.01',
}

function Icon({ name, size = 18 }: { name: keyof typeof ICONS; size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.75}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      focusable="false"
      className="shrink-0"
    >
      <path d={ICONS[name]} />
    </svg>
  )
}

/** The server cannot measure, and warns about an effect that would. */
const useBeforePaint = typeof window === 'undefined' ? React.useEffect : React.useLayoutEffect

/** Runs something after a while, unless the screen is gone by then. */
function useLater() {
  const timers = React.useRef(new Set<ReturnType<typeof setTimeout>>())
  React.useEffect(() => {
    const running = timers.current
    return () => running.forEach((timer) => clearTimeout(timer))
  }, [])
  return React.useCallback((run: () => void, ms: number) => {
    timers.current.add(setTimeout(run, ms))
  }, [])
}

/**
 * A keyboard on a screen covers the page and does not change `dvh`. While one is
 * open, the screen is as high as what is left, so that the header and the
 * composer both stay in view.
 */
function useHeightAboveKeyboard(screen: React.RefObject<HTMLElement | null>) {
  React.useEffect(() => {
    const viewport = window.visualViewport
    if (!viewport) return
    const fit = () => {
      if (!screen.current) return
      // Zooming in makes the viewport smaller too, and is no keyboard.
      const keyboard = viewport.scale === 1 && window.innerHeight - viewport.height > 120
      screen.current.style.height = keyboard ? `${viewport.height}px` : ''
      if (keyboard) screen.current.scrollIntoView?.({ block: 'start' })
    }
    viewport.addEventListener('resize', fit)
    return () => viewport.removeEventListener('resize', fit)
  }, [screen])
}
