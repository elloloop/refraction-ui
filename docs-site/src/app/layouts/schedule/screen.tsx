'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Badge,
  Button,
  Calendar,
  Checkbox,
  DatePicker,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  EmptyState,
  EventCalendar,
  Field,
  IconButton,
  Input,
  NativeSelect,
  PageHeader,
  Popover,
  PopoverContent,
  PopoverTrigger,
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  Skeleton,
  Snackbar,
  StatusBadge,
  TimePicker,
  addEventCalendarDays,
  createEventCalendar,
  formatEventCalendarDateTime,
  parseEventCalendarDateTime,
  type EventCalendarColor,
  type EventCalendarCreateRange,
  type EventCalendarDate,
  type EventCalendarDateTime,
  type EventCalendarEvent,
  type EventCalendarView,
} from '@refraction-ui/react'

type ScreenState = 'ready' | 'loading' | 'empty' | 'error'

// ---------------------------------------------------------------------------
// Sample data. Replace it with what your server sends.
// ---------------------------------------------------------------------------

/** The moment the sample is looked at. In your app: `Date.now()`, renewed every minute. */
const NOW = Date.parse('2026-10-14T14:40:00Z')
const WEEK_STARTS_ON = 1
const SLOT_MINUTES = 30
const DAY_MINUTES = 24 * 60

/** In your app the first choice is the reader's own zone: `Intl.DateTimeFormat().resolvedOptions().timeZone`. */
const ZONES = [
  { id: 'America/New_York', name: 'New York' },
  { id: 'Europe/London', name: 'London' },
  { id: 'Asia/Kolkata', name: 'Kolkata' },
  { id: 'Asia/Tokyo', name: 'Tokyo' },
]

interface CalendarSource {
  id: string
  name: string
  color: EventCalendarColor
  /** The same colour for the small square beside the name. */
  swatch: string
  /** Somebody else's calendar that shares when they are busy and nothing more. */
  busyOnly?: boolean
}

const CALENDARS: CalendarSource[] = [
  { id: 'mine', name: 'My calendar', color: 'primary', swatch: 'bg-primary' },
  { id: 'team', name: 'Product team', color: 'info', swatch: 'bg-info' },
  { id: 'customers', name: 'Customer calls', color: 'success', swatch: 'bg-success' },
  { id: 'away', name: 'Time away', color: 'warning', swatch: 'bg-warning' },
  { id: 'leah', name: 'Leah Osei', color: 'muted', swatch: 'bg-muted-foreground', busyOnly: true },
]

type Reply = 'Going' | 'Maybe' | 'Not going' | 'No reply yet'

interface Entry {
  id: string
  title: string
  calendar: string
  /** Timed: two instants. All day: two dates, the second being the day after the last. */
  start: string
  end: string
  allDay?: boolean
  place?: string
  guests?: { name: string; reply: Reply }[]
  notes?: string
}

const STAND_UPS: Entry[] = [
  '2026-10-02', '2026-10-05', '2026-10-07', '2026-10-09', '2026-10-12', '2026-10-14', '2026-10-16',
  '2026-10-19', '2026-10-21', '2026-10-23', '2026-10-26', '2026-10-28', '2026-10-30',
].map((day) => ({
  id: `stand-up-${day}`,
  title: 'Team stand-up',
  calendar: 'team',
  start: `${day}T13:00:00Z`,
  end: `${day}T13:30:00Z`,
  place: 'Video call',
}))

