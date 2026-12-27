'use client'

import * as React from 'react'
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
  Badge,
  Button,
  Field,
  Footer,
  Input,
  Navbar,
  NumberedSteps,
  PricingCard,
  ProgressBar,
  SectionHead,
  SegmentedControl,
  SegmentedControlItem,
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  Timeline,
  type TimelineItemData,
} from '@refraction-ui/react'

/* ------------------------------------------------------------------ */
/*  Words and data                                                     */
/* ------------------------------------------------------------------ */

const PRODUCT = 'Kilnday'
const CONTACT = 'hello@kilnday.example'

/** The main action has the same words in the bar, at the top, on the free plan and at the end. */
const MAIN_ACTION = 'Start free'

const NAV_LINKS = [
  { label: 'How it works', href: '#how' },
  { label: 'Price', href: '#price' },
  { label: 'Questions', href: '#questions' },
]

type Plan = 'one-kiln' | 'studio'
type Billing = 'monthly' | 'yearly'

const STUDIO_MONTHLY = 18
const MONTHS_PAID_IN_A_YEAR = 10
const STUDIO_YEARLY = STUDIO_MONTHLY * MONTHS_PAID_IN_A_YEAR
const STUDIO_PRICE: Record<Billing, { price: string; period: string; note: string }> = {
  monthly: {
    price: `£${STUDIO_MONTHLY}`,
    period: 'a month',
    note: 'Billed monthly. Stop any month.',
  },
  yearly: {
    price: `£${STUDIO_YEARLY}`,
    period: 'a year',
    note: `£${STUDIO_YEARLY / 12} a month, billed once. Two months free.`,
  },
}

type Shape = 'plate' | 'bowl' | 'mug' | 'cup' | 'vase' | 'teapot'
type Owner = keyof typeof OWNER_COLOR

/** In the kiln, a colour says whose piece it is. */
const OWNER_COLOR = {
  Amara: 'text-category-7',
  Ines: 'text-category-2',
  Joel: 'text-category-5',
  Priya: 'text-category-3',
  Tomas: 'text-category-1',
}

interface Piece {
  id: string
  name: string
  owner: Owner
  shape: Shape
  /** The share of one shelf it needs, in per cent. */
  space: number
  /** How many stand side by side in that space. */
  count?: number
}

interface WaitingPiece extends Piece {
  /** What its maker is told once it is in the load. */
  message: string
}

const FULL_SHELF = 100
/** From here a firing is worth the electricity. */
const READY_AT = 90

const IN_KILN: Piece[][] = [
  [
    { id: 'plate', name: 'dinner plate', owner: 'Amara', shape: 'plate', space: 44 },
    { id: 'soup-bowl', name: 'soup bowl', owner: 'Tomas', shape: 'bowl', space: 30 },
  ],
  [{ id: 'mugs', name: 'three mugs', owner: 'Ines', shape: 'mug', space: 48, count: 3 }],
  [
    { id: 'vase', name: 'bud vase', owner: 'Amara', shape: 'vase', space: 20 },
    { id: 'salad-bowl', name: 'salad bowl', owner: 'Joel', shape: 'bowl', space: 34 },
  ],
]

const ON_THE_RACK: WaitingPiece[] = [
  {
    id: 'serving-bowl',
    name: 'Serving bowl',
    owner: 'Joel',
    shape: 'bowl',
    space: 40,
    message: 'Your serving bowl is in Thursday’s glaze firing. Collect it from Saturday, 10:00.',
  },
  {
    id: 'cups',
    name: 'Three small cups',
    owner: 'Ines',
    shape: 'cup',
    space: 39,
    count: 3,
    message: 'Your three small cups are in Thursday’s glaze firing. Collect them from Saturday, 10:00.',
  },
  {
    id: 'teapot',
    name: 'Teapot',
    owner: 'Priya',
    shape: 'teapot',
    space: 24,
    message: 'Your teapot is in Thursday’s glaze firing. Collect it from Saturday, 10:00.',
  },
]

const MUG_JOURNEY: TimelineItemData[] = [
  { id: 'logged', time: 'Monday, 18:20', title: 'Logged at the rack', description: 'Three mugs, stoneware, clear glaze', status: 'done' },
  { id: 'bisque', time: 'Tuesday, 21:00', title: 'Bisque fired', description: 'Message sent: ready to glaze', status: 'done' },
  { id: 'glaze', time: 'Thursday, 21:00', title: 'In the glaze firing', description: 'Middle shelf, large kiln', status: 'current' },
  { id: 'collect', time: 'Saturday, from 10:00', title: 'Ready to collect', description: 'Shelf B, by the sink', status: 'upcoming' },
]

