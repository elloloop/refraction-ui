'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { IncomingCallCard } from '@refraction-ui/react-incoming-call-card'
import { cast, Letter, portraits } from '../cast'

export type IncomingCallCardSection = 'overlay' | 'video' | 'window' | 'countdown'

interface IncomingCallCardExamplesProps {
  section: IncomingCallCardSection
}

const RING_SECONDS = 20
const TICK_MS = 1000

/**
 * A transformed element is the containing block for `position: fixed`
 * descendants, so the overlay pins to this frame instead of the docs page.
 */
const frameStyle: React.CSSProperties = { transform: 'translateZ(0)' }

/** An app with its messages open, for the call to come in over. */
function AppFrame({ children }: { children: React.ReactNode }) {
  return (
    <div
      className="relative h-[23rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background"
      style={frameStyle}
    >
      {children}
    </div>
  )
}

function Messages({ children }: { children?: React.ReactNode }) {
  return (
    <div className="p-4 sm:p-6">
      <div className="flex min-h-9 items-center justify-between gap-3">
        <p className="text-sm font-semibold text-foreground">Messages</p>
        {children}
      </div>
      <div className="mt-2 divide-y divide-border">
        <Letter who="ada" line="The figures are in the folder." meta="9:41" />
        <Letter who="edsger" line="Two small notes on page 3." meta="9:18" />
        <Letter who="barbara" line="Lunch at noon?" meta="8:55" />
        <Letter who="alan" line="The machine is running again." meta="8:30" />
        <Letter who="katherine" line="I checked the numbers twice." meta="Mon" />
      </div>
    </div>
  )
}

export function IncomingCallCardExamples({ section }: IncomingCallCardExamplesProps) {
  if (section === 'overlay') return <OverlayExample />
  if (section === 'video') return <VideoExample />
  if (section === 'window') return <WindowExample />
  if (section === 'countdown') return <CountdownExample />
  return null
}

function OverlayExample() {
  const [ringing, setRinging] = React.useState(true)
  const [outcome, setOutcome] = React.useState('')
  // The first call is there with the page, so it leaves the focus alone.
  const [first, setFirst] = React.useState(true)

  const end = (message: string) => {
    setRinging(false)
    setFirst(false)
    setOutcome(message)
  }

  return (
    <div className="space-y-3">
      <AppFrame>
        <Messages />
        {ringing && (
          <IncomingCallCard
            callerName={cast.margaret}
            avatarSrc={portraits.margaret}
            context="Landing team"
            timeoutSeconds={RING_SECONDS}
            escapeBehavior="dismiss"
            autoFocus={!first}
            onAccept={() => end(`You are talking to ${cast.margaret}.`)}
            onDecline={() => end('You declined the call.')}
            onDismiss={() => end('The card is gone, and the call goes on ringing.')}
            onTimeout={() => end(`You missed a call from ${cast.margaret}.`)}
          />
        )}
      </AppFrame>
      <div className="flex min-h-10 flex-wrap items-center gap-3">
        <Button variant="outline" disabled={ringing} onClick={() => setRinging(true)}>
          Call again
        </Button>
        <p className="text-sm text-muted-foreground" aria-live="polite">
          {ringing ? '' : outcome}
        </p>
      </div>
    </div>
  )
}

function VideoExample() {
  return (
    <AppFrame>
      <Messages />
      <IncomingCallCard
        callerName={cast.grace}
        avatarSrc={portraits.grace}
        kind="video"
        context="Weekly planning"
        autoFocus={false}
        onAccept={() => {}}
        onDecline={() => {}}
      />
    </AppFrame>
  )
}

function WindowExample() {
  return (
    <div className="flex justify-center rounded-[var(--card-radius,var(--radius))] border border-border bg-muted/40 p-4 sm:p-6">
      <div className="h-[26rem] w-80 max-w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border [box-shadow:var(--shadow-lg)]">
        <IncomingCallCard
          layout="window"
          callerName={cast.alan}
          avatarSrc={portraits.alan}
          kind="video"
          context="Code review"
          timeoutSeconds={45}
          remaining={32}
          autoFocus={false}
          acceptLabel="Answer"
          declineLabel="Not now"
          onAccept={() => {}}
          onDecline={() => {}}
        />
      </div>
    </div>
  )
}

/** The page keeps the time, so it can also stop it. */
function CountdownExample() {
  const [remaining, setRemaining] = React.useState(RING_SECONDS)
  const [running, setRunning] = React.useState(false)
  const over = remaining === 0

  React.useEffect(() => {
    if (!running || over) return
    const id = setInterval(() => setRemaining((seconds) => Math.max(0, seconds - 1)), TICK_MS)
    return () => clearInterval(id)
  }, [running, over])

  const end = () => {
    setRemaining(0)
    setRunning(false)
  }

  return (
    <div className="space-y-3">
      <AppFrame>
        <Messages />
        {!over && (
          <IncomingCallCard
            callerName={cast.katherine}
            avatarSrc={portraits.katherine}
            timeoutSeconds={RING_SECONDS}
            remaining={remaining}
            countdownLabel={(seconds) => `${seconds} seconds to answer`}
            autoFocus={false}
            onAccept={end}
            onDecline={end}
            onTimeout={end}
          />
        )}
      </AppFrame>
      <Button
        variant="outline"
        onClick={() => {
          if (over) setRemaining(RING_SECONDS)
          setRunning(over || !running)
        }}
      >
        {over ? 'Call again' : running ? 'Stop the clock' : 'Start the clock'}
      </Button>
    </div>
  )
}