const ENTRIES: Entry[] = [
  ...STAND_UPS,
  { id: 'kick-off', title: 'Quarter kick-off', calendar: 'team', start: '2026-10-01T14:00:00Z', end: '2026-10-01T16:00:00Z', place: 'Large meeting room' },
  { id: 'budget', title: 'Budget check', calendar: 'mine', start: '2026-10-08T18:00:00Z', end: '2026-10-08T18:45:00Z' },
  { id: 'launch-week', title: 'Launch week', calendar: 'team', start: '2026-10-12', end: '2026-10-17', allDay: true, notes: 'Release 4.2 goes out on Friday. Keep Thursday afternoon free for the rehearsal.' },
  { id: 'roadmap', title: 'Roadmap review', calendar: 'team', start: '2026-10-12T14:00:00Z', end: '2026-10-12T15:30:00Z', place: 'Large meeting room' },
  { id: 'harbour', title: 'Call with Harbour Books', calendar: 'customers', start: '2026-10-12T18:00:00Z', end: '2026-10-12T19:00:00Z', place: 'Video call' },
  { id: 'interview', title: 'Interview: support lead', calendar: 'mine', start: '2026-10-13T15:00:00Z', end: '2026-10-13T16:00:00Z', place: 'Room 2' },
  { id: 'design', title: 'Design review', calendar: 'team', start: '2026-10-13T15:30:00Z', end: '2026-10-13T16:30:00Z', place: 'Room 4' },
  { id: 'leah-tuesday', title: 'Busy', calendar: 'leah', start: '2026-10-13T19:00:00Z', end: '2026-10-13T20:00:00Z' },
  {
    id: 'pricing',
    title: 'Pricing page review',
    calendar: 'team',
    start: '2026-10-14T14:00:00Z',
    end: '2026-10-14T15:30:00Z',
    place: 'Room 4',
    guests: [
      { name: 'Mina Park', reply: 'Going' },
      { name: 'Omar Haddad', reply: 'Going' },
      { name: 'Elena Rossi', reply: 'Maybe' },
      { name: 'Tom Becker', reply: 'No reply yet' },
    ],
    notes: 'Decide between the two layouts of the plan table. Read the test results before the meeting; they are pinned in the team channel.',
  },
  {
    id: 'juniper',
    title: 'Call with Juniper Bakery',
    calendar: 'customers',
    start: '2026-10-14T15:00:00Z',
    end: '2026-10-14T16:00:00Z',
    place: 'Video call',
    guests: [
      { name: 'Dana Whitfield', reply: 'Going' },
      { name: 'Omar Haddad', reply: 'Maybe' },
    ],
    notes: 'They want to add a second shop. Ask how many people need access.',
  },
  { id: 'leah-wednesday', title: 'Busy', calendar: 'leah', start: '2026-10-14T15:00:00Z', end: '2026-10-14T15:45:00Z' },
  { id: 'release-notes', title: 'Write the release notes', calendar: 'mine', start: '2026-10-14T18:00:00Z', end: '2026-10-14T19:30:00Z' },
  { id: 'omar', title: 'One-to-one with Omar', calendar: 'mine', start: '2026-10-14T20:30:00Z', end: '2026-10-14T21:00:00Z', place: 'Room 2' },
  { id: 'mina-away', title: 'Mina away', calendar: 'away', start: '2026-10-15', end: '2026-10-17', allDay: true },
  { id: 'rehearsal', title: 'Release rehearsal', calendar: 'team', start: '2026-10-15T17:00:00Z', end: '2026-10-15T18:30:00Z', place: 'Video call' },
  { id: 'release', title: 'Release 4.2', calendar: 'team', start: '2026-10-16T14:00:00Z', end: '2026-10-16T16:00:00Z' },
  { id: 'week-review', title: 'Look back at the week', calendar: 'mine', start: '2026-10-16T19:00:00Z', end: '2026-10-16T19:30:00Z' },
  { id: 'elena-away', title: 'Elena away', calendar: 'away', start: '2026-10-20', end: '2026-10-21', allDay: true },
  { id: 'lantern', title: 'Call with Lantern Travel', calendar: 'customers', start: '2026-10-22T15:00:00Z', end: '2026-10-22T15:45:00Z', place: 'Video call' },
  { id: 'research', title: 'Research read-out', calendar: 'team', start: '2026-10-27T17:00:00Z', end: '2026-10-27T18:00:00Z', place: 'Large meeting room' },
]

const calendarOf = (id: string) => CALENDARS.find((calendar) => calendar.id === id) ?? CALENDARS[0]

// ---------------------------------------------------------------------------
// Time zones: timed entries are stored as instants and shown on one zone's clock
// ---------------------------------------------------------------------------

const clocks = new Map<string, Intl.DateTimeFormat>()

/** What the clock on the wall says in `zone` at `instant`. */
function wallClock(instant: number, zone: string): EventCalendarDateTime {
  let clock = clocks.get(zone)
  if (!clock) {
    clock = new Intl.DateTimeFormat('en-US', {
      timeZone: zone, hourCycle: 'h23', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit',
    })
    clocks.set(zone, clock)
  }
  const part = Object.fromEntries(clock.formatToParts(instant).map(({ type, value }) => [type, value]))
  return parseEventCalendarDateTime(`${part.year}-${part.month}-${part.day}T${part.hour}:${part.minute}`)
}

/** The instant at which the clock in `zone` says `value`. The offset is read twice because it can change that day. */
function toInstant(value: EventCalendarDateTime, zone: string): string {
  const asUtc = (moment: EventCalendarDateTime) => Date.parse(`${formatEventCalendarDateTime(moment)}:00Z`)
  const offsetAt = (instant: number) => asUtc(wallClock(instant, zone)) - instant
  const wanted = asUtc(value)
  return new Date(wanted - offsetAt(wanted - offsetAt(wanted))).toISOString()
}

/** "New York (GMT-4)" */
function zoneLabel({ id, name }: { id: string; name: string }): string {
  const parts = new Intl.DateTimeFormat('en-US', { timeZone: id, timeZoneName: 'shortOffset' }).formatToParts(NOW)
  return `${name} (${parts.find((part) => part.type === 'timeZoneName')?.value})`
}

function toCalendarEvent(entry: Entry, zone: string): EventCalendarEvent {
  const moment = (value: string) => (entry.allDay ? { date: value, minutes: 0 } : wallClock(Date.parse(value), zone))
  const { color, name } = calendarOf(entry.calendar)
  return { id: entry.id, title: entry.title, start: moment(entry.start), end: moment(entry.end), allDay: entry.allDay, color, category: name }
}

/** A time of day; minutes past midnight run on into the next day. */
const at = (date: EventCalendarDate, minutes: number): EventCalendarDateTime =>
  minutes < DAY_MINUTES ? { date, minutes } : { date: addEventCalendarDays(date, 1), minutes: minutes - DAY_MINUTES }

const isOnDay = ({ start, end }: EventCalendarEvent, day: EventCalendarDate) =>
  start.date <= day && (day < end.date || (day === end.date && end.minutes > 0))

/** "Wednesday, October 14, 2026, 11:00 AM – 12:00 PM". An event of several days names them in its time. */
function whenText(event: EventCalendarEvent): string {
  const day = createEventCalendar({ view: 'day', date: event.start.date, now: event.start, events: [] })
  const { time } = day.describeEvent(event)
  return isOnDay(event, addEventCalendarDays(event.start.date, 1)) ? time : `${day.title}, ${time}`
}

