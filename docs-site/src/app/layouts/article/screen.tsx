'use client'

import { useEffect, useRef, useState, type FormEvent, type MouseEvent, type ReactNode, type RefObject } from 'react'
import {
  Breadcrumbs,
  Button,
  Callout,
  CalloutContent,
  CalloutDescription,
  CodeBlock,
  CodeBlockContent,
  CodeBlockHeader,
  CommandDialog,
  EmptyState,
  Field,
  Keycap,
  LinkCard,
  Sheet,
  SheetClose,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
  Sidebar,
  Skeleton,
  SkeletonText,
  SkipToContent,
  TableOfContents,
  Textarea,
  buttonVariants,
  proseVariants,
  type CommandDialogGroupData,
} from '@refraction-ui/react'

type ArticleState = 'ready' | 'loading' | 'empty' | 'error'

interface Page {
  path: string
  title: string
  about: string
}

/** Every page of the docs, in reading order. In a product the paths are routes; here they are fragments that lead nowhere. */
const SECTIONS: { title: string; pages: Page[] }[] = [
  {
    title: 'Start here',
    pages: [
      { path: '#/start/quickstart', title: 'Quickstart', about: 'Take a first test payment in ten minutes' },
      { path: '#/start/api-keys', title: 'API keys', about: 'Create, limit and replace the keys of your account' },
      { path: '#/start/test-mode', title: 'Test mode', about: 'Card numbers that succeed, fail or ask for a code' },
    ],
  },
  {
    title: 'Payments',
    pages: [
      { path: '#/payments/take', title: 'Take a payment', about: 'Create an order and show the payment form' },
      { path: '#/payments/refund', title: 'Refund a payment', about: 'Give back all or part of a payment' },
      { path: '#/payments/webhooks', title: 'Receive events with webhooks', about: 'Learn on your server that something happened' },
      { path: '#/payments/payouts', title: 'Match payouts to orders', about: 'See which orders a bank transfer is made of' },
    ],
  },
  {
    title: 'Reference',
    pages: [
      { path: '#/reference/events', title: 'Event types', about: 'Every event, with an example of its data' },
      { path: '#/reference/errors', title: 'Errors', about: 'What each code means and what to do about it' },
      { path: '#/reference/limits', title: 'Rate limits', about: 'How many requests an account can make' },
    ],
  },
]

const PAGES = SECTIONS.flatMap((section) => section.pages)
const CURRENT = PAGES.findIndex((page) => page.path === '#/payments/webhooks')
const ARTICLE = PAGES[CURRENT]
const PREVIOUS = PAGES[CURRENT - 1]
const NEXT = PAGES[CURRENT + 1]
const MOST_READ = PAGES.filter((page) => ['Quickstart', 'Take a payment', 'Event types'].includes(page.title))

const NAVIGATION = SECTIONS.map(({ title, pages }) => ({
  title,
  items: pages.map((page) => ({ label: page.title, href: page.path })),
}))

/** The headings by their id, which the links, the contents and the search share. */
const HEADINGS = {
  'before-you-start': 'Before you start',
  'how-an-event-reaches-you': 'How an event reaches you',
  'create-an-endpoint': 'Create an endpoint',
  'answer-within-five-seconds': 'Answer within five seconds',
  'verify-the-signature': 'Verify the signature',
  'retries-and-order': 'Retries and order',
  'handle-an-event-twice': 'Handle the same event twice',
  'test-on-your-computer': 'Test on your computer',
  'go-live': 'Go live',
}

const RETRIES = [
  { attempt: 1, wait: 'none', since: 'at once' },
  { attempt: 2, wait: '1 minute', since: '1 min' },
  { attempt: 3, wait: '10 minutes', since: '11 min' },
  { attempt: 4, wait: '1 hour', since: '1 h 11 min' },
  { attempt: 5, wait: '6 hours', since: '7 h 11 min' },
]