interface Firing {
  name: string
  full: number
}

const FIRINGS_ASKED_FOR: Firing[] = [
  { name: 'Monday, bisque', full: 52 },
  { name: 'Wednesday, bisque', full: 41 },
  { name: 'Thursday, glaze', full: 59 },
  { name: 'Friday, glaze', full: 34 },
]
const FIRINGS_PLANNED: Firing[] = [
  { name: 'Tuesday, bisque', full: 93 },
  { name: 'Thursday, glaze', full: 93 },
]
const KWH_PER_FIRING = 62
const PENCE_PER_KWH = 27

const PENCE_PER_SHELF = 800
const INES_FIRINGS = [
  { piece: 'Three mugs', firing: 'Bisque', space: 48 },
  { piece: 'Three mugs', firing: 'Glaze', space: 48 },
  { piece: 'Three small cups', firing: 'Bisque', space: 39 },
  { piece: 'Three small cups', firing: 'Glaze', space: 39 },
]

const STEPS = [
  {
    title: 'Enter your kilns',
    body: 'Give each kiln its shelves, their width and the height between them. You do this once.',
  },
  {
    title: 'Members log their pieces',
    body: 'A printed code by the rack opens a short form on any phone: size, clay, glaze. No app and no account.',
  },
  {
    title: 'Load, fire, tick off',
    body: 'Load by the shelf plan and start the kiln as you do today. Tick the firing off and every maker gets a message.',
  },
]

const QUESTIONS = [
  {
    id: 'control',
    question: 'Does Kilnday switch the kiln on or off?',
    answer: 'No. It plans the load and keeps the record. You start the kiln on its own controller, as you do today.',
  },
  {
    id: 'phones',
    question: 'What about members without a smartphone?',
    answer: 'Anyone in the studio can log a piece for them on a shared tablet or computer. Their messages arrive as plain texts.',
  },
  {
    id: 'kilns',
    question: 'Which kilns does it work with?',
    answer: 'Any kiln with shelves: top loaders, front loaders and test kilns, electric or gas. You enter the sizes, and nothing is connected to the kiln.',
  },
  {
    id: 'export',
    question: 'Can we take our records with us?',
    answer: 'Yes, on both plans. Pieces, firings and bills each download as one spreadsheet file.',
  },
  {
    id: 'stop',
    question: 'What happens if we stop paying for Studio?',
    answer: 'You move to the One kiln plan when the paid time ends. Your records stay, and you choose the kiln that keeps its plan.',
  },
]

const FOOTER_COLUMNS = [
  { title: 'Product', links: NAV_LINKS },
  { title: 'Contact', links: [{ label: CONTACT, href: `mailto:${CONTACT}` }] },
  // Point these at your own pages.
  { title: 'Legal', links: [{ label: 'Privacy', href: '#privacy' }, { label: 'Terms', href: '#terms' }] },
]

/* ------------------------------------------------------------------ */
/*  Sums                                                               */
/* ------------------------------------------------------------------ */

function total(values: number[]) {
  return values.reduce((sum, value) => sum + value, 0)
}

function spaceOf(shelf: Piece[]) {
  return total(shelf.map((piece) => piece.space))
}

function pounds(pence: number) {
  return `£${(pence / 100).toFixed(2)}`
}

function shelfFee(space: number) {
  return Math.round((PENCE_PER_SHELF * space) / FULL_SHELF)
}

/** Each piece goes on the fullest shelf that still takes it, which keeps the widest gap for the next one. */
function loadKiln(added: Piece[]) {
  const shelves = IN_KILN.map((shelf) => [...shelf])
  for (const piece of added) {
    const [fullest] = shelves
      .filter((shelf) => spaceOf(shelf) + piece.space <= FULL_SHELF)
      .sort((a, b) => spaceOf(b) - spaceOf(a))
    fullest?.push(piece)
  }
  return shelves
}

/* ------------------------------------------------------------------ */
/*  The product, drawn                                                 */
/* ------------------------------------------------------------------ */

const POT_HEIGHT: Record<Shape, number> = { plate: 6, bowl: 17, mug: 16, cup: 13, vase: 28, teapot: 20 }

