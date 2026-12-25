'use client'

import type * as React from 'react'
import { Timeline, type TimelineItemData } from '@refraction-ui/react-timeline'
import { cast, Face, type CastMember } from '../cast'

interface TimelineExamplesProps {
  section: 'main' | 'horizontal' | 'custom' | 'branded'
}

const order: TimelineItemData[] = [
  { id: 'placed', title: 'Order placed', time: '9:02 AM', description: 'Paid by card.', status: 'done' },
  { id: 'packed', title: 'Packed', time: '11:40 AM', description: 'Three parcels, 4.2 kg.', status: 'done' },
  { id: 'transit', title: 'Out for delivery', time: '1:15 PM', description: 'Four stops before yours.', status: 'current' },
  { id: 'delivered', title: 'Delivered', time: 'By 5 PM', status: 'upcoming' },
]

const history: TimelineItemData[] = [
  { id: 'opened', title: 'Account opened', time: '3 January' },
  { id: 'project', title: 'First project', time: '10 January' },
  { id: 'seats', title: 'Ten seats added', time: '18 April' },
  { id: 'renewed', title: 'Renewed', time: '3 January' },
]

const changes: (TimelineItemData & { id: CastMember })[] = [
  { id: 'grace', title: 'moved the launch to Thursday', time: '9:40' },
  { id: 'alan', title: 'attached the test results', time: '10:05' },
  { id: 'margaret', title: 'approved the release', time: '11:20' },
]

const brand = {
  '--rfr-timeline-marker-size': '0.5rem',
  '--rfr-timeline-marker-radius': '2px',
  '--rfr-timeline-marker-bg-current': 'hsl(var(--primary))',
  '--rfr-timeline-marker-shadow-current': 'none',
  '--rfr-timeline-connector-width': '1px',
  '--rfr-timeline-connector-gap': '0px',
  '--rfr-timeline-gap': '1rem',
  '--rfr-timeline-title-font-weight': 600,
} as React.CSSProperties

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground sm:p-8'

export function TimelineExamples({ section }: TimelineExamplesProps) {
  if (section === 'main') {
    return (
      <div className={frame}>
        <Timeline items={order} />
      </div>
    )
  }

  if (section === 'horizontal') {
    return (
      <div className={frame}>
        <Timeline items={history} orientation="horizontal" />
      </div>
    )
  }

  if (section === 'custom') {
    return (
      <div className={frame}>
        <Timeline
          className="gap-4"
          items={changes}
          renderItem={({ id, title, time }) => (
            <li className="flex items-center gap-3 text-sm">
              <Face who={id as CastMember} size="sm" />
              <p className="min-w-0 text-muted-foreground">
                <span className="font-medium text-foreground">{cast[id as CastMember]}</span> {title}
                <span className="ms-2 text-xs tabular-nums">{time}</span>
              </p>
            </li>
          )}
        />
      </div>
    )
  }

  if (section === 'branded') {
    return (
      <div className={frame} style={brand}>
        <Timeline items={order} />
      </div>
    )
  }

  return null
}
