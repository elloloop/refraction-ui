import * as React from 'react'
import { AudioRoom, type AudioParticipant } from '@refraction-ui/react-audio-room'
import type { Examples } from '../main'

const meeting: AudioParticipant[] = [
  { id: 'a', name: 'Ada Lovelace', speaking: true },
  { id: 'g', name: 'Grace Hopper', muted: true },
  { id: 'k', name: 'Katherine Johnson', handRaised: true },
  { id: 'm', name: 'Margaret Hamilton', muted: true, handRaised: true },
  { id: 't', name: 'Alan Turing' },
]

const names = ['Ada Lovelace', 'Grace Hopper', 'Alan Turing', 'Edsger Dijkstra', 'Barbara Liskov', 'Donald Knuth', 'Radia Perlman', 'Tim Berners-Lee', 'Hedy Lamarr', 'Claude Shannon']
const crowd: AudioParticipant[] = names.map((name, i) => ({ id: String(i), name, speaking: i === 2, muted: i % 4 === 1, handRaised: i === 5 }))

const long: AudioParticipant[] = [
  { id: 'a', name: 'Augusta Ada King, Countess of Lovelace', speaking: true },
  { id: 'w', name: 'Wolfeschlegelsteinhausenbergerdorff', muted: true },
  { id: 'c', name: 'Cher' },
]

const examples: Examples = {
  meeting: () => <AudioRoom participants={meeting} />,
  one: () => <AudioRoom participants={[{ id: 'a', name: 'Ada Lovelace', speaking: true, muted: true, handRaised: true }]} />,
  crowd: () => <AudioRoom participants={crowd} />,
  long: () => <AudioRoom participants={long} />,
  'in-column': () => (
    <div>
      <p>Before the room</p>
      <AudioRoom participants={meeting.slice(0, 2)} />
      <p>After the room</p>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <AudioRoom participants={meeting} />
    </div>
  ),
}
export default examples
