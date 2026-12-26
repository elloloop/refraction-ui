'use client'
import { useState } from 'react'
import { AvatarGroup, type AvatarUser } from '@refraction-ui/react-avatar-group'
import {
  Dialog,
  DialogOverlay,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogClose,
} from '@refraction-ui/react-dialog'
import { STATUS_LABELS } from '@refraction-ui/react-presence-indicator'
import { buttonVariants } from '@refraction-ui/react-button'
import { portraits } from '../avatar/portraits'

interface AvatarGroupExamplesProps { section: 'basic' | 'presence' }

/** The gap between the avatars is in the colour behind them, here that of a card. */
const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 [--rfr-avatar-group-border:hsl(var(--card))] sm:p-8'

/** Everyone in the conversation; Grace's photo is missing, so her initials stay. */
const PEOPLE: AvatarUser[] = [
  { id: '1', name: 'Ada Lovelace', src: portraits.ada, status: 'online' },
  { id: '2', name: 'Grace Hopper', src: 'data:image/png;base64,invalid', status: 'away' },
  { id: '3', name: 'Alan Turing', src: portraits.alan, status: 'busy' },
  { id: '4', name: 'Katherine Johnson', src: portraits.katherine, status: 'dnd' },
  { id: '5', name: 'Edsger Dijkstra', status: 'offline' },
  { id: '6', name: 'Barbara Liskov', status: 'online' },
]

function PresenceExample() {
  const [everyoneOpen, setEveryoneOpen] = useState(false)
  return (
    <div
      data-testid="avatar-group-presence-example"
      className={`space-y-6 ${card}`}
    >
      <AvatarGroup users={PEOPLE} max={4} size="lg" onOverflowClick={() => setEveryoneOpen(true)} />
      <AvatarGroup users={PEOPLE} max={4} size="sm" onOverflowClick={() => setEveryoneOpen(true)} />
      <Dialog open={everyoneOpen} onOpenChange={setEveryoneOpen}>
        <DialogOverlay>
          <DialogContent>
            <DialogHeader>
              <DialogTitle>Everyone here ({PEOPLE.length})</DialogTitle>
            </DialogHeader>
            <ul className="space-y-2 text-sm">
              {PEOPLE.map((person) => (
                <li key={person.id} className="flex justify-between gap-4">
                  <span>{person.name}</span>
                  {person.status && (
                    <span className="text-muted-foreground">{STATUS_LABELS[person.status]}</span>
                  )}
                </li>
              ))}
            </ul>
            <DialogClose className={`${buttonVariants({ variant: 'outline' })} mt-4`}>
              Close
            </DialogClose>
          </DialogContent>
        </DialogOverlay>
      </Dialog>
    </div>
  )
}

export function AvatarGroupExamples({ section }: AvatarGroupExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={`flex flex-wrap items-center justify-between gap-4 text-card-foreground ${card}`}>
        <div>
          <p className="text-base font-semibold">Design review</p>
          <p className="mt-1 text-sm text-muted-foreground">Today, 14:00 to 14:45</p>
        </div>
        <AvatarGroup
          users={[
            { id: '1', name: 'Ada Lovelace', src: portraits.ada },
            { id: '2', name: 'Alan Turing', src: portraits.alan },
            { id: '3', name: 'Katherine Johnson', src: portraits.katherine },
            { id: '4', name: 'Grace Hopper' },
            { id: '5', name: 'Barbara Liskov' },
          ]}
          max={4}
          size="md"
        />
      </div>
    )
  }
  if (section === 'presence') return <PresenceExample />
  return null
}
