'use client'

import { useEffect, useRef, useState, type CSSProperties, type FormEvent, type ReactNode } from 'react'
import { AvatarGroup } from '@refraction-ui/react-avatar-group'
import { Badge } from '@refraction-ui/react-badge'
import { Calendar } from '@refraction-ui/react-calendar'
import { Checklist } from '@refraction-ui/react-checklist'
import { IconButton } from '@refraction-ui/react-icon-button'
import { Input } from '@refraction-ui/react-input'
import { LineChart } from '@refraction-ui/react-line-chart'
import { MessageRow } from '@refraction-ui/react-message-row'
import { ProgressBar } from '@refraction-ui/react-progress-display'
import { ReactionBar } from '@refraction-ui/react-reaction-bar'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { Slider } from '@refraction-ui/react-slider'
import { cast, Face, Glyph, portraits, type CastMember } from '@/app/components/cast'
import { Scenery } from '@/app/components/scenery'

/** A card of the board. On a phone the cards are a row to swipe through, which does not snap, as in the gallery. */
function Panel({ name, className = '', children }: { name: string; className?: string; children: ReactNode }) {
  return (
    <section
      aria-label={name}
      className={`board-card flex min-w-0 flex-col overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-card-foreground max-lg:h-[20rem] max-lg:w-[19rem] max-lg:shrink-0 ${className}`}
    >
      {children}
    </section>
  )
}

/* Fixed days, so that the page the server made and the one in the browser say the same. */
const today = new Date(2026, 5, 10)
const dayLength = 24 * 60 * 60 * 1000

function away(day: Date) {
  const days = Math.round((day.getTime() - today.getTime()) / dayLength)
  if (days === 0) return 'Today'
  if (days === 1) return 'Tomorrow'
  return `In ${days} days`
}

function LaunchDay({ day, onPick }: { day: Date; onPick: (day: Date) => void }) {
  return (
    <Panel name="Pick the day" className="lg:col-start-1 lg:row-span-2 lg:row-start-1">
      <div
        style={
          {
            '--rfr-calendar-border-width': '0px',
            '--rfr-calendar-bg': 'transparent',
          } as CSSProperties
        }
      >
        <Calendar value={day} onSelect={onPick} today={today} minDate={today} className="w-full" />
      </div>
    </Panel>
  )
}

const revenue = {
  week: {
    name: 'Week',
    total: '$44,500',
    change: '+37%',
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    now: [3.1, 5.2, 4.6, 6.9, 8.3, 7.2, 9.2],
    before: [2.6, 3.4, 4.9, 4.2, 5.6, 6.3, 5.4],
  },
  month: {
    name: 'Month',
    total: '$186,000',
    change: '+24%',
    labels: ['1', '5', '9', '13', '17', '21', '25', '29'],
    now: [14, 19, 17, 24, 22, 28, 27, 35],
    before: [16, 13, 18, 17, 21, 19, 24, 22],
  },
  year: {
    name: 'Year',
    total: '$1.95M',
    change: '+36%',
    labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    now: [84, 96, 121, 113, 142, 158, 149, 176, 190, 214, 231, 276],
    before: [78, 74, 92, 101, 96, 112, 124, 118, 141, 152, 168, 178],
  },
}

type Range = keyof typeof revenue

const thousands = (value: number) => (value ? `$${value}k` : '$0')

function Key({ color, children }: { color: string; children: ReactNode }) {
  return (
    <li className="flex items-center gap-1.5">
      <span aria-hidden="true" className={`h-0.5 w-3 rounded-full ${color}`} />
      {children}
    </li>
  )
}

