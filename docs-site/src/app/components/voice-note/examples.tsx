'use client'

import * as React from 'react'
import { VoiceNote } from '@refraction-ui/react-voice-note'
import { cast, Face, type CastMember } from '../cast'
import { DemoVoiceNote } from './demo-clip'

export type VoiceNoteExampleSection = 'basic' | 'speed' | 'labels' | 'error' | 'branded'

interface VoiceNoteExamplesProps {
  section: VoiceNoteExampleSection
}

/** Not decodable as audio, so the browser reports a media error. */
const BROKEN_SRC = 'data:audio/ogg;base64,AAAA'
const BROKEN_PEAKS = [0.2, 0.5, 0.9, 0.6, 0.3, 0.7, 0.4, 0.8, 0.5, 0.2, 0.4, 0.95, 0.7, 0.35, 0.6, 0.25]

/** The frame of an example: messages, or a single note as wide as it gets. */
function Frame({ single, children }: { single?: boolean; children: React.ReactNode }) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <div className={`mx-auto space-y-6 ${single ? 'max-w-sm' : 'max-w-md'}`}>{children}</div>
    </div>
  )
}

/** A message in a conversation, with whatever it says below the name. */
function Message({ who, time, children }: { who: CastMember; time: string; children: React.ReactNode }) {
  return (
    <div className="flex items-start gap-3">
      <Face who={who} size="sm" />
      <div className="min-w-0 flex-1 space-y-2">
        <p className="flex h-8 items-center gap-2 text-sm">
          <span className="font-medium text-foreground">{cast[who]}</span>
          <span className="text-xs tabular-nums text-muted-foreground">{time}</span>
        </p>
        {children}
      </div>
    </div>
  )
}

function Basic() {
  return (
    <Frame>
      <Message who="grace" time="09:41">
        <DemoVoiceNote startAt={5} aria-label={`Voice note from ${cast.grace}`} />
      </Message>
      <Message who="alan" time="09:43">
        <p className="text-sm text-muted-foreground">Good idea. I recorded what is left to do:</p>
        <DemoVoiceNote aria-label={`Voice note from ${cast.alan}`} />
      </Message>
    </Frame>
  )
}

function OneSpeed() {
  const [rate, setRate] = React.useState(1.5)
  return (
    <Frame>
      {(['katherine', 'ada'] as const).map((who, i) => (
        <Message key={who} who={who} time={['14:02', '14:05'][i]}>
          <DemoVoiceNote
            startAt={i === 0 ? 7 : 0}
            playbackRate={rate}
            onPlaybackRateChange={setRate}
            aria-label={`Voice note from ${cast[who]}`}
          />
        </Message>
      ))}
    </Frame>
  )
}

function Labels() {
  return (
    <Frame single>
      <div lang="de">
        <DemoVoiceNote
          startAt={3}
          aria-label={`Sprachnachricht von ${cast.ada}`}
          labels={{
            play: 'Abspielen',
            pause: 'Pause',
            seek: 'Position',
            playbackRate: 'Wiedergabegeschwindigkeit',
            loading: 'Wird geladen…',
            error: 'Diese Sprachnachricht kann nicht abgespielt werden',
          }}
          getAriaValueText={(now, total) => `${Math.floor(now)} von ${Math.floor(total)} Sekunden`}
        />
      </div>
    </Frame>
  )
}

function ErrorState() {
  return (
    <Frame single>
      <VoiceNote src={BROKEN_SRC} peaks={BROKEN_PEAKS} duration={8} />
    </Frame>
  )
}

/** The properties of "Make it yours" on the page, on an element around the note. */
function Branded() {
  return (
    <Frame single>
      <div
        style={
          {
            '--rfr-voice-note-bg': 'hsl(var(--foreground))',
            '--rfr-voice-note-fg': 'hsl(var(--background))',
            '--rfr-voice-note-meta-fg': 'hsl(var(--background))',
            '--rfr-voice-note-played-fg': 'hsl(var(--background))',
            '--rfr-voice-note-unplayed-fg': 'hsl(var(--background)/0.4)',
            '--rfr-voice-note-playhead-bg': 'transparent',
            '--rfr-voice-note-border-width': '0px',
            '--rfr-voice-note-radius': 'var(--radius-pill,9999px)',
            '--rfr-voice-note-padding-x': '1rem',
            '--rfr-button-radius': '9999px',
          } as React.CSSProperties
        }
      >
        <DemoVoiceNote startAt={5} aria-label={`Voice note from ${cast.margaret}`} />
      </div>
    </Frame>
  )
}

export function VoiceNoteExamples({ section }: VoiceNoteExamplesProps) {
  switch (section) {
    case 'basic':
      return <Basic />
    case 'speed':
      return <OneSpeed />
    case 'labels':
      return <Labels />
    case 'error':
      return <ErrorState />
    case 'branded':
      return <Branded />
    default:
      return null
  }
}