/** One pot from the side, standing on y = 0. It takes the colour of the text around it. */
function Pot({ shape, width: w }: { shape: Shape; width: number }) {
  const h = POT_HEIGHT[shape]
  switch (shape) {
    case 'plate':
    case 'bowl':
      return (
        <path
          fill="currentColor"
          d={`M0 ${-h}H${w}C${w} ${-h * 0.4} ${w * 0.76} -2 ${w * 0.68} -2V0H${w * 0.32}V-2C${w * 0.24} -2 0 ${-h * 0.4} 0 ${-h}Z`}
        />
      )
    case 'mug':
      return (
        <>
          <path fill="currentColor" d={`M0 ${-h}H${w * 0.7}V-2Q${w * 0.7} 0 ${w * 0.7 - 2} 0H2Q0 0 0 -2Z`} />
          <path
            fill="none"
            stroke="currentColor"
            strokeWidth={1.8}
            d={`M${w * 0.7} ${-h * 0.78}C${w * 1.02} ${-h * 0.84} ${w * 1.02} ${-h * 0.2} ${w * 0.7} ${-h * 0.26}`}
          />
        </>
      )
    case 'cup':
      return <path fill="currentColor" d={`M${w * 0.06} ${-h}H${w * 0.94}L${w * 0.8} 0H${w * 0.2}Z`} />
    case 'vase':
      return (
        <path
          fill="currentColor"
          d={`M${w * 0.3} ${-h}H${w * 0.7}C${w * 0.58} ${-h * 0.74} ${w} ${-h * 0.62} ${w} ${-h * 0.34}C${w} ${-h * 0.12} ${w * 0.8} 0 ${w * 0.72} 0H${w * 0.28}C${w * 0.2} 0 0 ${-h * 0.12} 0 ${-h * 0.34}C0 ${-h * 0.62} ${w * 0.42} ${-h * 0.74} ${w * 0.3} ${-h}Z`}
        />
      )
    case 'teapot':
      return (
        <>
          <ellipse fill="currentColor" cx={w * 0.5} cy={-h * 0.42} rx={w * 0.3} ry={h * 0.42} />
          <circle fill="currentColor" cx={w * 0.5} cy={-h * 0.92} r={h * 0.08} />
          <path
            fill="none"
            stroke="currentColor"
            strokeWidth={2}
            strokeLinecap="round"
            d={`M${w * 0.74} ${-h * 0.3}Q${w * 0.88} ${-h * 0.36} ${w * 0.95} ${-h * 0.76}M${w * 0.25} ${-h * 0.68}C${w * 0.02} ${-h * 0.8} ${w * 0.02} ${-h * 0.12} ${w * 0.25} ${-h * 0.2}`}
          />
        </>
      )
  }
}

/** The pots of one piece, side by side in its space. */
function PieceDrawing({ piece }: { piece: Piece }) {
  const count = piece.count ?? 1
  const width = piece.space / count
  return Array.from({ length: count }, (_, index) => (
    <g key={index} transform={`translate(${index * width} 0)`}>
      <Pot shape={piece.shape} width={width} />
    </g>
  ))
}

const SHELF_LEFT = 16
const SHELF_GAP = 36
const CHAMBER_TOP = 16

function describeLoad(shelves: Piece[][]) {
  const names = ['Top', 'Middle', 'Bottom']
  return shelves
    .map((shelf, index) => `${names[index]} shelf: ${shelf.map((piece) => `${piece.owner}, ${piece.name.toLowerCase()}`).join('; ')}.`)
    .join(' ')
}

