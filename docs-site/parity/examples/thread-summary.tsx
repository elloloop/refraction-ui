import * as React from 'react'
import { ThreadSummary } from '@refraction-ui/react-thread-summary'
import type { Examples } from '../main'

const people = [{ name: 'Ada Lovelace' }, { name: 'Grace Hopper' }, { name: 'Alan Turing' }]
const many = [...people, { name: 'Edsger Dijkstra' }, { name: 'Barbara Liskov' }]
const nothing = () => {}

const examples: Examples = {
  replies: () => <ThreadSummary participants={people} label="5 replies" detail="Last reply 2 hours ago" onClick={nothing} />,
  many: () => <ThreadSummary participants={many} label="12 replies" detail="Last reply yesterday" onClick={nothing} />,
  plain: () => <ThreadSummary label="1 reply" onClick={nothing} />,
  long: () => (
    <div style={{ width: 280 }}>
      <ThreadSummary participants={people} label="128 replies in the discussion about the new release plan" detail="Last reply on Friday, 9 January at half past nine" onClick={nothing} />
    </div>
  ),
  disabled: () => <ThreadSummary participants={people} label="5 replies" detail="Thread locked" disabled />,
  size: () => <ThreadSummary participants={people} avatarSize="sm" label="3 replies" detail="Today" onClick={nothing} />,
  rtl: () => (
    <div dir="rtl">
      <ThreadSummary participants={many} label="12 replies" detail="Last reply yesterday" onClick={nothing} />
    </div>
  ),
}
export default examples