/** 7 AM to 8 PM, and more when an event lies outside: the grid leaves out what does not fit its hours. */
function visibleHours(events: EventCalendarEvent[]) {
  const timed = events.filter((event) => !event.allDay)
  if (timed.some(({ start, end }) => start.date !== end.date)) return { dayStartHour: 0, dayEndHour: 24 }
  return {
    dayStartHour: Math.min(7, ...timed.map(({ start }) => Math.floor(start.minutes / 60))),
    dayEndHour: Math.max(20, ...timed.map(({ end }) => Math.ceil(end.minutes / 60))),
  }
}

/** The date fields take a `Date` at the local start of the day. */
const toDate = (day: EventCalendarDate) => {
  const [year, month, date] = day.split('-').map(Number)
  return new Date(year, month - 1, date)
}
const fromDate = (date: Date): EventCalendarDate =>
  [String(date.getFullYear()), String(date.getMonth() + 1).padStart(2, '0'), String(date.getDate()).padStart(2, '0')].join('-')

// ---------------------------------------------------------------------------
// Small pieces
// ---------------------------------------------------------------------------

const PHONE = '(max-width: 767px)'

function onPhoneChange(onChange: () => void) {
  const query = window.matchMedia?.(PHONE)
  query?.addEventListener('change', onChange)
  return () => query?.removeEventListener('change', onChange)
}

/** Whether the window is a phone's. The server answers no; the classes hide the wrong view until then. */
const useIsPhone = () =>
  React.useSyncExternalStore(onPhoneChange, () => window.matchMedia?.(PHONE).matches ?? false, () => false)

function Icon({ path }: { path: string }) {
  return (
    <svg viewBox="0 0 24 24" className="size-4 rtl:-scale-x-100" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={path} />
    </svg>
  )
}

const ICONS = {
  back: 'M15 18l-6-6 6-6',
  forward: 'M9 18l6-6-6-6',
  add: 'M12 5v14M5 12h14',
  calendars: 'M8 3v4M16 3v4M4 9h16M5 5h14a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z',
  close: 'M18 6L6 18M6 6l12 12',
  alert: 'M12 8v5M12 16.5v.01M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z',
}

const Swatch = ({ calendar }: { calendar: CalendarSource }) => (
  <span aria-hidden="true" className={`size-3 shrink-0 rounded-sm ${calendar.swatch}`} />
)

