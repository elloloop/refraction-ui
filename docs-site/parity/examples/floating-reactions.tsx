import * as React from 'react'
import { FloatingReactions, ReactionBurst, useFloatingReactions } from '@refraction-ui/react-floating-reactions'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const Stage = ({ children }: { children: React.ReactNode }) => (
  <div style={{ position: 'relative', width: 300, height: 240, border: '1px solid hsl(var(--border))' }}>{children}</div>
)
const emoji = ['👍', '🎉', '❤️', '😂', '🔥']

const Live = () => {
  const { reactions, emit } = useFloatingReactions()
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 12 }}>
      <Button onClick={() => emit('🎉', { id: 'a', lane: 2 })}>React</Button>
      <Stage>
        <FloatingReactions reactions={reactions} />
      </Stage>
    </div>
  )
}

const examples: Examples = {
  lanes: () => (
    <Stage>
      {emoji.map((e, i) => <ReactionBurst key={e} emoji={e} lane={i} lanes={5} />)}
    </Stage>
  ),
  clamped: () => (
    <Stage>
      <ReactionBurst emoji="👍" lane={-2} lanes={3} />
      <ReactionBurst emoji="🔥" lane={9} lanes={3} />
    </Stage>
  ),
  overlay: () => (
    <Stage>
      <FloatingReactions reactions={[{ id: '1', emoji: '❤️', lane: 1 }, { id: '2', emoji: '🎉', lane: 3 }]} />
    </Stage>
  ),
  empty: () => (
    <Stage>
      <FloatingReactions reactions={[]} />
    </Stage>
  ),
  live: () => <Live />,
  rtl: () => (
    <div dir="rtl">
      <Stage>
        <ReactionBurst emoji="👍" lane={0} lanes={5} />
        <ReactionBurst emoji="🎉" lane={1} lanes={5} />
      </Stage>
    </div>
  ),
}
export default examples
