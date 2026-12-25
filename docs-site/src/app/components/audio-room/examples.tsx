'use client'

import * as React from 'react'
import { AudioRoom, SpeakingOrb, type AudioParticipant } from '@refraction-ui/react-audio-room'
import { Button } from '@refraction-ui/react-button'
import { cast, portraits, type CastMember } from '../cast'

interface AudioRoomExamplesProps {
  section: 'basic' | 'states'
}

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'

/** The gap around a badge is in the colour behind the room, here that of a card. */
const onCard = { '--rfr-audio-room-badge-border': 'hsl(var(--card))' } as React.CSSProperties

function person(who: CastMember, state?: Partial<AudioParticipant>): AudioParticipant {
  return { id: who, name: cast[who], avatarUrl: portraits[who], ...state }
}

/** A talk with six people. The last one is the reader, who can mute and raise a hand. */
function Talk() {
  const [isMuted, setMuted] = React.useState(true)
  const [isHandRaised, setHandRaised] = React.useState(false)
  return (
    <div className={card} style={onCard}>
      <AudioRoom
        aria-label="Friday talk"
        participants={[
          person('katherine', { speaking: true }),
          person('alan', { muted: true }),
          person('barbara', { handRaised: true }),
          person('grace'),
          { id: 'theo', name: 'Theo Lindqvist', muted: true },
          person('ada', { name: 'You', muted: isMuted, handRaised: isHandRaised }),
        ]}
      />
      <div className="mt-2 flex flex-wrap justify-center gap-2">
        <Button size="sm" variant="outline" onClick={() => setMuted(!isMuted)}>
          {isMuted ? 'Unmute' : 'Mute'}
        </Button>
        <Button size="sm" variant="outline" onClick={() => setHandRaised(!isHandRaised)}>
          {isHandRaised ? 'Lower your hand' : 'Raise your hand'}
        </Button>
      </div>
    </div>
  )
}

type State = { name: string; who: CastMember; hasPicture?: boolean } & Pick<AudioParticipant, 'speaking' | 'muted' | 'handRaised'>

const STATES: State[] = [
  { name: 'Listening', who: 'grace' },
  { name: 'Speaking', who: 'katherine', speaking: true },
  { name: 'Muted', who: 'alan', muted: true },
  { name: 'Hand raised', who: 'barbara', handRaised: true },
  { name: 'No picture', who: 'edsger', hasPicture: false },
]

/** One orb in each of its states. */
function SpeakingOrbDemo() {
  return (
    <div className={`flex flex-wrap justify-center gap-x-8 gap-y-6 ${card}`} style={onCard}>
      {STATES.map(({ name, who, hasPicture = true, ...state }) => (
        <div key={name} className="flex w-20 flex-col items-center gap-4">
          <SpeakingOrb name={cast[who]} avatarUrl={hasPicture ? portraits[who] : undefined} {...state} />
          <span className="text-xs text-muted-foreground">{name}</span>
        </div>
      ))}
    </div>
  )
}

export function AudioRoomExamples({ section }: AudioRoomExamplesProps) {
  if (section === 'basic') return <Talk />
  if (section === 'states') return <SpeakingOrbDemo />
  return null
}