function KilnDrawing({ shelves, ready }: { shelves: Piece[][]; ready: boolean }) {
  const chamberHeight = SHELF_GAP * shelves.length + 2
  const coil = ready ? 'stroke-warning' : 'stroke-border'
  return (
    <svg viewBox="0 0 132 134" role="img" aria-label={`The open kiln. ${describeLoad(shelves)}`} className="mx-auto block w-full max-w-sm">
      <path className="fill-muted-foreground" d="M16 129h12v5H16zM104 129h12v5h-12z" />
      <rect className="fill-muted-foreground" x="56" y="1" width="20" height="4" rx="1" />
      <rect className="fill-muted stroke-border" x="1" y="4" width="130" height="9" rx="3" />
      <rect className="fill-muted stroke-border" x="4" y="12" width="124" height="118" rx="4" />
      <rect className="fill-background" x="12" y={CHAMBER_TOP} width="108" height={chamberHeight} rx="1" />
      {shelves.map((shelf, index) => {
        const floor = CHAMBER_TOP + SHELF_GAP * (index + 1)
        // Pieces must not touch while the glaze melts, so the free room is shared out between them.
        const gap = (FULL_SHELF - spaceOf(shelf)) / (shelf.length + 1)
        return (
          <g key={index}>
            <path
              className={`${coil} transition-colors duration-500 motion-reduce:transition-none`}
              strokeWidth="1.6"
              strokeDasharray="1.6 2.4"
              d={`M8 ${floor - 28}v22M124 ${floor - 28}v22`}
            />
            <rect className="fill-muted-foreground" x="12" y={floor} width="108" height="2" />
            {shelf.map((piece, position) => {
              const before = spaceOf(shelf.slice(0, position))
              return (
                <g
                  key={piece.id}
                  className={`${OWNER_COLOR[piece.owner]} transition-[transform,opacity] duration-300 ease-out motion-reduce:transition-none starting:opacity-0`}
                  style={{ transform: `translate(${SHELF_LEFT + before + gap * (position + 1)}px, ${floor}px)` }}
                >
                  <PieceDrawing piece={piece} />
                </g>
              )
            })}
          </g>
        )
      })}
    </svg>
  )
}

function RackRow({ piece, detail, children }: { piece: Piece; detail: string; children: React.ReactNode }) {
  // Every row has the same scale, so a bowl looks wider than a teapot here too.
  const [boxWidth, boxHeight] = [44, 30]
  return (
    <li className="flex items-center gap-3 py-3">
      <svg
        viewBox={`0 ${-boxHeight + 1} ${boxWidth} ${boxHeight}`}
        aria-hidden="true"
        className={`h-9 w-14 shrink-0 ${OWNER_COLOR[piece.owner]}`}
      >
        <g transform={`translate(${(boxWidth - piece.space) / 2} 0)`}>
          <PieceDrawing piece={piece} />
        </g>
      </svg>
      <div className="min-w-0 flex-1">
        <p className="text-sm font-medium leading-normal">{piece.name}</p>
        <p className="text-sm leading-normal text-muted-foreground">{detail}</p>
      </div>
      {children}
    </li>
  )
}

/** The product itself, working. It holds no server data, so a visitor can use it before signing up. */
function FiringPlanDemo() {
  const [added, setAdded] = React.useState<string[]>([])
  const pieces = added.flatMap((id) => ON_THE_RACK.filter((piece) => piece.id === id))
  const shelves = loadKiln(pieces)
  const percent = Math.round((total(shelves.map(spaceOf)) / (FULL_SHELF * shelves.length)) * 100)
  const ready = percent >= READY_AT
  const latest = pieces.at(-1)

  const toggle = (id: string) =>
    setAdded((current) => (current.includes(id) ? current.filter((other) => other !== id) : [...current, id]))

  return (
    <section
      aria-labelledby="demo-title"
      className="grid grid-cols-[minmax(0,1fr)] overflow-hidden rounded-lg border border-border bg-card text-card-foreground shadow-lg lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]"
    >
      <div className="flex items-center border-b border-border bg-surface-subtle p-5 sm:p-8 lg:border-b-0 lg:border-e">
        <KilnDrawing shelves={shelves} ready={ready} />
      </div>

      <div className="flex flex-col gap-6 p-5 sm:p-8">
        <div>
          <p className="text-sm text-muted-foreground">Wren Street Pottery, large kiln</p>
          <div className="mt-1 flex flex-wrap items-center justify-between gap-2">
            <h2 id="demo-title" className="font-heading text-xl font-semibold">
              Thursday’s glaze firing
            </h2>
            <Badge variant={ready ? 'success' : 'secondary'}>{ready ? 'Ready to fire' : 'Filling up'}</Badge>
          </div>
          <div className="mb-2 mt-5 flex items-baseline justify-between gap-4 text-sm text-muted-foreground">
            <p>
              <span className="text-2xl font-semibold tabular-nums text-foreground">{percent}%</span> full
            </p>
            <p>Worth firing from {READY_AT}%</p>
          </div>
          <ProgressBar value={percent} aria-label="How full the kiln is" />
        </div>

        <div>
          <h3 className="text-sm font-semibold">Waiting on the rack</h3>
          <p className="text-sm text-muted-foreground">Put a piece in. Kilnday finds its shelf.</p>
          <ul className="mt-2 divide-y divide-border border-y border-border">
            {ON_THE_RACK.map((piece) => {
              const isIn = added.includes(piece.id)
              const action = isIn ? 'Take out' : 'Put in'
              return (
                <RackRow key={piece.id} piece={piece} detail={`${piece.owner}, ${piece.space}% of a shelf`}>
                  <Button
                    size="sm"
                    variant={isIn ? 'ghost' : 'outline'}
                    touchTarget
                    aria-label={`${action}: ${piece.name}`}
                    onClick={() => toggle(piece.id)}
                  >
                    {action}
                  </Button>
                </RackRow>
              )
            })}
            <RackRow
              piece={{ id: 'floor-vase', name: 'Floor vase', owner: 'Tomas', shape: 'vase', space: 22 }}
              detail="Tomas, too tall for this kiln"
            >
              <span className="text-sm text-muted-foreground">Moved to Saturday</span>
            </RackRow>
          </ul>
        </div>

        <div aria-live="polite" className="min-h-24 rounded-md border border-border bg-muted p-4 text-sm">
          <p className="font-medium">{latest ? `Message to ${latest.owner}` : 'Nobody has to ask'}</p>
          <p className="mt-1 text-muted-foreground">
            {latest ? latest.message : 'When a piece goes in, its maker gets a message with the day to collect it.'}
          </p>
        </div>
      </div>
    </section>
  )
}

