import type * as React from 'react'
import { Timeline, type TimelineItemData } from '@refraction-ui/react-timeline'
import { TimelineExamples } from './examples'

const meta = { title: 'Data Display/Timeline' }
export default meta

export const Vertical = { render: () => <TimelineExamples section="main" /> }
export const Horizontal = { render: () => <TimelineExamples section="horizontal" /> }
export const OwnEvents = { render: () => <TimelineExamples section="custom" /> }

const ORDER: TimelineItemData[] = [
  { id: 'placed', title: 'Order placed', time: '9:02 AM', description: 'Paid by card.', status: 'done' },
  { id: 'packed', title: 'Packed', time: '11:40 AM', status: 'done' },
  { id: 'transit', title: 'Out for delivery', time: '1:15 PM', description: 'The courier has four stops before yours.', status: 'current' },
  { id: 'delivered', title: 'Delivered', time: 'By 5 PM', status: 'upcoming' },
]

const HISTORY: TimelineItemData[] = [
  { id: 'a', title: 'Contract signed', time: 'Mar 3' },
  { id: 'b', title: 'Seats added', time: 'Apr 18', description: 'From ten to twenty-five.' },
  { id: 'c', title: 'Renewed', time: 'Mar 1' },
]

/** Every status both ways, with and without a time and details, long text, one event, and more than fit. */
export const Everything = {
  render: () => (
    <div className="space-y-10">
      <div className="grid gap-8 sm:grid-cols-3">
        <Timeline items={ORDER} />
        <Timeline items={ORDER.map(({ id, title, status }) => ({ id, title, status }))} />
        <Timeline items={HISTORY} />
      </div>
      <Timeline items={ORDER} orientation="horizontal" />
      <Timeline items={HISTORY} orientation="horizontal" />
      <div className="grid gap-8 sm:grid-cols-[1fr_1fr_16rem]">
        <Timeline
          items={[
            { id: 'long', title: 'The first shipment left the warehouse in the north and reached the port', time: 'Monday, 9 September', description: 'It waits there for the ship, which is expected on Wednesday evening unless the wind changes.', status: 'done' },
            { id: 'next', title: 'At sea', time: 'Thursday', status: 'current' },
          ]}
        />
        <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-5 text-card-foreground">
          <Timeline items={ORDER.slice(2, 3)} />
        </div>
        <Timeline items={ORDER} orientation="horizontal" />
      </div>
    </div>
  ),
}

/** A brand's own timeline, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid gap-10 sm:grid-cols-2"
      style={{
        '--rfr-timeline-marker-size': '0.5rem',
        '--rfr-timeline-marker-radius': '2px',
        '--rfr-timeline-marker-bg-current': 'hsl(var(--foreground))',
        '--rfr-timeline-marker-border-current': 'hsl(var(--foreground))',
        '--rfr-timeline-marker-shadow-current': 'none',
        '--rfr-timeline-marker-bg-done': 'hsl(var(--muted-foreground))',
        '--rfr-timeline-marker-border-done': 'hsl(var(--muted-foreground))',
        '--rfr-timeline-connector-width': '1px',
        '--rfr-timeline-connector-gap': '0px',
        '--rfr-timeline-connector-bg': 'hsl(var(--muted-foreground)/0.4)',
        '--rfr-timeline-connector-bg-done': 'hsl(var(--muted-foreground)/0.4)',
        '--rfr-timeline-gap': '1rem',
        '--rfr-timeline-title-font-weight': '600',
      } as React.CSSProperties}
    >
      <Timeline items={ORDER} />
      <Timeline items={ORDER} orientation="horizontal" />
    </div>
  ),
}