function Revenue() {
  const [range, setRange] = useState<Range>('week')
  const { total, change, labels, now, before } = revenue[range]

  return (
    <Panel name="Revenue" className="lg:col-start-2 lg:row-start-1">
      <div className="flex items-start justify-between gap-3 px-5 pt-4 max-lg:flex-wrap max-lg:gap-y-2">
        <div className="min-w-0">
          <p className="text-sm text-muted-foreground">Revenue</p>
          <div className="mt-0.5 flex items-center gap-x-2.5 whitespace-nowrap text-2xl font-semibold leading-8 tabular-nums max-lg:text-xl">
            {total}
            <Badge variant="success" size="sm">
              {change}
            </Badge>
          </div>
        </div>
        <ul className="ml-auto mt-1.5 flex gap-4 whitespace-nowrap pr-2 text-xs text-muted-foreground max-lg:order-last max-lg:w-full lg:max-xl:hidden">
          <Key color="bg-chart-1">This {range}</Key>
          <Key color="bg-chart-2">Last {range}</Key>
        </ul>
        <SegmentedControl
          size="sm"
          aria-label="Time shown"
          value={range}
          onValueChange={(next) => setRange(next as Range)}
        >
          {(Object.keys(revenue) as Range[]).map((key) => (
            <SegmentedControlItem key={key} value={key}>
              {revenue[key].name}
            </SegmentedControlItem>
          ))}
        </SegmentedControl>
      </div>
      <div className="mt-auto px-4 pb-3">
        <LineChart
          key={range}
          area
          showLegend={false}
          ariaLabel={`Revenue of this ${range} and of the last`}
          labels={labels}
          width={680}
          height={146}
          formatValue={thousands}
          series={[
            { id: 'before', name: `Last ${range}`, data: before, color: 'hsl(var(--chart-2))' },
            { id: 'now', name: `This ${range}`, data: now, color: 'hsl(var(--chart-1))' },
          ]}
        />
      </div>
    </Panel>
  )
}

const tasks = [
  { id: 'tests', label: 'Every test is green', checked: true },
  { id: 'notes', label: 'Write the release notes', checked: true },
  { id: 'film', label: 'Record the short film' },
  { id: 'press', label: 'Send the press kit' },
]

const team = (['grace', 'alan', 'katherine', 'ada', 'barbara'] as CastMember[]).map((who) => ({
  id: who,
  name: cast[who],
  src: portraits[who],
}))

function Launch({ day }: { day: Date }) {
  const [items, setItems] = useState<React.ComponentProps<typeof Checklist>['items'] & object>(tasks)
  const done = items.filter(({ checked }) => checked).length

  return (
    <Panel name="The launch" className="lg:col-start-2 lg:row-span-2 lg:row-start-2">
      <div className="flex flex-1 flex-col gap-3 p-4 lg:flex-row lg:gap-6 lg:p-5">
        <div className="flex min-w-0 flex-1 flex-col">
          <div className="flex items-center gap-2 text-sm text-muted-foreground">
            Launch day
            <Badge variant="secondary" size="sm" aria-live="polite">
              {away(day)}
            </Badge>
          </div>
          <p className="mt-1 whitespace-nowrap text-xl font-semibold tracking-tight lg:text-2xl">
            {day.toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })}
          </p>
          <div
            className="mt-3 max-lg:hidden"
            style={{ '--rfr-avatar-group-border': 'hsl(var(--card))' } as CSSProperties}
          >
            <AvatarGroup users={team} max={5} size="sm" />
          </div>
          <div className="mt-auto">
            <p className="mb-2 flex justify-between text-xs text-muted-foreground">
              <span>{done === items.length ? 'Ready to go' : 'Getting ready'}</span>
              <span className="tabular-nums">
                {done} of {items.length} done
              </span>
            </p>
            <ProgressBar
              value={done}
              max={items.length}
              aria-label="Tasks done"
              className="[&>*]:transition-[width] [&>*]:duration-300 motion-reduce:[&>*]:transition-none"
            />
          </div>
        </div>
        <Checklist aria-label="Before the launch" items={items} onChange={setItems} className="max-lg:-mx-2 lg:w-[15rem]" />
      </div>
    </Panel>
  )
}

const customers = 12400

function Rollout() {
  const [share, setShare] = useState(25)
  return (
    <Panel name="Rollout" className="max-lg:hidden lg:col-start-1 lg:row-start-3">
      <div className="flex flex-1 flex-col justify-center gap-3 px-5">
        <p className="flex items-baseline justify-between text-sm">
          <span className="font-medium">Rollout</span>
          <span className="tabular-nums text-muted-foreground">
            {share}%, {((customers * share) / 100).toLocaleString('en-US')} people
          </span>
        </p>
        <Slider aria-label="Share of people who get it first" value={share} onValueChange={setShare} step={5} />
      </div>
    </Panel>
  )
}