/* ------------------------------------------------------------------ */
/*  The main action                                                    */
/* ------------------------------------------------------------------ */

type FormPlace = 'top' | 'end'
type StartStatus = 'idle' | 'invalid' | 'sending' | 'failed' | 'sent'

const LOOKS_LIKE_EMAIL = /^\S+@\S+\.\S+$/

const START_PROBLEM: Partial<Record<StartStatus, string>> = {
  invalid: 'Enter an email address, such as you@studio.example.',
  failed: 'Your studio was not created, because our server did not answer. Your email is still here. Try again.',
}

interface StartFormProps {
  place: FormPlace
  status: StartStatus
  email: string
  note: string
  /** Set to what a visitor should land on: the field, or the confirmation after it. */
  targetRef: { current: HTMLElement | null }
  onEmailChange: (email: string) => void
  onSubmit: () => void
  onReset: () => void
}

function StartForm({ place, status, email, note, targetRef, onEmailChange, onSubmit, onReset }: StartFormProps) {
  const usedHere = React.useRef(false)
  const messageId = `start-${place}-message`
  const problem = START_PROBLEM[status]

  // The answer replaces what had the focus, so the focus moves to what is there now.
  React.useEffect(() => {
    if (!usedHere.current || status === 'sending') return
    usedHere.current = false
    targetRef.current?.focus()
  }, [status, targetRef])

  if (status === 'sent') {
    return (
      <div
        ref={(node) => {
          targetRef.current = node
        }}
        tabIndex={-1}
        className="max-w-lg scroll-mt-24 rounded-lg border border-border bg-card p-5 text-card-foreground"
      >
        <p className="font-semibold">Check your email</p>
        <p className="mt-1 text-sm text-muted-foreground">
          We sent a link to <span className="break-all font-medium text-foreground">{email}</span>. It opens your studio and
          works for one hour.
        </p>
        <Button
          variant="outline"
          size="sm"
          touchTarget
          className="mt-4"
          onClick={() => {
            usedHere.current = true
            onReset()
          }}
        >
          Use another email
        </Button>
      </div>
    )
  }

  return (
    <form
      noValidate
      aria-label={place === 'top' ? 'Start with Kilnday' : 'Start with Kilnday, end of page'}
      className="max-w-lg"
      onSubmit={(event) => {
        event.preventDefault()
        usedHere.current = true
        onSubmit()
      }}
    >
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end">
        <Field label="Email" className="min-w-0 sm:flex-1">
          {(control) => (
            <Input
              {...control}
              ref={(node) => {
                targetRef.current = node
              }}
              type="email"
              name="email"
              autoComplete="email"
              placeholder="you@studio.example"
              size="lg"
              leadingIcon={<MailIcon />}
              className="scroll-mt-24"
              value={email}
              onChange={(event) => onEmailChange(event.target.value)}
              validationState={status === 'invalid' ? 'invalid' : undefined}
              aria-describedby={messageId}
            />
          )}
        </Field>
        <Button type="submit" size="lg" loading={status === 'sending'}>
          {status === 'failed' ? 'Try again' : MAIN_ACTION}
        </Button>
      </div>
      <p
        id={messageId}
        role={problem ? 'alert' : undefined}
        className={`mt-2 text-sm ${problem ? 'text-destructive-text' : 'text-muted-foreground'}`}
      >
        {problem ?? note}
      </p>
    </form>
  )
}

