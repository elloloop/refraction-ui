import * as React from 'react'
import { VideoGrid } from '@refraction-ui/react-video-grid'
import type { Examples } from '../main'

const names = ['Ada Lovelace', 'Grace Hopper', 'Alan Turing', 'Edsger Dijkstra', 'Barbara Liskov', 'Donald Knuth', 'Frances Allen', 'John Backus', 'Radia Perlman', 'Ken Thompson', 'Margaret Hamilton', 'Dennis Ritchie']

const people = (count: number) =>
  names.slice(0, count).map((name, i) => ({
    id: `p${i}`,
    name,
    micState: i === 1 ? ('muted' as const) : ('on' as const),
    speaking: i === 2,
    handRaised: i === 3,
  }))

const media = () => <div style={{ width: '100%', height: '100%', background: '#2a6f97' }} />

const examples: Examples = {
  one: () => <VideoGrid participants={people(1)} />,
  four: () => <VideoGrid participants={people(4)} />,
  five: () => <VideoGrid participants={people(5)} />,
  nine: () => <VideoGrid participants={people(8)} layout="grid" />,
  speaker: () => <VideoGrid participants={people(8)} layout="speaker" spotlightId="p1" />,
  media: () => <VideoGrid participants={people(3)} renderMedia={media} />,
  empty: () => <VideoGrid participants={[]} />,
  'right-to-left': () => (
    <div dir="rtl">
      <VideoGrid participants={people(5)} />
    </div>
  ),
}

export default examples
