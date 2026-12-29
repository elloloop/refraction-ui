import * as React from 'react'
import { AvatarGroup, type AvatarGroupUser } from '@refraction-ui/react-avatar-group'
import type { Examples } from '../main'

const people: AvatarGroupUser[] = [
  { id: 'ada', name: 'Ada Lovelace', status: 'online' },
  { id: 'grace', name: 'Grace Hopper', status: 'away' },
  { id: 'alan', name: 'Alan Turing' },
  { id: 'katherine', name: 'Katherine Johnson', status: 'busy' },
  { id: 'edsger', name: 'Edsger Dijkstra' },
]
const column = 'flex flex-col items-start gap-4'
const photo = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAHUlEQVR42mOQSzlBEmIY1UATDR+2aJCERjXQRAMARpWLEPRSt3AAAAAASUVORK5CYII='

const TeamIcon = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M4 21V3h10v18M14 9h6v12M2 21h20" />
  </svg>
)

const Pressed = () => {
  const [pressed, setPressed] = React.useState(0)
  return (
    <div className={column}>
      <AvatarGroup aria-label="Guests" users={people} max={3} onOverflowClick={() => setPressed((n) => n + 1)} />
      <span>Opened {pressed} times</span>
    </div>
  )
}

const examples: Examples = {
  sizes: () => (
    <div className={column}>
      {(['xs', 'sm', 'md', 'lg', 'xl'] as const).map((size) => (
        <AvatarGroup key={size} size={size} users={people} max={3} />
      ))}
    </div>
  ),
  all: () => <AvatarGroup users={people} />,
  mixed: () => (
    <div className={column}>
      <AvatarGroup
        size="lg"
        max={4}
        users={[
          { id: 'ada', name: 'Ada Lovelace', src: photo, status: 'online' },
          { id: 'team', name: 'Design team', shape: 'square', icon: <TeamIcon /> },
          { id: 'engines', name: 'Analytical Engines', shape: 'square' },
          { id: 'broken', name: 'Alan Turing', src: 'data:image/png;base64,AAAA' },
        ]}
      />
      <AvatarGroup users={people.slice(0, 2)} max={3} />
    </div>
  ),
  overflow: () => <Pressed />,
  rtl: () => (
    <div dir="rtl" className={`${column} w-[340px]`}>
      <AvatarGroup users={people} max={3} />
    </div>
  ),
}
export default examples