function MailIcon() {
  return (
    <svg viewBox="0 0 16 16" width="16" height="16" fill="none" stroke="currentColor" strokeWidth="1.4" aria-hidden="true">
      <rect x="1.7" y="3" width="12.6" height="10" rx="1.5" />
      <path d="m2.2 4.2 5.8 4.6 5.8-4.6" />
    </svg>
  )
}

/* ------------------------------------------------------------------ */
/*  Proof                                                              */
/* ------------------------------------------------------------------ */

function FiringBars({ title, firings }: { title: string; firings: Firing[] }) {
  return (
    <div>
      <p className="text-sm font-medium">{title}</p>
      <ul className="mt-3 space-y-3">
        {firings.map((firing) => (
          <li key={firing.name}>
            <div className="mb-1 flex justify-between text-sm">
              <span className="text-muted-foreground">{firing.name}</span>
              <span className="tabular-nums">{firing.full}%</span>
            </div>
            <ProgressBar value={firing.full} aria-label={`${firing.name}, how full`} />
          </li>
        ))}
      </ul>
    </div>
  )
}

function FullerFirings() {
  const saved = FIRINGS_ASKED_FOR.length - FIRINGS_PLANNED.length
  return (
    <div>
      <div className="grid gap-8 sm:grid-cols-2">
        <FiringBars title={`As members asked: ${FIRINGS_ASKED_FOR.length} firings`} firings={FIRINGS_ASKED_FOR} />
        <FiringBars title={`As Kilnday plans it: ${FIRINGS_PLANNED.length} firings`} firings={FIRINGS_PLANNED} />
      </div>
      <p className="mt-6 border-t border-border-subtle pt-4 text-sm text-muted-foreground">
        The same pots. {saved} firings fewer, at {KWH_PER_FIRING} kWh each and {PENCE_PER_KWH}p per kWh:{' '}
        <strong className="font-semibold text-foreground">
          {pounds(saved * KWH_PER_FIRING * PENCE_PER_KWH)} saved that week
        </strong>
        .
      </p>
    </div>
  )
}

function MemberBill() {
  return (
    <Table>
      <TableCaption className="text-start">
        A full shelf costs {pounds(PENCE_PER_SHELF)} at this studio. You set the price.
      </TableCaption>
      <TableHeader>
        <TableRow>
          <TableHead>Ines, this month</TableHead>
          <TableHead align="end">Shelf</TableHead>
          <TableHead align="end">Fee</TableHead>
        </TableRow>
      </TableHeader>
      <TableBody>
        {INES_FIRINGS.map((line) => (
          <TableRow key={`${line.piece} ${line.firing}`}>
            <TableCell>
              {line.piece}, {line.firing.toLowerCase()}
            </TableCell>
            <TableCell align="end" numeric>
              {line.space}%
            </TableCell>
            <TableCell align="end" numeric>
              {pounds(shelfFee(line.space))}
            </TableCell>
          </TableRow>
        ))}
        <TableRow className="font-semibold">
          <TableHead scope="row" className="border-b-0 bg-transparent text-sm font-semibold text-foreground">
            To pay
          </TableHead>
          <TableCell />
          <TableCell align="end" numeric>
            {pounds(total(INES_FIRINGS.map((line) => shelfFee(line.space))))}
          </TableCell>
        </TableRow>
      </TableBody>
    </Table>
  )
}

const REASONS = [
  {
    title: 'Members stop asking when',
    body: 'Every piece has a page that shows its stage and the day to collect it. Its maker gets a message when it goes in and another when it is out.',
    proof: <Timeline aria-label="Where Ines’s three mugs are" items={MUG_JOURNEY} />,
  },
  {
    title: 'Kilns go in full',
    body: 'When two half-empty firings can share a day, Kilnday joins them and tells the members whose day moves. You can say no.',
    proof: <FullerFirings />,
  },
  {
    title: 'Fees add themselves up',
    body: 'Each piece is charged for the shelf it used. Members see every line, so nobody argues about the total at the end of the month.',
    proof: <MemberBill />,
  },
]

/* ------------------------------------------------------------------ */
/*  The page                                                           */
/* ------------------------------------------------------------------ */

