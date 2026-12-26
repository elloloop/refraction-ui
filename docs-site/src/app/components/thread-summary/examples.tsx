'use client'

import * as React from 'react'
import { ThreadSummary, type ThreadSummaryParticipant } from '@refraction-ui/react-thread-summary'
import { cast, Face, portraits, type CastMember } from '../cast'

interface ThreadSummaryExamplesProps {
  section: 'in-message' | 'sizes' | 'narrow' | 'branded'
}

const replier = (who: CastMember): ThreadSummaryParticipant => ({ id: who, name: cast[who], src: portraits[who] })
const repliers = (['ada', 'grace', 'alan', 'katherine'] as const).map(replier)

// The gap between the faces takes the colour of what is behind them.
const frame =
  'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8 [--rfr-avatar-group-border:hsl(var(--card))]'

const brand = {
  '--rfr-thread-summary-label-fg': 'hsl(var(--foreground))',
  '--rfr-thread-summary-label-font-weight': 600,
  '--rfr-thread-summary-bg-hover': 'hsl(var(--accent))',
  '--rfr-thread-summary-radius': '999px',
} as React.CSSProperties

export function ThreadSummaryExamples({ section }: ThreadSummaryExamplesProps) {
  if (section === 'in-message') return <InMessageExample />

  if (section === 'sizes') {
    return (
      <div className={`${frame} flex flex-col items-start gap-3`}>
        <ThreadSummary className="-ms-1.5" participants={repliers} label="12 replies" detail="2 h ago" />
        <ThreadSummary className="-ms-1.5" participants={repliers} label="12 replies" detail="2 h ago" avatarSize="sm" />
        <ThreadSummary
          className="-ms-1.5"
          participants={repliers}
          label="12 replies"
          detail="2 h ago"
          avatarSize="sm"
          maxAvatars={4}
        />
      </div>
    )
  }

  if (section === 'narrow') {
    return (
      <div className={frame}>
        <div className="flex w-56 gap-3">
          <Face who="margaret" size="sm" />
          <div className="min-w-0">
            <p className="text-sm font-semibold leading-5 text-foreground">Margaret</p>
            <p className="text-sm text-foreground">Who can test this today?</p>
            <ThreadSummary className="-ms-1.5 mt-1" participants={repliers} label="4 replies" detail="Last reply yesterday" />
          </div>
        </div>
      </div>
    )
  }

  if (section === 'branded') {
    return (
      <div className={frame} style={brand}>
        <ThreadSummary className="-ms-1.5" participants={repliers} label="12 replies" detail="2 h ago" />
      </div>
    )
  }

  return null
}

const replies: { who: CastMember; text: string }[] = [
  { who: 'ada', text: 'The second paragraph could come first.' },
  { who: 'grace', text: 'Add the date. Everybody will ask.' },
  { who: 'ada', text: 'With those two it is ready.' },
]

function InMessageExample() {
  const [open, setOpen] = React.useState(false)
  const listId = React.useId()
  return (
    <div className={`${frame} flex gap-3`}>
      <Face who="barbara" size="md" />
      <div className="min-w-0 flex-1">
        <p className="text-sm font-semibold leading-5 text-foreground">{cast.barbara}</p>
        <p className="text-sm text-foreground">The draft is up. Tell me by Friday what is missing.</p>
        <ThreadSummary
          className="-ms-1.5 mt-1"
          participants={[replier('ada'), replier('grace')]}
          label="3 replies"
          detail="Last reply 2 h ago"
          semanticLabel="3 replies to Barbara, last reply 2 h ago"
          onTap={() => setOpen((shown) => !shown)}
          aria-expanded={open}
          aria-controls={listId}
        />
        <ul id={listId} hidden={!open} className="mt-3 space-y-3 border-s border-border ps-4">
          {replies.map(({ who, text }) => (
            <li key={text} className="flex gap-3">
              <Face who={who} size="sm" />
              <div className="min-w-0">
                <p className="text-sm font-semibold leading-5 text-foreground">{cast[who]}</p>
                <p className="text-sm text-foreground">{text}</p>
              </div>
            </li>
          ))}
        </ul>
      </div>
    </div>
  )
}