function Fact({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="grid gap-0.5 sm:grid-cols-[8rem_1fr]">
      <dt className="text-sm text-muted-foreground">{label}</dt>
      <dd className="text-sm">{children}</dd>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Side panel: a month to jump with, the calendars and the time zone
// ---------------------------------------------------------------------------

interface PanelProps {
  date: EventCalendarDate
  today: EventCalendarDate
  onDateChange: (date: EventCalendarDate) => void
  hidden: ReadonlySet<string>
  onToggle: (id: string) => void
  zone: string
  onZoneChange: (zone: string) => void
}

function Panel({ date, today, onDateChange, hidden, onToggle, zone, onZoneChange }: PanelProps) {
  // The small month follows the date, and can be leafed through without moving the calendar.
  const [month, setMonth] = React.useState(() => toDate(date))
  React.useEffect(() => setMonth(toDate(date)), [date])

  return (
    <div className="flex flex-col gap-6">
      <Calendar
        className="[--rfr-calendar-border-width:0px] [--rfr-calendar-day-size:1.875rem] [--rfr-calendar-padding:0px]"
        value={toDate(date)}
        onSelect={(next) => onDateChange(fromDate(next))}
        month={month}
        onMonthChange={setMonth}
        today={toDate(today)}
        weekStartsOn={WEEK_STARTS_ON}
        locale="en-US"
      />
      <fieldset className="flex flex-col gap-3">
        <legend className="mb-3 text-sm font-semibold">Calendars</legend>
        {CALENDARS.map((calendar) => (
          <Field
            key={calendar.id}
            layout="inline"
            label={
              <span className="flex items-center gap-2 font-normal">
                <Swatch calendar={calendar} />
                {calendar.name}{' '}
                {calendar.busyOnly && <span className="text-muted-foreground">(busy times)</span>}
              </span>
            }
          >
            <Checkbox checked={!hidden.has(calendar.id)} onCheckedChange={() => onToggle(calendar.id)} />
          </Field>
        ))}
      </fieldset>
      <Field label="Time zone">
        <NativeSelect value={zone} onChange={(event) => onZoneChange(event.target.value)}>
          {ZONES.map((option) => (
            <option key={option.id} value={option.id}>
              {zoneLabel(option)}
            </option>
          ))}
        </NativeSelect>
      </Field>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Event details: a popover beside the event, then a page
// ---------------------------------------------------------------------------

interface DetailsProps {
  entry: Entry
  event: EventCalendarEvent
  zoneName: string
}

function EventPopover({
  details,
  anchor,
  onClose,
  onOpenPage,
  onEdit,
}: {
  details: DetailsProps | null
  /** The pressed event. It stays the anchor while the grid scrolls under the popover. */
  anchor: React.RefObject<Element | null>
  onClose: () => void
  onOpenPage: () => void
  onEdit: () => void
}) {
  // The event is drawn by EventCalendar, so an invisible trigger lends the popover the event's place.
  const trigger = React.useCallback(
    (node: HTMLButtonElement | null) => {
      if (node) node.getBoundingClientRect = () => anchor.current?.getBoundingClientRect() ?? new DOMRect()
    },
    [anchor],
  )
  const focusEvent = () => anchor.current instanceof HTMLElement && anchor.current.focus({ preventScroll: true })
  const close = () => {
    focusEvent()
    onClose()
  }
  const calendar = details && calendarOf(details.entry.calendar)

  return (
    <Popover
      open={details !== null}
      onOpenChange={(open) => !open && close()}
      placement="right"
      returnFocus={false}
    >
      <PopoverTrigger ref={trigger} tabIndex={-1} aria-hidden="true" className="sr-only" />
      {details && calendar && (
        <PopoverContent aria-label={details.entry.title} className="w-80">
          <div className="flex items-start gap-3">
            <span className="mt-1.5">
              <Swatch calendar={calendar} />
            </span>
            <div className="min-w-0 flex-1">
              <p className="text-base font-semibold">{details.entry.title}</p>
              <p className="mt-1 text-sm text-muted-foreground">{whenText(details.event)}</p>
              {!details.entry.allDay && <p className="text-sm text-muted-foreground">{details.zoneName} time</p>}
            </div>
            <IconButton label="Close" showTooltip={false} size="sm" icon={<Icon path={ICONS.close} />} onClick={close} />
          </div>
          {calendar.busyOnly ? (
            <p className="mt-3 text-sm">{calendar.name} shares only the times when they are busy.</p>
          ) : (
            <>
              <div className="mt-3 space-y-1 text-sm">
                {details.entry.place && <p>{details.entry.place}</p>}
                {details.entry.guests && <p>{details.entry.guests.map((guest) => guest.name).join(', ')}</p>}
                <p className="text-muted-foreground">{calendar.name}</p>
              </div>
              <div className="mt-4 flex gap-2">
                <Button size="sm" onClick={onOpenPage}>
                  Open event
                </Button>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => {
                    // The dialog gives the focus back to where it was when it opened.
                    focusEvent()
                    onEdit()
                  }}
                >
                  Edit
                </Button>
              </div>
            </>
          )}
        </PopoverContent>
      )}
    </Popover>
  )
}

const REPLY_VARIANT = { Going: 'success', Maybe: 'caution', 'Not going': 'destructive', 'No reply yet': 'outline' } as const

const initials = (name: string) =>
  name
    .split(' ')
    .map((word) => word[0])
    .join('')

function EventPage({ entry, event, zoneName, onBack, onEdit, onDelete }: DetailsProps & { onBack: () => void; onEdit: () => void; onDelete: () => void }) {
  const calendar = calendarOf(entry.calendar)
  const back = React.useRef<HTMLButtonElement>(null)
  React.useEffect(() => back.current?.focus(), [])

  return (
    <div className="mx-auto w-full max-w-3xl px-4 py-4 md:px-6">
      <Button ref={back} variant="ghost" size="sm" className="-ms-3 mb-3 min-h-11" onClick={onBack}>
        <Icon path={ICONS.back} />
        Back to calendar
      </Button>
      <PageHeader
        title={entry.title}
        description={whenText(event)}
        actions={
          !calendar.busyOnly && (
            <>
              <Button variant="outline" onClick={onDelete}>
                Delete
              </Button>
              <Button onClick={onEdit}>Edit event</Button>
            </>
          )
        }
      />
      <dl className="mt-6 grid gap-4 border-t border-border pt-6">
        {!entry.allDay && <Fact label="Time zone">{zoneName}</Fact>}
        {entry.place && <Fact label="Place">{entry.place}</Fact>}
        <Fact label="Calendar">
          <span className="flex items-center gap-2">
            <Swatch calendar={calendar} />
            {calendar.name}
          </span>
        </Fact>
        {calendar.busyOnly && <Fact label="Details">{calendar.name} shares only the times when they are busy.</Fact>}
        {entry.notes && <Fact label="Notes">{entry.notes}</Fact>}
      </dl>
      {entry.guests && (
        <section className="mt-8">
          <h2 className="text-base font-semibold">Guests ({entry.guests.length})</h2>
          <ul className="mt-3 divide-y divide-border">
            {entry.guests.map((guest) => (
              <li key={guest.name} className="flex min-h-12 items-center gap-3 py-2">
                <Avatar size="sm" aria-hidden="true">
                  <AvatarFallback>{initials(guest.name)}</AvatarFallback>
                </Avatar>
                <span className="flex-1 text-sm">{guest.name}</span>
                <Badge variant={REPLY_VARIANT[guest.reply]}>{guest.reply}</Badge>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  )
}

// ---------------------------------------------------------------------------
// Agenda: the week as a list, for a phone
// ---------------------------------------------------------------------------

interface AgendaProps {
  model: ReturnType<typeof createEventCalendar>
  events: EventCalendarEvent[]
  entries: Entry[]
  now: EventCalendarDateTime
  isLoading: boolean
  onDateChange: (date: EventCalendarDate) => void
  onOpen: (id: string) => void
  onAdd: (date: EventCalendarDate) => void
  onCalendars: () => void
}

function Agenda({ model, events, entries, now, isLoading, onDateChange, onOpen, onAdd, onCalendars }: AgendaProps) {
  const list = React.useRef<HTMLOListElement>(null)
  const firstDay = model.days[0].date
  const scrollToDay = React.useCallback((day: EventCalendarDate) => {
    const section = list.current?.querySelector<HTMLElement>(`[data-day="${day}"]`)
    if (list.current) list.current.scrollTop = section?.offsetTop ?? 0
  }, [])
  // The week that holds today opens at today; any other week at its first day.
  React.useEffect(() => scrollToDay(now.date), [scrollToDay, now.date, firstDay])

  const isNow = ({ start, end, allDay }: EventCalendarEvent) =>
    !allDay && formatEventCalendarDateTime(start) <= formatEventCalendarDateTime(now) && formatEventCalendarDateTime(now) < formatEventCalendarDateTime(end)

  return (
    <section aria-label="Agenda" aria-busy={isLoading} className="flex min-h-0 flex-1 flex-col md:hidden">
      <div className="flex items-center gap-1 px-4 pt-3">
        <h2 aria-live="polite" className="flex-1 text-base font-semibold">
          {model.title}
        </h2>
        <Button
          variant="outline"
          size="sm"
          className="min-h-11"
          onClick={() => {
            onDateChange(now.date)
            scrollToDay(now.date)
          }}
        >
          Today
        </Button>
        <IconButton label="Calendars" icon={<Icon path={ICONS.calendars} />} onClick={onCalendars} />
        <IconButton label="Previous week" icon={<Icon path={ICONS.back} />} onClick={() => onDateChange(addEventCalendarDays(firstDay, -7))} />
        <IconButton label="Next week" icon={<Icon path={ICONS.forward} />} onClick={() => onDateChange(addEventCalendarDays(firstDay, 7))} />
      </div>
      <div role="group" aria-label="Go to a day" className="grid grid-cols-7 border-b border-border px-2 py-2">
        {model.days.map((day) => {
          const count = events.filter((event) => isOnDay(event, day.date)).length
          return (
            <button
              key={day.date}
              type="button"
              aria-label={`${day.label}, ${model.labels.eventCount(count)}`}
              aria-current={day.isToday ? 'date' : undefined}
              className="flex min-h-14 flex-col items-center gap-1 rounded-md py-1 text-xs text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              onClick={() => scrollToDay(day.date)}
            >
              {day.weekday}
              <span className={`flex size-7 items-center justify-center rounded-full text-sm font-medium ${day.isToday ? 'bg-primary text-primary-foreground' : 'text-foreground'}`}>
                {day.dayOfMonth}
              </span>
              <span aria-hidden="true" className={`size-1 rounded-full ${count > 0 ? 'bg-muted-foreground' : ''}`} />
            </button>
          )
        })}
      </div>
      <ol ref={list} className="relative min-h-0 flex-1 overflow-y-auto pb-8">
        {isLoading && (
          <li role="status" className="sr-only">
            Loading events
          </li>
        )}
        {model.days.map((day) => {
          const items = events
            .filter((event) => isOnDay(event, day.date))
            .sort(
              (a, b) =>
                Number(b.allDay ?? false) - Number(a.allDay ?? false) ||
                formatEventCalendarDateTime(a.start).localeCompare(formatEventCalendarDateTime(b.start)),
            )
          return (
            <li key={day.date} data-day={day.date}>
              <div className="sticky top-0 z-10 flex items-center border-b border-border bg-background ps-4 pe-2">
                <h3 className="flex-1 text-sm font-semibold">
                  {day.weekday}, {day.monthDay}
                  {day.isToday && <span className="ms-2 font-normal text-muted-foreground">Today</span>}
                </h3>
                <IconButton label={`New event on ${day.label}`} icon={<Icon path={ICONS.add} />} disabled={isLoading} onClick={() => onAdd(day.date)} />
              </div>
              {isLoading ? (
                <div className="space-y-2 px-4 py-3">
                  <Skeleton shape="text" width="60%" />
                  <Skeleton shape="text" width="40%" />
                </div>
              ) : items.length === 0 ? (
                <p className="px-4 py-3 text-sm text-muted-foreground">Nothing planned</p>
              ) : (
                <ul>
                  {items.map((event) => {
                    const entry = entries.find(({ id }) => id === event.id)
                    return (
                      <li key={event.id}>
                        <button
                          type="button"
                          data-event-id={event.id}
                          className="flex min-h-14 w-full items-stretch gap-3 px-4 py-2 text-start hover:bg-muted/50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-ring"
                          onClick={() => onOpen(event.id)}
                        >
                          <span aria-hidden="true" className={`w-1 shrink-0 rounded-full ${calendarOf(entry?.calendar ?? '').swatch}`} />
                          <span className="min-w-0 flex-1">
                            <span className="block truncate text-sm font-medium">{event.title}</span>
                            <span className="block text-sm text-muted-foreground">{model.describeEvent(event).time}</span>
                            <span className="block truncate text-xs text-muted-foreground">
                              {[entry?.place, event.category].filter(Boolean).join(' · ')}
                            </span>
                          </span>
                          {isNow(event) && (
                            <Badge variant="secondary" className="self-center">
                              Now
                            </Badge>
                          )}
                        </button>
                      </li>
                    )
                  })}
                </ul>
              )}
            </li>
          )
        })}
      </ol>
    </section>
  )
}

// ---------------------------------------------------------------------------
// New event and Edit event
// ---------------------------------------------------------------------------

interface Draft {
  /** Set when an event is being edited. */
  id?: string
  title: string
  calendar: string
  allDay: boolean
  date: EventCalendarDate
  /** The last day of an all-day event. */
  lastDate: EventCalendarDate
  start: number
  end: number
}

const UNTITLED = 'Untitled event'

function newDraft({ start, end, allDay = false }: EventCalendarCreateRange): Draft {
  return {
    title: '',
    calendar: CALENDARS[0].id,
    allDay,
    date: start.date,
    lastDate: allDay ? addEventCalendarDays(end.date, -1) : start.date,
    start: allDay ? 9 * 60 : start.minutes,
    end: allDay ? 9 * 60 + SLOT_MINUTES : end.minutes % DAY_MINUTES,
  }
}

function editDraft(entry: Entry, event: EventCalendarEvent): Draft {
  return { ...newDraft({ start: event.start, end: event.end, allDay: event.allDay ?? false }), id: entry.id, title: entry.title, calendar: entry.calendar }
}

/** Start and end on the clock. An end at or before the start is on the next day. */
const draftTimes = (draft: Draft) => ({
  start: at(draft.date, draft.start),
  end: at(draft.date, draft.end > draft.start ? draft.end : draft.end + DAY_MINUTES),
})

function EventDialog({
  draft,
  onChange,
  onSave,
  onClose,
  events,
  describe,
  zoneName,
  today,
}: {
  draft: Draft | null
  onChange: (draft: Draft) => void
  onSave: (draft: Draft) => void
  onClose: () => void
  events: EventCalendarEvent[]
  describe: (event: EventCalendarEvent) => string
  zoneName: string
  today: EventCalendarDate
}) {
  const dateProps = { today: toDate(today), locale: 'en-US', weekStartsOn: WEEK_STARTS_ON } as const
  const set = (change: Partial<Draft>) => draft && onChange({ ...draft, ...change })

  let overlaps: EventCalendarEvent[] = []
  if (draft && !draft.allDay) {
    const start = formatEventCalendarDateTime(draftTimes(draft).start)
    const end = formatEventCalendarDateTime(draftTimes(draft).end)
    overlaps = events.filter(
      (event) => !event.allDay && event.id !== draft.id && formatEventCalendarDateTime(event.start) < end && start < formatEventCalendarDateTime(event.end),
    )
  }

  return (
    <Dialog open={draft !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogOverlay />
      {draft && (
        <DialogContent>
          <form
            className="grid gap-4"
            onSubmit={(event) => {
              event.preventDefault()
              onSave(draft)
            }}
          >
            <DialogHeader>
              <DialogTitle>{draft.id ? 'Edit event' : 'New event'}</DialogTitle>
              <DialogDescription>{draft.allDay ? 'An all-day event has the same date in every time zone.' : `Times are in ${zoneName} time.`}</DialogDescription>
            </DialogHeader>
            <Field label="Title">
              <Input value={draft.title} placeholder={UNTITLED} autoComplete="off" onChange={(event) => set({ title: event.target.value })} />
            </Field>
            <Field label="All day" layout="inline">
              <Checkbox checked={draft.allDay} onCheckedChange={(checked) => set({ allDay: checked === true })} />
            </Field>
            {draft.allDay ? (
              <div className="grid gap-4 sm:grid-cols-2">
                <Field label="First day">
                  <DatePicker
                    {...dateProps}
                    value={toDate(draft.date)}
                    onChange={(next) => {
                      const date = fromDate(next)
                      set({ date, lastDate: draft.lastDate < date ? date : draft.lastDate })
                    }}
                  />
                </Field>
                <Field label="Last day">
                  <DatePicker {...dateProps} value={toDate(draft.lastDate)} minDate={toDate(draft.date)} onChange={(next) => set({ lastDate: fromDate(next) })} />
                </Field>
              </div>
            ) : (
              <>
                <Field label="Date">
                  <DatePicker
                    {...dateProps}
                    value={toDate(draft.date)}
                    onChange={(next) => set({ date: fromDate(next), lastDate: fromDate(next) })}
                  />
                </Field>
                <div className="grid grid-cols-2 gap-4">
                  <Field label="Start">
                    <TimePicker
                      locale="en-US"
                      value={draft.start}
                      onValueChange={(minutes) => {
                        // Moving the start keeps the length.
                        if (minutes !== null) set({ start: minutes, end: (draft.end + minutes - draft.start + DAY_MINUTES) % DAY_MINUTES })
                      }}
                    />
                  </Field>
                  <Field label="End" hint={draft.end <= draft.start ? 'Ends the next day.' : undefined}>
                    <TimePicker locale="en-US" value={draft.end} start={draft.start} onValueChange={(minutes) => minutes !== null && set({ end: minutes })} />
                  </Field>
                </div>
              </>
            )}
            <Field label="Calendar">
              <NativeSelect value={draft.calendar} onChange={(event) => set({ calendar: event.target.value })}>
                {CALENDARS.filter((calendar) => !calendar.busyOnly).map((calendar) => (
                  <option key={calendar.id} value={calendar.id}>
                    {calendar.name}
                  </option>
                ))}
              </NativeSelect>
            </Field>
            <p aria-live="polite" className="min-h-5 text-sm text-muted-foreground">
              {overlaps.length > 0 &&
                `Overlaps ${overlaps[0].title}, ${describe(overlaps[0])}${overlaps.length > 1 ? `, and ${overlaps.length - 1} more` : ''}.`}
            </p>
            <DialogFooter>
              <Button variant="outline" onClick={onClose}>
                Cancel
              </Button>
              <Button type="submit">{draft.id ? 'Save changes' : 'Create event'}</Button>
            </DialogFooter>
          </form>
        </DialogContent>
      )}
    </Dialog>
  )
}

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

const GRID_HEIGHT = { '--rfr-event-calendar-grid-max-height': 'max(24rem, calc(100dvh - 14rem))' } as React.CSSProperties

function Schedule({ initialState }: { initialState: ScreenState }) {
  const [status, setStatus] = React.useState(initialState)
  const [entries, setEntries] = React.useState<Entry[]>(initialState === 'empty' ? [] : ENTRIES)
  const [hidden, setHidden] = React.useState<ReadonlySet<string>>(new Set())
  const [zone, setZone] = React.useState(ZONES[0].id)
  const [view, setView] = React.useState<EventCalendarView>('week')
  const [date, setDate] = React.useState<EventCalendarDate>(() => wallClock(NOW, ZONES[0].id).date)
  const [peekId, setPeekId] = React.useState<string | null>(null)
  const [pageId, setPageId] = React.useState<string | null>(null)
  const [draft, setDraft] = React.useState<Draft | null>(null)
  const [deleted, setDeleted] = React.useState<Entry | null>(null)
  const [isPanelOpen, setPanelOpen] = React.useState(false)
  const [announcement, setAnnouncement] = React.useState('')
  const isPhone = useIsPhone()

  const anchor = React.useRef<Element | null>(null)
  const pressClosedPopover = React.useRef(false)
  const created = React.useRef(0)
  const root = React.useRef<HTMLElement>(null)

  const now = React.useMemo(() => wallClock(NOW, zone), [zone])
  const isReady = status === 'ready' || status === 'empty'
  const events = React.useMemo(
    () => (isReady ? entries.filter((entry) => !hidden.has(entry.calendar)).map((entry) => toCalendarEvent(entry, zone)) : []),
    [isReady, entries, hidden, zone],
  )
  // On a phone the period is always a week, so that turning the phone keeps the place.
  const shownView = isPhone ? 'week' : view
  const model = React.useMemo(
    () => createEventCalendar({ view: shownView, date, now, events, weekStartsOn: WEEK_STARTS_ON }),
    [shownView, date, now, events],
  )
  const hours = React.useMemo(() => visibleHours(events), [events])
  const shownDays = model.days.filter((day) => !day.isOutsideMonth)
  const count = events.filter((event) => shownDays.some((day) => isOnDay(event, day.date))).length
  const zoneName = ZONES.find((option) => option.id === zone)?.name ?? zone

  const detailsOf = (id: string | null): DetailsProps | null => {
    const entry = entries.find((candidate) => candidate.id === id)
    return entry ? { entry, event: toCalendarEvent(entry, zone), zoneName } : null
  }
  const page = detailsOf(pageId)

  /** "New event", without a chosen time: the next half hour of today, or 9 AM of the day on screen. */
  const startDraft = (day?: EventCalendarDate) => {
    const target = day ?? (shownDays.some(({ isToday }) => isToday) ? now.date : date)
    const minutes = target === now.date ? (Math.floor(now.minutes / SLOT_MINUTES) + 1) * SLOT_MINUTES : 9 * 60
    setDraft(newDraft({ start: at(target, minutes), end: at(target, minutes + SLOT_MINUTES), allDay: false }))
  }

  /** The event saved last, which a cascade always shows. */
  const [lastSaved, setLastSaved] = React.useState<string>()

  const save = (saved: Draft) => {
    const { start, end } = draftTimes(saved)
    const existing = entries.find((entry) => entry.id === saved.id)
    const entry: Entry = {
      ...existing,
      id: existing?.id ?? `new-${(created.current += 1)}`,
      title: saved.title.trim() || UNTITLED,
      calendar: saved.calendar,
      allDay: saved.allDay,
      start: saved.allDay ? saved.date : toInstant(start, zone),
      end: saved.allDay ? addEventCalendarDays(saved.lastDate, 1) : toInstant(end, zone),
    }
    setEntries((current) => [...current.filter(({ id }) => id !== entry.id), entry])
    setLastSaved(entry.id)
    // What was just saved is on screen: its calendar is shown and its day is in view.
    setHidden((current) => new Set([...current].filter((id) => id !== entry.calendar)))
    setDate(saved.date)
    setDraft(null)
    setAnnouncement(`${existing ? 'Saved' : 'Added'} ${entry.title}, ${whenText(toCalendarEvent(entry, zone))}`)
  }

  const edit = ({ entry, event }: DetailsProps) => {
    setPeekId(null)
    setDraft(editDraft(entry, event))
  }

  const remove = (entry: Entry) => {
    setEntries((current) => current.filter(({ id }) => id !== entry.id))
    setPageId(null)
    setDeleted(entry)
  }

  // Coming back from the page, the focus returns to the event it was opened from.
  const leftPage = React.useRef<string | null>(null)
  React.useEffect(() => {
    if (pageId) leftPage.current = pageId
    else if (leftPage.current) {
      root.current?.querySelector<HTMLElement>(`[data-event-id="${leftPage.current}"]`)?.focus()
      leftPage.current = null
    }
  }, [pageId])

  const toggle = (id: string) =>
    setHidden((current) => {
      const next = new Set(current)
      if (!next.delete(id)) next.add(id)
      return next
    })

  const panel = (
    <Panel date={date} today={now.date} onDateChange={setDate} hidden={hidden} onToggle={toggle} zone={zone} onZoneChange={setZone} />
  )

  let summary: React.ReactNode = `${zoneName} time`
  if (isReady && hidden.size === CALENDARS.length) {
    summary = (
      <>
        All calendars are hidden.{' '}
        <button type="button" className="font-medium text-foreground underline underline-offset-4" onClick={() => setHidden(new Set())}>
          Show all
        </button>
      </>
    )
  } else if (isReady && count === 0) {
    summary = `No events in this ${shownView}. Press ${isPhone ? 'New event' : 'an empty time'} to add one.`
  } else if (isReady) {
    summary = `${count} ${count === 1 ? 'event' : 'events'} in this ${shownView}, ${zoneName} time`
  }

  return (
    <main ref={root} className="flex h-dvh flex-col bg-background text-foreground md:h-auto md:min-h-dvh">
      {page ? (
        <div className="min-h-0 flex-1 overflow-y-auto">
          <EventPage {...page} onBack={() => setPageId(null)} onEdit={() => edit(page)} onDelete={() => remove(page.entry)} />
        </div>
      ) : (
        <>
          <PageHeader
            className="border-b border-border px-4 py-4 md:px-6"
            title="Calendar"
            description={<span role="status">{summary}</span>}
            actions={
              <>
                {/* On a phone this stands with the week, so that the main button fits beside the title. */}
                {!isPhone && (
                  <Button variant="outline" className="max-md:hidden lg:hidden" onClick={() => setPanelOpen(true)}>
                    Calendars
                  </Button>
                )}
                <Button className="max-md:min-h-11" disabled={!isReady} onClick={() => startDraft()}>
                  <Icon path={ICONS.add} />
                  New event
                </Button>
              </>
            }
          />
          <div className="flex min-h-0 flex-1">
            <aside aria-label="Calendars and dates" className="w-64 shrink-0 border-e border-border p-4 max-lg:hidden">
              {panel}
            </aside>
            {status === 'error' ? (
              <div className="flex flex-1 items-center justify-center p-6">
                <EmptyState
                  role="alert"
                  tone="danger"
                  icon={<Icon path={ICONS.alert} />}
                  title="Events could not be loaded"
                  description="Your events are safe. Check your connection and try again."
                  actions={
                    <Button variant="outline" onClick={() => setStatus('ready')}>
                      Try again
                    </Button>
                  }
                />
              </div>
            ) : isPhone ? (
              <Agenda
                model={model}
                events={events}
                entries={entries}
                now={now}
                isLoading={status === 'loading'}
                onDateChange={setDate}
                onOpen={setPageId}
                onAdd={startDraft}
                onCalendars={() => setPanelOpen(true)}
              />
            ) : (
              <div
                className="relative min-w-0 flex-1 p-4 max-md:hidden md:px-6"
                aria-busy={status === 'loading'}
                onPointerDownCapture={() => (pressClosedPopover.current = peekId !== null)}
                onKeyDownCapture={() => (pressClosedPopover.current = false)}
                onClickCapture={(event) => (anchor.current = (event.target as Element).closest('[data-event-id]'))}
              >
                <EventCalendar
                  aria-label="Events"
                  style={GRID_HEIGHT}
                  // Quiet fills, and titles that stay readable where times overlap.
                  eventAppearance="tint"
                  eventOverlap="cascade"
                  leadEventId={lastSaved}
                  events={events}
                  now={now}
                  view={view}
                  onViewChange={setView}
                  date={date}
                  onDateChange={setDate}
                  weekStartsOn={WEEK_STARTS_ON}
                  slotMinutes={SLOT_MINUTES}
                  {...hours}
                  onSelectEvent={(event) => setPeekId(event.id)}
                  onCreate={(range) => {
                    // A press that closes the popover does only that.
                    if (isReady && !pressClosedPopover.current) setDraft(newDraft(range))
                  }}
                />
                {status === 'loading' && (
                  <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
                    <StatusBadge role="status" pulsing variant="secondary" label="Loading events" className="shadow-md" />
                  </div>
                )}
              </div>
            )}
          </div>
        </>
      )}

      <EventPopover
        details={page ? null : detailsOf(peekId)}
        anchor={anchor}
        onClose={() => setPeekId(null)}
        onOpenPage={() => {
          setPageId(peekId)
          setPeekId(null)
        }}
        onEdit={() => {
          const details = detailsOf(peekId)
          if (details) edit(details)
        }}
      />
      <Sheet open={isPanelOpen} onOpenChange={setPanelOpen} side="right">
        <SheetContent>
          <SheetHeader>
            <SheetTitle>Calendars</SheetTitle>
            <SheetDescription>Choose a day, the calendars to show and the time zone.</SheetDescription>
          </SheetHeader>
          <div className="mt-6">{panel}</div>
          <Button className="mt-6 w-full" onClick={() => setPanelOpen(false)}>
            Done
          </Button>
        </SheetContent>
      </Sheet>
      <EventDialog
        draft={draft}
        onChange={setDraft}
        onSave={save}
        onClose={() => setDraft(null)}
        events={events}
        describe={(event) => model.describeEvent(event).time}
        zoneName={zoneName}
        today={now.date}
      />
      <Snackbar
        open={deleted !== null}
        message={`${deleted?.title} deleted`}
        actionLabel="Undo"
        onAction={() => {
          const restored = deleted
          if (restored) setEntries((current) => [...current, restored])
        }}
        onClose={() => setDeleted(null)}
      />
      <p role="status" className="sr-only">
        {announcement}
      </p>
    </main>
  )
}

export default function ScheduleScreen({ state = 'ready' }: { state?: ScreenState }) {
  return <Schedule key={state} initialState={state} />
}