const CONTENT = 'mx-auto w-full max-w-6xl px-4 sm:px-6'
/** The words stand on the left and what they talk about on the right. */
const SPLIT = 'grid grid-cols-[minmax(0,1fr)] gap-8 lg:grid-cols-[minmax(0,4fr)_minmax(0,7fr)] lg:gap-16'
/** A large headline with the form beside it, on one baseline. */
const OPENING = 'grid grid-cols-[minmax(0,1fr)] gap-6 lg:grid-cols-[minmax(0,7fr)_minmax(0,5fr)] lg:items-end lg:gap-16'

function Wordmark() {
  return (
    <a href="#top" className="inline-flex min-h-11 items-center gap-2 font-heading text-lg font-semibold tracking-tight">
      <svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true" className="text-primary-text">
        <path fill="currentColor" d="M5 21V11a7 7 0 0 1 14 0v10h-4v-7a3 3 0 0 0-6 0v7z" />
      </svg>
      {PRODUCT}
    </a>
  )
}

export interface LandingPageProps {
  /** `error` shows the page after a sign-up that did not go through. */
  state?: 'ready' | 'error'
  /** Creates the studio and sends the link. Reject to show the error. */
  onStart?: (email: string, plan: Plan) => Promise<void>
}

export default function LandingPage({ state = 'ready', ...props }: LandingPageProps) {
  // The state is only where the page starts, so a new one starts the page again.
  return <Page key={state} state={state} {...props} />
}

