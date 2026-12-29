import * as React from 'react'
import { ReactionBar } from '@refraction-ui/react-reaction-bar'
import type { Examples } from '../main'

const reactions = [
  { emoji: '👍', count: 3, userReacted: true },
  { emoji: '🎉', count: 1, userReacted: false },
  { emoji: '❤️', count: 12, userReacted: false },
]
const named = [
  { emoji: '👍', count: 3, userReacted: true, label: 'Thumbs up', reactors: ['You', 'Ada Lovelace', 'Grace Hopper'] },
  { emoji: '🎉', count: 8, userReacted: false, label: 'Party', reactors: ['Alan Turing', 'Barbara Liskov', 'Edsger Dijkstra', 'Donald Knuth', 'Ada Lovelace', 'Grace Hopper', 'John Backus', 'Niklaus Wirth'] },
]
const many = ['👍', '🎉', '❤️', '😂', '🔥', '👀'].map((emoji, i) => ({ emoji, count: i + 1, userReacted: i === 1 }))
const big = [
  { emoji: '👍', count: 1204, userReacted: false },
  { emoji: '🔥', count: 99999, userReacted: true },
]
const nothing = () => {}

const examples: Examples = {
  reactions: () => <ReactionBar reactions={reactions} onToggle={nothing} onAddReaction={nothing} />,
  named: () => (
    <div style={{ paddingTop: 80 }}>
      <ReactionBar reactions={named} onToggle={nothing} />
    </div>
  ),
  overflow: () => <ReactionBar reactions={many} maxVisible={3} onToggle={nothing} onAddReaction={nothing} />,
  'no-counts': () => <ReactionBar reactions={reactions} showCounts={false} onToggle={nothing} />,
  empty: () => <ReactionBar reactions={[]} onToggle={nothing} onAddReaction={nothing} />,
  wrap: () => (
    <div style={{ width: 200 }}>
      <ReactionBar reactions={[...many, ...big]} onToggle={nothing} onAddReaction={nothing} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <ReactionBar reactions={reactions} onToggle={nothing} onAddReaction={nothing} />
    </div>
  ),
}
export default examples
