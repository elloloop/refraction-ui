import * as React from 'react'
import { VideoStage, type VideoStageProps } from '@refraction-ui/react-video-stage'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const names = ['Ada Lovelace', 'Grace Hopper', 'Alan Turing', 'Edsger Dijkstra', 'Barbara Liskov', 'Donald Knuth', 'Frances Allen', 'John Backus', 'Radia Perlman', 'Ken Thompson', 'Margaret Hamilton', 'Dennis Ritchie']

const people = (count: number) =>
  names.slice(0, count).map((name, i) => ({
    id: `p${i}`,
    name,
    local: i === 0,
    micState: i === 1 ? ('muted' as const) : ('on' as const),
    speaking: i === 2,
    handRaised: i === 3,
  }))

const stage = (props: VideoStageProps) => (
  <div style={{ height: 480 }}>
    <VideoStage {...props} />
  </div>
)

const share = people(4).map((p, i) => ({ ...p, screenShare: i === 2 }))

const examples: Examples = {
  one: () => stage({ participants: people(1) }),
  grid: () =>
    stage({
      participants: people(4),
      renderTileActions: () => <Button size="sm" variant="ghost">Remove</Button>,
    }),
  pinned: () => stage({ participants: people(4), defaultPinnedId: 'p1' }),
  share: () =>
    stage({
      participants: share,
      renderMedia: () => <div style={{ width: '100%', height: '100%', background: '#2a6f97' }} />,
    }),
  many: () => stage({ participants: people(12), layout: 'grid' }),
  'crowded-rail': () => stage({ participants: people(12), defaultPinnedId: 'p1' }),
  empty: () => stage({ participants: [] }),
  'right-to-left': () => (
    <div dir="rtl">{stage({ participants: people(5) })}</div>
  ),
}

export default examples