function Page({ state, onStart = async () => {} }: LandingPageProps) {
  const [email, setEmail] = React.useState(state === 'error' ? 'studio@wrenstreet.example' : '')
  const [plan, setPlan] = React.useState<Plan>('one-kiln')
  const [billing, setBilling] = React.useState<Billing>('monthly')
  const [place, setPlace] = React.useState<FormPlace>('top')
  const [status, setStatus] = React.useState<StartStatus>(state === 'error' ? 'failed' : 'idle')
  const topTarget = React.useRef<HTMLElement | null>(null)
  const endTarget = React.useRef<HTMLElement | null>(null)

  const start = async (from: FormPlace) => {
    if (status === 'sending') return
    setPlace(from)
    if (!LOOKS_LIKE_EMAIL.test(email.trim())) {
      setStatus('invalid')
      return
    }
    setStatus('sending')
    try {
      await onStart(email.trim(), plan)
      setStatus('sent')
    } catch {
      setStatus('failed')
    }
  }

  const goToStart = (chosen: Plan) => {
    setPlan(chosen)
    topTarget.current?.focus()
  }

  const studioPrice = STUDIO_PRICE[billing]
  const note =
    plan === 'one-kiln'
      ? 'Free for one kiln. No card needed.'
      : `Studio plan: 30 days free, then ${studioPrice.price} ${studioPrice.period}. No card needed.`

  const formProps = (from: FormPlace) => ({
    place: from,
    // Both forms confirm, but a problem is said only where the visitor is.
    status: status === 'sent' || place === from ? status : ('idle' as const),
    email,
    note,
    onEmailChange: (next: string) => {
      setEmail(next)
      setStatus('idle')
    },
    onSubmit: () => void start(from),
    onReset: () => setStatus('idle'),
  })

  return (
    <div
      id="top"
      className="min-h-dvh bg-background text-foreground [--rfr-footer-padding-x:1rem] [--rfr-footer-width:72rem] [--rfr-navbar-padding-x:1rem] [--rfr-navbar-width:72rem] sm:[--rfr-footer-padding-x:1.5rem] sm:[--rfr-navbar-padding-x:1.5rem]"
    >
      <Navbar
        variant="solid"
        logo={<Wordmark />}
        links={NAV_LINKS}
        // The page is in the order of the links, and the footer has them too.
        hideMenu
        actions={
          <>
            <Button asChild variant="ghost" touchTarget className="px-3">
              <a href="#sign-in">Sign in</a>
            </Button>
            {/* Outlined: the filled button of this first screen is the one in the form. */}
            <Button variant="outline" touchTarget className="px-3" onClick={() => goToStart('one-kiln')}>
              {MAIN_ACTION}
            </Button>
          </>
        }
      />

      <main>
        <div className={`${CONTENT} pb-16 pt-10 lg:pb-24 lg:pt-16`}>
          <div className={OPENING}>
            <SectionHead
              as="h1"
              align="left"
              title="The firing plan for shared pottery studios"
              className="[--rfr-section-head-title-font-size-wide:3.75rem] [--rfr-section-head-title-font-size:2.5rem] [--rfr-section-head-title-line-height:1.06]"
            />
            <div>
              <p className="mb-6 max-w-lg text-lg leading-normal text-muted-foreground">
                Members log their pots. {PRODUCT} works out the shelf and the day, and tells each maker when to collect.
              </p>
              <StartForm {...formProps('top')} targetRef={topTarget} />
            </div>
          </div>
          <div className="mt-10 lg:mt-14">
            <FiringPlanDemo />
          </div>
        </div>

        <section className={`${CONTENT} pb-16 lg:pb-24`}>
          <SectionHead align="left" title="What changes in the studio" />
          <div className="mt-8 divide-y divide-border border-t border-border lg:mt-12">
            {REASONS.map((reason) => (
              <article key={reason.title} className={`${SPLIT} py-10 last:pb-0 lg:py-14 lg:last:pb-0`}>
                <div>
                  <h3 className="font-heading text-xl font-semibold">{reason.title}</h3>
                  <p className="mt-2 max-w-prose text-muted-foreground">{reason.body}</p>
                </div>
                {reason.proof}
              </article>
            ))}
          </div>
        </section>

        <section id="how" className="scroll-mt-14 border-y border-border bg-surface-subtle">
          <div className={`${CONTENT} py-16 lg:py-24`}>
            <SectionHead align="left" title="How it works" lede="Three steps, and the first one you do only once." />
            <NumberedSteps items={STEPS} columns={3} className="mt-8 [--rfr-numbered-steps-min-width:16rem] lg:mt-12" />
          </div>
        </section>

        <section id="price" className={`${CONTENT} scroll-mt-14 py-16 lg:py-24`}>
          <div className={SPLIT}>
            <div>
              <SectionHead align="left" title="One price for the whole studio" lede="Members never pay for Kilnday." />
              <SegmentedControl
                aria-label="How to pay for Studio"
                className="mt-6 [--rfr-segmented-control-item-height:2.75rem] sm:[--rfr-segmented-control-item-height:2rem]"
                value={billing}
                onValueChange={(next) => setBilling(next as Billing)}
              >
                <SegmentedControlItem value="monthly">Monthly</SegmentedControlItem>
                <SegmentedControlItem value="yearly">Yearly, two months free</SegmentedControlItem>
              </SegmentedControl>
            </div>
            <div>
              <div className="grid gap-5 [--rfr-button-height:2.75rem] sm:grid-cols-2">
                <PricingCard
                  name="One kiln"
                  price="£0"
                  period="for good"
                  description="For a studio with a single kiln."
                  features={['1 kiln', 'Up to 25 members', 'Shelf plans and messages', 'Records as a spreadsheet']}
                  cta={MAIN_ACTION}
                  onCtaClick={() => goToStart('one-kiln')}
                />
                <PricingCard
                  name="Studio"
                  price={studioPrice.price}
                  period={studioPrice.period}
                  description={studioPrice.note}
                  features={['Up to 5 kilns', 'Any number of members', 'Everything in One kiln', 'Fees and monthly bills']}
                  cta="Try Studio for 30 days"
                  ctaVariant="outline"
                  onCtaClick={() => goToStart('studio')}
                />
              </div>
              <p className="mt-5 text-sm text-muted-foreground">
                More than 5 kilns, or a school? Write to{' '}
                <a className="font-medium text-primary-text underline underline-offset-4" href={`mailto:${CONTACT}`}>
                  {CONTACT}
                </a>
                .
              </p>
            </div>
          </div>
        </section>

        <section id="questions" className="scroll-mt-14 border-t border-border">
          <div className={`${CONTENT} ${SPLIT} py-16 lg:py-24`}>
            <SectionHead align="left" title="Questions studios ask" lede={`Yours is not here? Write to ${CONTACT}.`} />
            <Accordion type="single" collapsible defaultValue={QUESTIONS[0].id}>
              {QUESTIONS.map((item) => (
                <AccordionItem key={item.id} value={item.id}>
                  <AccordionTrigger>{item.question}</AccordionTrigger>
                  <AccordionContent className="max-w-xl">{item.answer}</AccordionContent>
                </AccordionItem>
              ))}
            </Accordion>
          </div>
        </section>

        <section className="border-t border-border bg-surface-subtle">
          <div className={`${CONTENT} ${OPENING} py-16 lg:py-24`}>
            <SectionHead align="left" title="Plan your next firing before the kiln is cold" />
            <StartForm {...formProps('end')} targetRef={endTarget} />
          </div>
        </section>
      </main>

      <Footer columns={FOOTER_COLUMNS} copyright={`© ${PRODUCT}`} />
    </div>
  )
}