const SERVER_CODE = `import express from 'express'
import { readEvent } from './events.js'
import { queue } from './queue.js'

const app = express()
const rawBody = express.raw({ type: 'application/json' })

app.post('/webhooks', rawBody, async (request, response) => {
  const event = readEvent(request)
  if (!event) return response.sendStatus(400)

  await queue.add(event)
  response.sendStatus(200)
})

app.listen(3000)`

const SIGNATURE_CODE = `import { createHmac, timingSafeEqual } from 'node:crypto'

// Returns the event, or null when somebody else sent it.
export function readEvent(request) {
  const header = request.get('Larkspur-Signature') ?? ''
  const sent = Buffer.from(header, 'hex')
  const expected = createHmac('sha256', process.env.SIGNING_KEY)
    .update(request.body)
    .digest()

  if (sent.length !== expected.length) return null
  if (!timingSafeEqual(sent, expected)) return null
  return JSON.parse(request.body)
}`

const LISTEN_COMMAND = `larkspur listen --forward-to localhost:3000/webhooks
larkspur trigger order.paid`

/** How long the sample takes to load after "Try again", and how long "Copied" stays. */
const RELOAD_MS = 900
const COPIED_MS = 2000

export default function ArticleLayout({ state = 'ready' }: { state?: ArticleState }) {
  const [view, setView] = useState(state)
  const [retrying, setRetrying] = useState(false)
  const [searching, setSearching] = useState(false)
  const [query, setQuery] = useState('')
  const main = useRef<HTMLElement>(null)
  const article = useRef<HTMLDivElement>(null)
  const ready = view === 'ready'
  const currentPath = view === 'empty' ? undefined : ARTICLE.path

  useEffect(() => {
    setView(state)
    setRetrying(false)
  }, [state])

  useEffect(() => {
    if (!retrying) return
    const timer = setTimeout(() => {
      setRetrying(false)
      setView('ready')
    }, RELOAD_MS)
    return () => clearTimeout(timer)
  }, [retrying])

  const retry = () => {
    setView('loading')
    setRetrying(true)
    // The button that had the focus is gone.
    main.current?.focus({ preventScroll: true })
  }

  return (
    <div className="min-h-dvh bg-background text-foreground">
      <SkipToContent targetId="article">Skip to the article</SkipToContent>

      <header className="sticky top-0 z-40 h-14 border-b border-border bg-background print:hidden">
        <div className="mx-auto flex h-full max-w-[90rem] items-center gap-1 px-2 sm:px-4 lg:px-6">
          <NavigationSheet currentPath={currentPath} />
          <a
            href="#/"
            className="me-auto truncate rounded-sm px-1 [@media(pointer:coarse)]:py-3 font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
          >
            Larkspur Docs
          </a>
          <Button
            variant="outline"
            touchTarget
            aria-haspopup="dialog"
            className="max-lg:w-10 max-lg:px-0 lg:w-64 lg:justify-start lg:px-3"
            onClick={() => setSearching(true)}
          >
            <SearchIcon />
            <span className="font-normal text-muted-foreground max-lg:sr-only">Search the docs</span>
            <span aria-hidden="true" className="ms-auto flex gap-1 max-lg:hidden">
              <Keycap legend="Mod" size="sm" />
              <Keycap legend="K" size="sm" />
            </span>
          </Button>
          {ready && <ContentsSheet article={article} />}
        </div>
      </header>

      <div className="mx-auto grid max-w-[90rem] grid-cols-[minmax(0,1fr)] lg:grid-cols-[16rem_minmax(0,1fr)] xl:grid-cols-[16rem_minmax(0,1fr)_14rem]">
        <div className="max-lg:hidden print:hidden">
          <Sidebar
            aria-label="Documentation"
            sections={NAVIGATION}
            currentPath={currentPath}
            className="sticky top-14 h-[calc(100dvh-3.5rem)]"
          />
        </div>

        <main
          ref={main}
          id="article"
          tabIndex={-1}
          aria-busy={view === 'loading'}
          className="scroll-mt-14 px-4 pb-16 pt-8 outline-none sm:px-8 lg:pt-12"
        >
          <div className="mx-auto max-w-[36rem]">
            {view === 'empty' ? (
              <NotFound onSearch={() => setSearching(true)} />
            ) : (
              <>
                <Breadcrumbs
                  items={[
                    { label: 'Docs', href: '#/' },
                    { label: 'Payments', href: '#/payments' },
                    { label: 'Webhooks' },
                  ]}
                />
                {/* The navigation knows the title, so it is here before the text is. */}
                <h1 className="mb-4 mt-3 text-balance text-3xl font-semibold tracking-tight sm:text-4xl">
                  {ARTICLE.title}
                </h1>
                {view === 'loading' && <LoadingText />}
                {view === 'error' && <LoadError onRetry={retry} />}
                {ready && (
                  <>
                    <ArticleText articleRef={article} />
                    <ArticleEnd />
                  </>
                )}
              </>
            )}
          </div>
        </main>

        {ready && (
          <div className="max-xl:hidden print:hidden">
            <div className="sticky top-14 max-h-[calc(100dvh-3.5rem)] overflow-y-auto px-4 py-12">
              <p className="mb-3 text-sm font-medium">On this page</p>
              <TableOfContents aria-label="On this page" containerRef={article} selectors="h2, h3" />
            </div>
          </div>
        )}
      </div>

      <CommandDialog
        open={searching}
        onOpenChange={setSearching}
        title="Search the docs"
        placeholder="Search the docs"
        groups={search(query, ready)}
        onQueryChange={setQuery}
        // `assign`, because setting the same hash twice does not scroll again.
        onSelect={(item) => window.location.assign(item.id)}
        emptyLabel={`Nothing found for “${query.trim()}”. Try one word, or a word from an error message.`}
      />
    </div>
  )
}

