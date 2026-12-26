import { ThreadView } from '@refraction-ui/react-thread-view'
import { portraits } from '../cast'

const at = (minutes: number) => new Date(2026, 0, 15, 14, minutes)
const ada = { id: 'u1', name: 'Ada', avatarUrl: portraits.ada }
const grace = { id: 'u2', name: 'Grace', avatarUrl: portraits.grace }

/** What the components page shows for ThreadView. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-3">
      <ThreadView
        currentUserId="u1"
        onReact={() => {}}
        onReply={() => {}}
        messages={[
          {
            id: 'm1',
            author: grace,
            content: 'The new map is live.',
            timestamp: at(2),
            reactions: [
              { emoji: '🎉', count: 4, userReacted: true },
              { emoji: '👍', count: 2, userReacted: false },
            ],
          },
          {
            id: 'm2',
            author: ada,
            content: 'It reads much better now.',
            timestamp: at(5),
            replies: [
              { id: 'r1', author: grace, content: 'Thanks!', timestamp: at(6) },
              { id: 'r2', author: ada, content: 'Any time.', timestamp: at(7) },
            ],
          },
        ]}
      />
    </div>
  )
}
