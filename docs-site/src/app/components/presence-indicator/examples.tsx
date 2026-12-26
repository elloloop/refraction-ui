'use client'

import { PresenceIndicator, type PresenceStatus } from '@refraction-ui/react-presence-indicator'
import { cast, Face, type CastMember } from '../cast'

interface PresenceIndicatorExamplesProps {
  section: 'basic' | 'statuses' | 'sizes'
}

const PEOPLE: { who: CastMember; status: PresenceStatus; label?: string }[] = [
  { who: 'ada', status: 'online' },
  { who: 'grace', status: 'busy', label: 'In a meeting' },
  { who: 'alan', status: 'away' },
  { who: 'barbara', status: 'offline' },
]

const STATUSES: PresenceStatus[] = ['online', 'away', 'busy', 'dnd', 'offline']

const SIZES = ['sm', 'md', 'lg'] as const

export function PresenceIndicatorExamples({ section }: PresenceIndicatorExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
        <ul className="mx-auto max-w-sm divide-y divide-border rounded-lg border border-border bg-background text-sm">
          {PEOPLE.map(({ who, status, label }) => (
            <li key={who} className="flex items-center gap-3 px-4 py-2.5">
              <Face who={who} />
              <span className="min-w-0 flex-1 truncate font-medium text-foreground">{cast[who]}</span>
              <PresenceIndicator status={status} label={label} showLabel />
            </li>
          ))}
        </ul>
      </div>
    )
  }

  if (section === 'statuses') {
    return (
      <div className="flex flex-wrap items-center gap-x-8 gap-y-4 rounded-xl border border-border bg-card p-8">
        {STATUSES.map((status) => (
          <PresenceIndicator key={status} status={status} showLabel />
        ))}
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className="flex flex-wrap items-center gap-x-8 gap-y-4 rounded-xl border border-border bg-card p-8">
        {SIZES.map((size) => (
          <PresenceIndicator key={size} status="online" size={size} showLabel />
        ))}
      </div>
    )
  }

  return null
}
