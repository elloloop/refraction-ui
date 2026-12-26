'use client'

import { MessageRow } from '@refraction-ui/react-message-row'
import { ReactionBar } from '@refraction-ui/react-reaction-bar'
import { Face } from '../cast'

const nothing = () => {}

/** What the components page shows for MessageRow: a question, its answer, and what people made of it. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card py-3">
      <MessageRow
        authorName="Grace Hopper"
        avatar={<Face who="grace" size="sm" />}
        avatarSize={32}
        timestamp="10:41"
        body="Is the release cut? I would like to write the notes today."
      />
      <MessageRow
        authorName="Alan Turing"
        avatar={<Face who="alan" size="sm" />}
        avatarSize={32}
        timestamp="10:45"
        body="Yes, and every test is green."
        footer={
          <ReactionBar
            reactions={[
              { emoji: '🎉', count: 4, userReacted: true },
              { emoji: '🚀', count: 2, userReacted: false },
              { emoji: '👏', count: 1, userReacted: false },
            ]}
            onToggle={nothing}
            onAddReaction={nothing}
          />
        }
      />
    </div>
  )
}