/** The headings of this article, then the pages, that have every word of the query. */
function search(query: string, withHeadings: boolean): CommandDialogGroupData[] {
  const words = query.toLowerCase().split(/\s+/).filter(Boolean)
  const groups: CommandDialogGroupData[] = [
    {
      id: 'headings',
      heading: 'On this page',
      items: withHeadings ? Object.entries(HEADINGS).map(([id, label]) => ({ id: `#${id}`, label })) : [],
    },
    {
      id: 'pages',
      heading: 'Pages',
      items: PAGES.map((page) => ({ id: page.path, label: page.title, description: page.about })),
    },
  ]
  // Before anything is typed, the pages are more use than the headings on screen.
  if (words.length === 0) return groups.slice(1)
  return groups
    .map((group) => ({
      ...group,
      items: group.items.filter((item) => {
        const text = `${item.label} ${item.description ?? ''}`.toLowerCase()
        return words.every((word) => text.includes(word))
      }),
    }))
    .filter((group) => group.items.length > 0)
}

/** Closes a sheet when one of the links in it is followed. */
function onLinkClick(close: () => void) {
  return (event: MouseEvent<HTMLElement>) => {
    if ((event.target as Element).closest('a')) close()
  }
}

/** The section navigation, under 1024 px. */
function NavigationSheet({ currentPath }: { currentPath?: string }) {
  const [open, setOpen] = useState(false)
  return (
    <Sheet open={open} onOpenChange={setOpen} side="left">
      <SheetTrigger
        aria-label="Open the navigation"
        className={buttonVariants({ variant: 'ghost', size: 'icon', touchTarget: 'true' }) + ' lg:hidden'}
      >
        <MenuIcon />
      </SheetTrigger>
      <SheetContent className="px-0 pt-4">
        <SheetTop title="Larkspur Docs" description="All pages of the documentation" />
        <Sidebar
          aria-label="Documentation"
          sections={NAVIGATION}
          currentPath={currentPath}
          onClick={onLinkClick(() => setOpen(false))}
          // A sidebar is hidden on a phone, where this sheet is the way to it.
          className="!flex w-full border-0 bg-transparent"
        />
      </SheetContent>
    </Sheet>
  )
}