const firstReactions = [
  { emoji: '🎉', count: 4, userReacted: true },
  { emoji: '😍', count: 2, userReacted: false },
  { emoji: '🚀', count: 1, userReacted: false },
]

function Messages() {
  const [reactions, setReactions] = useState(firstReactions)
  const [sent, setSent] = useState<string[]>([])
  const [draft, setDraft] = useState('')
  const list = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (sent.length) list.current?.scrollTo({ top: list.current.scrollHeight })
  }, [sent])

  const toggle = (emoji: string) =>
    setReactions((all) =>
      all.map((one) =>
        one.emoji === emoji
          ? { ...one, userReacted: !one.userReacted, count: one.count + (one.userReacted ? -1 : 1) }
          : one,
      ),
    )

  const send = (event: FormEvent) => {
    event.preventDefault()
    if (!draft.trim()) return
    setSent((all) => [...all, draft.trim()])
    setDraft('')
  }

  return (
    <Panel name="Messages" className="lg:max-xl:hidden xl:col-start-3 xl:row-span-3 xl:row-start-1">
      <div
        ref={list}
        role="log"
        aria-label="Messages"
        tabIndex={0}
        className="min-h-0 flex-1 overflow-y-auto pt-2 focus-visible:[outline-offset:-2px]"
      >
        <MessageRow
          authorName={cast.barbara}
          avatar={<Face who="barbara" size="sm" />}
          avatarSize={32}
          timestamp="10:41"
          body={
            <>
              The cover is done. Thoughts?
              <span className="mt-2 block h-24 overflow-hidden rounded-[var(--radius)] lg:h-32">
                <Scenery wide className="h-full w-full" />
              </span>
            </>
          }
          footer={<ReactionBar reactions={reactions} onToggle={toggle} showAddButton={false} />}
        />
        <MessageRow
          authorName={cast.alan}
          avatar={<Face who="alan" size="sm" />}
          avatarSize={32}
          timestamp="10:44"
          body="Love it. That is the one."
        />
        <MessageRow
          authorName={cast.grace}
          avatar={<Face who="grace" size="sm" />}
          avatarSize={32}
          timestamp="10:52"
          body="Then we have a launch day!"
        />
        {sent.map((text, i) => (
          <MessageRow
            key={i}
            authorName="You"
            avatar={<Face who="ada" size="sm" />}
            avatarSize={32}
            timestamp="now"
            body={text}
            continuation={i > 0}
          />
        ))}
      </div>
      <form onSubmit={send} className="flex shrink-0 items-center gap-2 border-t border-border p-3">
        <Input
          value={draft}
          onChange={(event) => setDraft(event.target.value)}
          aria-label="Message"
          placeholder="Write a message"
          autoComplete="off"
          className="min-w-0 flex-1 [--rfr-input-height:2.25rem] max-sm:[--rfr-input-font-size:1rem]"
        />
        <IconButton type="submit" variant="default" size="sm" label="Send" icon={<Glyph name="arrow" />} />
      </form>
    </Panel>
  )
}

/**
 * The first thing on the page: components at work together. The day picked in the calendar is the
 * launch day, the ticks move the bar, the range changes the chart, and a message can be sent.
 */
export function Board() {
  const [day, setDay] = useState(() => new Date(2026, 5, 18))

  return (
    <div
      role="group"
      aria-label="Components at work together"
      className="board -mx-4 flex gap-3 overflow-x-auto px-4 py-4 [scrollbar-width:none] sm:-mx-6 sm:px-6 lg:mx-0 lg:grid lg:h-[30rem] lg:grid-cols-[19rem_minmax(0,1fr)] lg:grid-rows-[14.5rem_4.5rem_minmax(0,1fr)] lg:gap-4 lg:overflow-hidden lg:rounded-[calc(var(--card-radius,var(--radius))+0.5rem)] lg:p-5 xl:grid-cols-[19rem_minmax(0,1fr)_20rem]"
    >
      <LaunchDay day={day} onPick={setDay} />
      <Rollout />
      <Revenue />
      <Launch day={day} />
      <Messages />
    </div>
  )
}
