import { TimelineExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const timelineProps = [
  {
    name: 'items',
    type: 'TimelineItemData[]',
    description:
      'Ordered list of events. Each item: `{ id, title, time?, description?, status? }`.',
  },
  {
    name: 'orientation',
    type: "'vertical' | 'horizontal'",
    default: "'vertical'",
    description: 'Which way the line runs.',
  },
  {
    name: 'renderItem',
    type: '(item: Required<TimelineItemData>, index: number, isLast: boolean) => React.ReactNode',
    description: 'React only. Draws an event in place of the marker, line and words. Return an `<li>`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes applied to the list element.',
  },
]

const timelineItemDataProps = [
  {
    name: 'id',
    type: 'string',
    description: 'Tells one event from the others.',
  },
  {
    name: 'title',
    type: 'string',
    description: 'What happened, beside the marker.',
  },
  {
    name: 'time',
    type: 'string',
    description: 'When, above the title, in the words you give it.',
  },
  {
    name: 'description',
    type: 'string',
    description: 'More about it, below the title.',
  },
  {
    name: 'status',
    type: "'done' | 'current' | 'upcoming' | 'default'",
    default: "'default'",
    description: 'Where the event stands. It draws the marker and the line after it. A screen reader hears `current` as the current step (`aria-current="step"`); say the others in words where they matter.',
  },
]

const usageCode = `import { Timeline, type TimelineItemData } from '@refraction-ui/react'

const items: TimelineItemData[] = [
  { id: 'packed', title: 'Packed', time: '11:40 AM', status: 'done' },
  { id: 'transit', title: 'Out for delivery', time: '1:15 PM', description: 'Four stops before yours.', status: 'current' },
  { id: 'delivered', title: 'Delivered', time: 'By 5 PM', status: 'upcoming' },
]

export function OrderStatus() {
  return <Timeline items={items} />
}`

const astroUsageCode = `---
import { Timeline } from '@refraction-ui/astro'

const items = [
  { id: 'packed', title: 'Packed', time: '11:40 AM', status: 'done' },
  { id: 'transit', title: 'Out for delivery', time: '1:15 PM', description: 'Four stops before yours.', status: 'current' },
  { id: 'delivered', title: 'Delivered', time: 'By 5 PM', status: 'upcoming' },
]
---

<Timeline items={items} />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-timeline-marker-size: 0.5rem;
  --rfr-timeline-marker-radius: 2px;
  --rfr-timeline-marker-bg-current: hsl(var(--primary));
  --rfr-timeline-marker-shadow-current: none;
  --rfr-timeline-connector-width: 1px;
  --rfr-timeline-connector-gap: 0px;
  --rfr-timeline-gap: 1rem;
  --rfr-timeline-title-font-weight: 600;
}`

export default function TimelinePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Timeline</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Events in the order they happen, joined by a line: an order on its way, the history of an
          account, the steps of a plan.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          The <code className="text-xs bg-muted px-1 rounded">status</code> of an event draws its marker:{' '}
          <code className="text-xs bg-muted px-1 rounded">done</code> is filled,{' '}
          <code className="text-xs bg-muted px-1 rounded">current</code> has a halo,{' '}
          <code className="text-xs bg-muted px-1 rounded">upcoming</code> is grey.
        </p>
        <TimelineExamples section="main" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Horizontal</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">orientation=&quot;horizontal&quot;</code> suits a few short
          events. It scrolls when they do not fit. These have no status, for a history in which nothing is under way.
        </p>
        <TimelineExamples section="horizontal" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own events</h2>
        <p className="text-sm text-muted-foreground">
          In React, <code className="text-xs bg-muted px-1 rounded">renderItem</code> draws each event your way, here with
          a face for a marker. Return an <code className="text-xs bg-muted px-1 rounded">{'<li>'}</code>: the timeline
          stays a list.
        </p>
        <TimelineExamples section="custom" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The marker, the line, the room between events and the type are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">timelineTokens</code> lists them all.
        </p>
        <TimelineExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-6">
        <div className="space-y-4">
          <h2 className="text-xl font-semibold tracking-tight text-foreground">
            Timeline props
          </h2>
          <PropsTable props={timelineProps} />
        </div>

        <div className="space-y-4">
          <h2 className="text-xl font-semibold tracking-tight text-foreground">
            TimelineItemData
          </h2>
          <PropsTable props={timelineItemDataProps} />
        </div>
      </section>
    </div>
  )
}
