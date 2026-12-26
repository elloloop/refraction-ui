'use client'

import { useRef, useState } from 'react'
import { Button } from '@refraction-ui/react-button'
import { EmptyState, ConfirmationCard } from '@refraction-ui/react-empty-state'
import { Input } from '@refraction-ui/react-input'
import { cast, Face, Glyph, type CastMember } from '../cast'

interface EmptyStateExamplesProps {
  section: 'basic' | 'search' | 'tones' | 'confirmation'
}

const FRAME = 'rounded-xl border border-border bg-card'
const people = Object.entries(cast) as [CastMember, string][]

function InboxIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <polyline points="22 12 16 12 14 15 10 15 8 12 2 12" />
      <path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z" />
    </svg>
  )
}

function MailIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect width="20" height="16" x="2" y="4" rx="2" />
      <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
    </svg>
  )
}

function CheckIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M20 6 9 17l-5-5" />
    </svg>
  )
}

function AlertIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z" />
      <line x1="12" x2="12" y1="9" y2="13" />
      <line x1="12" x2="12.01" y1="17" y2="17" />
    </svg>
  )
}

function SearchExample() {
  const field = useRef<HTMLInputElement>(null)
  const [search, setSearch] = useState('Marie')
  const found = people.filter(([, name]) => name.toLowerCase().includes(search.trim().toLowerCase()))

  return (
    <div className={`${FRAME} p-4 sm:p-8`}>
      <div className="mx-auto flex min-h-96 max-w-sm flex-col gap-3">
        <Input
          ref={field}
          type="search"
          aria-label="Search people"
          placeholder="Search people"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
        />
        {found.length > 0 ? (
          <ul>
            {found.map(([who, name]) => (
              <li key={who} className="flex items-center gap-3 py-2 text-sm text-foreground">
                <Face who={who} size="sm" />
                {name}
              </li>
            ))}
          </ul>
        ) : (
          <EmptyState
            className="my-auto"
            icon={<Glyph name="search" className="size-6" />}
            title={`Nobody called “${search.trim()}”`}
            description="Check the spelling, or look for another name."
            actions={
              <Button
                variant="outline"
                onClick={() => {
                  setSearch('')
                  // The button goes with the message, so the field takes the keyboard.
                  field.current?.focus()
                }}
              >
                Clear the search
              </Button>
            }
          />
        )}
      </div>
    </div>
  )
}

export function EmptyStateExamples({ section }: EmptyStateExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={FRAME}>
        <EmptyState
          icon={<InboxIcon />}
          title="No messages yet"
          description="When somebody writes to you, it will show up here."
          actions={<Button>Write a message</Button>}
        />
      </div>
    )
  }

  if (section === 'search') return <SearchExample />

  if (section === 'tones') {
    return (
      <div className={`${FRAME} grid sm:grid-cols-2`}>
        <EmptyState
          icon={<Glyph name="folder" className="size-6" />}
          title="No files yet"
          description="Files you upload will show up here."
        />
        <EmptyState
          icon={<CheckIcon />}
          tone="success"
          title="All caught up"
          description="You have answered every request."
        />
        <EmptyState
          icon={<AlertIcon />}
          tone="warning"
          title="Storage almost full"
          description="Free up room or choose a bigger plan."
        />
        <EmptyState
          icon={<AlertIcon />}
          tone="danger"
          title="Could not load messages"
          description="Check your connection and try again."
        />
      </div>
    )
  }

  if (section === 'confirmation') {
    return (
      <div className="flex justify-center rounded-xl border border-border bg-muted/40 p-4 sm:p-10">
        <ConfirmationCard
          icon={<MailIcon />}
          tone="success"
          title="Check your email"
          description={
            <>
              We sent a sign-in link to <strong className="text-foreground">ada@example.com</strong>. It
              expires in 10 minutes.
            </>
          }
          actions={
            <>
              <Button variant="outline">Send it again</Button>
              <Button>Open email app</Button>
            </>
          }
          className="w-full max-w-sm"
        />
      </div>
    )
  }

  return null
}
