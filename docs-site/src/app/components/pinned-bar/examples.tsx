'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import {
  PinnedBar,
  locatePinnedBarIndex,
  type PinnedBarItem,
} from '@refraction-ui/react-pinned-bar'
import { cast, Face, type CastMember } from '../cast'

export type PinnedBarExampleSection = 'basic' | 'unpin' | 'collapsed' | 'single' | 'labels'

interface PinnedBarExamplesProps {
  section: PinnedBarExampleSection
}

const PINS: PinnedBarItem[] = [
  { id: 'p1', author: 'Ada Lovelace', snippet: 'Standup moves to 10:30 from Monday. The invite is updated.' },
  {
    id: 'p2',
    author: 'Grace Hopper',
    snippet:
      'Release checklist lives in the wiki under Engineering → Releases. Please tick your section before Thursday so we can cut the branch.',
  },
  { id: 'p3', author: 'Alan Turing', snippet: 'Migration plan for the auth service is ready for review.' },
  { id: 'p4', author: 'Katherine Johnson', snippet: 'On-call rota for October is pinned here.' },
  { id: 'p5', author: 'Margaret Hamilton', snippet: 'Incident retro notes: action items assigned.' },
]

const FRENCH_PINS: PinnedBarItem[] = [
  { id: 'f1', author: 'Ada Lovelace', snippet: 'La réunion du lundi passe à 10 h 30.' },
  { id: 'f2', author: 'Grace Hopper', snippet: 'La liste de contrôle est dans le wiki.' },
  { id: 'f3', author: 'Alan Turing', snippet: 'Le plan de migration est prêt à être relu.' },
]

interface Talk {
  channel: string
  messages: { who: CastMember; text: string }[]
}

const ENGLISH: Talk = {
  channel: 'engineering',
  messages: [
    { who: 'barbara', text: 'The new build is on the test server.' },
    { who: 'edsger', text: 'Thanks. I will go through it after lunch.' },
  ],
}

const FRENCH: Talk = {
  channel: 'technique',
  messages: [
    { who: 'barbara', text: 'La nouvelle version est sur le serveur de test.' },
    { who: 'edsger', text: 'Merci. Je la regarde après le déjeuner.' },
  ],
}

/** A conversation, so that the bar stands where it does in an app. */
function Conversation({ bar, status, talk = ENGLISH }: { bar: React.ReactNode; status?: string; talk?: Talk }) {
  return (
    <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <div className="border-b border-border px-4 py-2 text-sm font-semibold text-foreground">
        # {talk.channel}
      </div>
      {bar}
      <div className="space-y-3 p-4 text-sm">
        {talk.messages.map(({ who, text }) => (
          <div key={who} className="flex items-start gap-3">
            <Face who={who} size="sm" />
            <div className="min-w-0">
              <p className="font-medium text-foreground">{cast[who]}</p>
              <p className="text-muted-foreground">{text}</p>
            </div>
          </div>
        ))}
        {status && (
          <p className="text-muted-foreground" aria-live="polite">
            {status}
          </p>
        )}
      </div>
    </div>
  )
}

export function PinnedBarExamples({ section }: PinnedBarExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'unpin') return <UnpinExample />
  if (section === 'collapsed') return <CollapsedExample />
  if (section === 'single') {
    return <Conversation bar={<PinnedBar items={PINS.slice(0, 1)} onOpen={() => {}} />} />
  }
  if (section === 'labels') {
    return (
      <Conversation
        talk={FRENCH}
        bar={
          <PinnedBar
            items={FRENCH_PINS}
            defaultIndex={1}
            labels={{
              region: 'Messages épinglés',
              previous: 'Message épinglé précédent',
              next: 'Message épinglé suivant',
              collapse: 'Réduire',
              expand: 'Développer',
              position: (current, total) => `${current}/${total}`,
              collapsedSummary: (total) => `${total} épinglés`,
              announcement: (item, position) => `Épinglé ${position}. ${item.author} : ${item.snippet}`,
            }}
          />
        }
      />
    )
  }
  return null
}

function BasicExample() {
  const [status, setStatus] = React.useState<string>()
  return (
    <Conversation
      status={status}
      bar={
        <PinnedBar
          items={PINS}
          onOpen={(item) => setStatus(`Jumped to ${item.author}'s message.`)}
          onOpenList={() => setStatus('Opened the list of all pinned messages.')}
        />
      }
    />
  )
}

function UnpinExample() {
  const [items, setItems] = React.useState(PINS)
  const [index, setIndex] = React.useState(PINS.length - 1)
  return (
    <div className="space-y-3">
      <Conversation
        bar={
          items.length > 0 ? (
            <PinnedBar
              items={items}
              index={index}
              onIndexChange={setIndex}
              onUnpin={(item) => {
                const remaining = items.filter((i) => i.id !== item.id)
                setItems(remaining)
                // Stay on the slot the removed pin occupied (clamped to the new last pin).
                setIndex(Math.max(locatePinnedBarIndex(remaining, { id: item.id, index }), 0))
              }}
            />
          ) : null
        }
        status={items.length === 0 ? 'No pinned messages.' : undefined}
      />
      <Button
        variant="outline"
        size="sm"
        onClick={() => {
          setItems(PINS)
          setIndex(PINS.length - 1)
        }}
      >
        Pin all five again
      </Button>
    </div>
  )
}

function CollapsedExample() {
  const [collapsed, setCollapsed] = React.useState(true)
  return (
    <Conversation bar={<PinnedBar items={PINS} collapsed={collapsed} onCollapsedChange={setCollapsed} />} />
  )
}
