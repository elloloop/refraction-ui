'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Snackbar } from '@refraction-ui/react-snackbar'
import { Letter, type CastMember } from '../cast'

interface SnackbarExamplesProps {
  section: 'action' | 'plain'
}

interface Message {
  who: CastMember
  line: string
  meta: string
}

const inbox: Message[] = [
  { who: 'katherine', line: 'The numbers for the crossing', meta: '10:26' },
  { who: 'grace', line: 'The parts have arrived', meta: '09:41' },
  { who: 'alan', line: 'A table for six on Friday', meta: '09:12' },
]

/** A small page of its own, so that the bar sits at its corner and not at the window's. */
const page =
  'relative mx-auto max-w-md overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)]'
const box = 'rounded-xl border border-border bg-card p-4 sm:p-8'

function Archive() {
  const [frame, setFrame] = React.useState<HTMLDivElement | null>(null)
  const [gone, setGone] = React.useState<CastMember[]>(['katherine'])
  const [open, setOpen] = React.useState(true)
  // The first bar waits to be seen. The ones after it leave by themselves.
  const [used, setUsed] = React.useState(false)
  const left = inbox.filter(({ who }) => !gone.includes(who))

  return (
    <div className={box}>
      <div ref={setFrame} className={`${page} h-64`}>
        <p className="border-b border-border px-4 py-3 text-sm font-medium text-foreground">Inbox</p>
        <div className="divide-y divide-border px-4">
          {left.map((message) => (
            <div key={message.who} className="flex items-center gap-3 py-0.5">
              <div className="min-w-0 flex-1">
                <Letter {...message} />
              </div>
              <Button
                size="xs"
                variant="outline"
                aria-label={`Archive: ${message.line}`}
                onClick={() => {
                  setGone([...gone, message.who])
                  setUsed(true)
                  setOpen(true)
                }}
              >
                Archive
              </Button>
            </div>
          ))}
        </div>
        {left.length === 0 && (
          <div className="flex flex-col items-center gap-3 pt-8 text-sm text-muted-foreground">
            Nothing left to read.
            <Button
              size="sm"
              variant="outline"
              onClick={() => {
                setGone([])
                setOpen(false)
              }}
            >
              Bring them back
            </Button>
          </div>
        )}
        {frame && (
          <Snackbar
            // Every message archived is a bar of its own, with its full time.
            key={gone.length}
            open={open}
            container={frame}
            duration={used ? undefined : 0}
            message="Message archived"
            actionLabel="Undo"
            onAction={() => setGone(gone.slice(0, -1))}
            onClose={() => {
              setUsed(true)
              setOpen(false)
            }}
          />
        )}
      </div>
    </div>
  )
}

function Send() {
  const [frame, setFrame] = React.useState<HTMLDivElement | null>(null)
  const [open, setOpen] = React.useState(true)
  const [used, setUsed] = React.useState(false)

  return (
    <div className={box}>
      <div ref={setFrame} className={`${page} h-48`}>
        <div className="flex items-center justify-between gap-3 border-b border-border px-4 py-2.5 text-sm">
          <span className="font-medium text-foreground">Reply to Grace</span>
          <Button
            size="sm"
            onClick={() => {
              setUsed(true)
              setOpen(true)
            }}
          >
            Send
          </Button>
        </div>
        <p className="px-4 py-3 text-sm text-muted-foreground">
          Thank you, that was quick. I will pick them up on the way in.
        </p>
        {frame && (
          <Snackbar
            open={open}
            container={frame}
            duration={used ? undefined : 0}
            message="Message sent"
            onClose={() => {
              setUsed(true)
              setOpen(false)
            }}
          />
        )}
      </div>
    </div>
  )
}

export function SnackbarExamples({ section }: SnackbarExamplesProps) {
  return section === 'action' ? <Archive /> : <Send />
}