/** The contents of the article, under 1280 px. */
function ContentsSheet({ article }: { article: RefObject<HTMLElement | null> }) {
  const [open, setOpen] = useState(false)
  return (
    <Sheet open={open} onOpenChange={setOpen} side="bottom">
      <SheetTrigger
        className={buttonVariants({ variant: 'ghost', touchTarget: 'true' }) + ' px-3 xl:hidden'}
      >
        On this page
      </SheetTrigger>
      <SheetContent className="px-0 pt-4">
        <SheetTop title="On this page" description={`The headings of “${ARTICLE.title}”`} />
        <TableOfContents
          aria-label="On this page"
          containerRef={article}
          selectors="h2, h3"
          onClick={onLinkClick(() => setOpen(false))}
          // Entries as high as a finger needs.
          className="px-6 [--rfr-table-of-contents-padding-y:0.8125rem]"
        />
      </SheetContent>
    </Sheet>
  )
}

function SheetTop({ title, description }: { title: string; description: string }) {
  return (
    <div className="mb-4 flex items-center justify-between gap-4 ps-6 pe-4">
      <SheetHeader>
        <SheetTitle>{title}</SheetTitle>
        <SheetDescription className="sr-only">{description}</SheetDescription>
      </SheetHeader>
      <SheetClose
        aria-label="Close"
        className={buttonVariants({ variant: 'ghost', size: 'icon', touchTarget: 'true' })}
      >
        <CloseIcon />
      </SheetClose>
    </div>
  )
}

function ArticleText({ articleRef }: { articleRef: RefObject<HTMLDivElement | null> }) {
  return (
    <>
      <p className="text-pretty text-lg text-muted-foreground">
        A webhook tells your server that something happened, such as an order being paid, within a few
        seconds. At the end of this guide your server receives events and can prove who sent them.
      </p>
      <p className="mb-8 mt-4 border-b border-border pb-6 text-sm text-muted-foreground">
        Updated <time dateTime="2026-05-12">12 May 2026</time> · 6 minutes to read
      </p>

      <div ref={articleRef} className={proseVariants()}>
        <Heading id="before-you-start" />
        <p>You need three things. All examples use test data, so no money moves.</p>
        <ul>
          <li>
            An <a href="#/start/api-keys">API key</a> in test mode.
          </li>
          <li>
            A server that answers requests over HTTPS. The examples use Node 22 with Express, and any
            language works.
          </li>
          <li>A queue, or a table in your database, where work can wait.</li>
        </ul>

        <Heading id="how-an-event-reaches-you" />
        <p>
          When an order is paid, refunded or cancelled, we send a <code>POST</code> request to an address
          that you choose. Your server answers <code>200</code> to say that it has the event. Without that
          answer we send the event again.
        </p>
        <DeliveryFigure />

        <Heading id="create-an-endpoint" />
        <p>
          An endpoint is one route on your server. It checks the event, puts it in your queue and answers.
          You write <code>readEvent</code> in <a href="#verify-the-signature">Verify the signature</a>.
        </p>
        <CodeSample title="server.js" code={SERVER_CODE} />
        <p>
          Then add its address in the dashboard under <strong>Developers</strong>,{' '}
          <strong>Webhooks</strong>, and choose the events you want. Choose only those you use: each one is a
          request that your server has to answer.
        </p>

        <Heading id="answer-within-five-seconds" level={3} />
        <p>
          Answer first and do the work afterwards. Sending a receipt or updating stock in the route itself is
          fine on a quiet day and too slow on a busy one.
        </p>
        <Note variant="warning" title="A slow answer counts as no answer">
          After 5 seconds we close the request and send the event again, even if your server was about to
          finish. The work is then done twice.
        </Note>

        <Heading id="verify-the-signature" />
        <p>
          Anybody can send a request to a public address. Each event from us has a signature in the{' '}
          <code>Larkspur-Signature</code> header, made with a key that only you and we have. Compute it
          yourself and compare the two.
        </p>
        <CodeSample title="events.js" code={SIGNATURE_CODE} />
        <Note variant="info" title="Use the body exactly as it arrived">
          Most frameworks turn the body into an object before your code sees it. Written out again, it has
          other spaces, and the signature never matches.
        </Note>

        <Heading id="retries-and-order" />
        <p>An event that gets no <code>200</code> is sent up to five times over about seven hours.</p>
        <table>
          <thead>
            <tr>
              <th scope="col">Attempt</th>
              <th scope="col">Wait before it</th>
              <th scope="col">Since the event</th>
            </tr>
          </thead>
          <tbody>
            {RETRIES.map((retry) => (
              <tr key={retry.attempt}>
                <td>{retry.attempt}</td>
                <td>{retry.wait}</td>
                <td>{retry.since}</td>
              </tr>
            ))}
          </tbody>
        </table>
        <p>
          After the fifth attempt the event is marked as failed. You can send it again from the dashboard for
          30 days. Because of these waits a refund can arrive before its payment, so read the time in{' '}
          <code>event.created</code> and don’t rely on the order of arrival.
        </p>

        <Heading id="handle-an-event-twice" level={3} />
        <p>
          The same event can arrive more than once, for example when your answer was lost on the way. Save each{' '}
          <code>event.id</code> with a unique index, and skip an event whose id you already have.
        </p>

        <Heading id="test-on-your-computer" />
        <p>
          The command line tool passes test events on to your own computer, without a public address. Run the
          first line in one window and the second in another.
        </p>
        <CodeSample title="Terminal" code={LISTEN_COMMAND} />
        <p>
          The first window shows each event with the answer your server gave. You should see{' '}
          <code>200</code> next to <code>order.paid</code>.
        </p>

        <Heading id="go-live" />
        <p>Before you add the address of your live server, check these four things:</p>
        <ol>
          <li>The route answers in less than a second with 50 events at once.</li>
          <li>A request with a wrong signature gets a 400 and changes nothing.</li>
          <li>The same event sent twice does the work once.</li>
          <li>Somebody gets a message when an event has failed five times.</li>
        </ol>
        <p>
          Live events are signed with another key than test events. Copy it from the dashboard into the
          settings of your live server.
        </p>
      </div>
    </>
  )
}

/** A heading that links and the contents can reach. The margin keeps it clear of the header. */
function Heading({ id, level = 2 }: { id: keyof typeof HEADINGS; level?: 2 | 3 }) {
  const Tag = level === 2 ? 'h2' : 'h3'
  return (
    <Tag id={id} className="scroll-mt-20">
      {HEADINGS[id]}
    </Tag>
  )
}

function Note({ variant, title, children }: { variant: 'info' | 'warning'; title: string; children: ReactNode }) {
  return (
    <Callout variant={variant} className="not-prose my-6">
      <CalloutContent>
        <p className="font-semibold">{title}</p>
        <CalloutDescription>{children}</CalloutDescription>
      </CalloutContent>
    </Callout>
  )
}

const COPY_LABEL = { idle: 'Copy', copied: 'Copied', failed: 'Couldn’t copy' }

function CodeSample({ title, code }: { title: string; code: string }) {
  const [copy, setCopy] = useState<keyof typeof COPY_LABEL>('idle')

  useEffect(() => {
    if (copy === 'idle') return
    const timer = setTimeout(() => setCopy('idle'), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copy])

  const copyCode = async () => {
    try {
      await navigator.clipboard.writeText(code)
      setCopy('copied')
    } catch {
      // The browser may not allow it; the code can still be selected.
      setCopy('failed')
    }
  }

  return (
    <CodeBlock className="not-prose my-6">
      <CodeBlockHeader>
        <span>{title}</span>
        <Button variant="ghost" size="xs" touchTarget className="-me-2" onClick={copyCode}>
          {copy === 'copied' ? <CheckIcon /> : <CopyIcon />}
          {COPY_LABEL[copy]}
          <span className="sr-only"> {title}</span>
        </Button>
        <span role="status" className="sr-only">
          {copy === 'idle' ? '' : COPY_LABEL[copy]}
        </span>
      </CodeBlockHeader>
      <CodeBlockContent role="group" aria-label={title}>
        <code>{highlight(code)}</code>
      </CodeBlockContent>
    </CodeBlock>
  )
}

const TOKEN_KINDS = ['comment', 'string', 'keyword', 'number']
const TOKENS =
  /(\/\/.*)|('[^']*')|(\b(?:async|await|const|export|from|function|if|import|null|return)\b)|(\b\d+\b)/g

/** Marks up the sample with the class names a CodeBlock has colours for. In a product your highlighter does this. */
function highlight(code: string): ReactNode[] {
  const parts: ReactNode[] = []
  let end = 0
  for (const match of code.matchAll(TOKENS)) {
    const kind = TOKEN_KINDS[match.slice(1).findIndex((text) => text !== undefined)]
    parts.push(
      code.slice(end, match.index),
      <span key={match.index} className={`token ${kind}`}>
        {match[0]}
      </span>,
    )
    end = match.index + match[0].length
  }
  parts.push(code.slice(end))
  return parts
}

/** Drawn 360 wide, so its text stays readable on a phone. */
function DeliveryFigure() {
  return (
    <figure className="not-prose my-8">
      <div className="rounded-lg border border-border bg-card p-4">
        <svg
          viewBox="0 0 360 240"
          role="img"
          aria-label="Larkspur sends order.paid to your server and gets no answer for 5 seconds. It sends the event a second time, and your server answers 200 OK."
          className="mx-auto block w-full max-w-md text-[0.8125rem]"
        >
          <g className="stroke-border" strokeWidth="1.5" strokeDasharray="4 4">
            <path d="M72 44V236" />
            <path d="M288 44V236" />
          </g>
          <g className="fill-muted stroke-border" strokeWidth="1">
            <rect x="8" y="8" width="128" height="36" rx="6" />
            <rect x="224" y="8" width="128" height="36" rx="6" />
          </g>
          <g className="fill-none stroke-primary" strokeWidth="1.75" strokeLinecap="round" strokeLinejoin="round">
            <path d="M76 88H284M277 82.5L284 88L277 93.5" />
            <path d="M76 160H284M277 154.5L284 160L277 165.5" />
            <path d="M284 212H76M83 206.5L76 212L83 217.5" />
          </g>
          <g className="fill-foreground font-medium" textAnchor="middle">
            <text x="72" y="30.5">Larkspur</text>
            <text x="288" y="30.5">Your server</text>
          </g>
          <g className="fill-foreground" textAnchor="middle">
            <text x="180" y="79">order.paid</text>
            <text x="180" y="151">order.paid, second attempt</text>
            <text x="180" y="203">200 OK</text>
          </g>
          <text x="180" y="118" textAnchor="middle" className="fill-muted-foreground">
            No answer for 5 seconds
          </text>
        </svg>
      </div>
      <figcaption className="mt-3 text-pretty text-sm text-muted-foreground">
        An event that gets no answer the first time. The second attempt is one minute later.
      </figcaption>
    </figure>
  )
}

function ArticleEnd() {
  return (
    <div className="mt-12 space-y-8 print:hidden">
      <Helpful />
      <nav aria-label="Previous and next page" className="grid gap-4 sm:grid-cols-2">
        <LinkCard href={PREVIOUS.path} className="p-4">
          <span className="block text-sm text-muted-foreground">Previous</span>
          <span className="mt-1 block font-medium">{PREVIOUS.title}</span>
        </LinkCard>
        <LinkCard href={NEXT.path} className="p-4 sm:text-end">
          <span className="block text-sm text-muted-foreground">Next</span>
          <span className="mt-1 block font-medium">{NEXT.title}</span>
        </LinkCard>
      </nav>
      <p className="text-sm text-muted-foreground">
        Something wrong on this page?{' '}
        <a
          href="#/support/report"
          className="rounded-sm text-foreground underline underline-offset-4 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
        >
          Report a mistake
        </a>
      </p>
    </div>
  )
}

/** Puts the focus on what takes the place of the button that was pressed. */
const focusOnMount = (node: HTMLElement | null) => node?.focus()

function Helpful() {
  const [step, setStep] = useState<'ask' | 'explain' | 'done'>('ask')

  const send = (event: FormEvent) => {
    event.preventDefault()
    setStep('done')
  }

  return (
    <section aria-labelledby="helpful" className="rounded-lg border border-border p-4 sm:p-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 id="helpful" className="font-semibold">
          Was this page helpful?
        </h2>
        {step === 'ask' && (
          <div className="flex gap-2">
            <Button variant="outline" className="min-w-16" touchTarget onClick={() => setStep('done')}>
              Yes
            </Button>
            <Button variant="outline" className="min-w-16" touchTarget onClick={() => setStep('explain')}>
              No
            </Button>
          </div>
        )}
        {step === 'done' && (
          <p ref={focusOnMount} tabIndex={-1} className="text-sm text-muted-foreground outline-none">
            Thank you. We read every answer.
          </p>
        )}
      </div>
      {step === 'explain' && (
        <form onSubmit={send} className="mt-4 space-y-4">
          <Field label="What was missing or wrong?" hint="Optional. Please leave out keys and customer data.">
            <Textarea ref={focusOnMount} name="missing" rows={3} />
          </Field>
          <Button type="submit">Send</Button>
        </form>
      )}
    </section>
  )
}

function LoadingText() {
  return (
    <>
      <p role="status" className="sr-only">
        Loading the page
      </p>
      <div aria-hidden="true" className="space-y-8 pt-2">
        <SkeletonText lines={2} />
        <SkeletonText lines={4} />
        <Skeleton shape="rectangular" height="14rem" />
        <SkeletonText lines={5} />
      </div>
    </>
  )
}

function LoadError({ onRetry }: { onRetry: () => void }) {
  return (
    <EmptyState
      role="alert"
      bordered
      tone="danger"
      icon={<AlertIcon />}
      title="The text of this page didn’t load"
      description="Check your connection and try again. If it still fails, our status page says whether the problem is ours."
      actions={
        <>
          <Button onClick={onRetry}>Try again</Button>
          <Button variant="outline" asChild>
            <a href="#/status">Open the status page</a>
          </Button>
        </>
      }
      className="mt-6"
    />
  )
}

/** No article at this address. */
function NotFound({ onSearch }: { onSearch: () => void }) {
  return (
    <>
      <h1 className="text-balance text-3xl font-semibold tracking-tight sm:text-4xl">We can’t find that page</h1>
      <p className="mt-4 text-pretty text-muted-foreground">
        It may have been renamed when we rewrote the payment guides in May. Search for a word from its title,
        or start from one of the pages below.
      </p>
      <Button className="mt-6" onClick={onSearch}>
        <SearchIcon />
        Search for it
      </Button>
      <h2 className="mb-3 mt-12 font-semibold">Most read</h2>
      <ul className="space-y-3">
        {MOST_READ.map((page) => (
          <li key={page.path}>
            <LinkCard href={page.path} className="p-4">
              <span className="block font-medium">{page.title}</span>
              <span className="mt-1 block text-sm text-muted-foreground">{page.about}</span>
            </LinkCard>
          </li>
        ))}
      </ul>
    </>
  )
}

function Icon({ d, className = 'size-4' }: { d: string; className?: string }) {
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={className}
    >
      <path d={d} />
    </svg>
  )
}

const SearchIcon = () => <Icon d="M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14M20.5 20.5L16 16" />
const MenuIcon = () => <Icon className="size-5" d="M4 6.5H20M4 12H20M4 17.5H20" />
const CloseIcon = () => <Icon className="size-5" d="M6 6L18 18M18 6L6 18" />
const CopyIcon = () => <Icon d="M9 9H20V20H9ZM5 15H4V4H15V5" />
const CheckIcon = () => <Icon d="M5 12.5L10 17.5L19.5 7" />
const AlertIcon = () => <Icon className="size-6" d="M12 8V13M12 16.5V16.6M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18" />
