import * as React from 'react'
import { ThreadView } from '@refraction-ui/react-thread-view'
import type { Examples } from '../main'

const ada = { id: 'u1', name: 'Ada Lovelace' }
const grace = { id: 'u2', name: 'Grace Hopper' }
const alan = { id: 'u3', name: 'Alan Turing' }
const at = (time: string) => new Date(`2026-01-15T${time}:00Z`)
const nothing = () => {}

const first = {
  id: 'm1',
  author: ada,
  content: 'Here is the first draft of the plan. Please read it before Friday.',
  timestamp: at('09:30'),
  reactions: [
    { emoji: '👍', count: 2, userReacted: true },
    { emoji: '🎉', count: 1, userReacted: false },
  ],
  replies: [
    { id: 'r1', author: grace, content: 'Looks good to me.', timestamp: at('09:42') },
    { id: 'r2', author: alan, content: 'I added two notes.', timestamp: at('10:05'), edited: true },
  ],
}
const second = { id: 'm2', author: grace, content: 'Thank you. I will look this afternoon.', timestamp: at('11:15'), edited: true }
const files = {
  id: 'm3',
  author: alan,
  content: 'The files are attached.',
  timestamp: at('14:20'),
  attachments: [
    { id: 'a1', name: 'release-plan.pdf', url: 'https://example.com/release-plan.pdf', type: 'application/pdf', size: 245760 },
    { id: 'a2', name: 'a-very-long-file-name-for-the-meeting-notes-of-january-final.txt', url: 'https://example.com/notes.txt', type: 'text/plain', size: 900 },
  ],
}
const long = {
  id: 'm4',
  author: { id: 'u4', name: 'Augusta Ada King, Countess of Lovelace and writer of the first program' },
  content: 'A long message that has to wrap over several lines, to see how the text sits under the name and how much room is left at the side for the reply button.\nIt also has a second line.\nAndonewordthatisfartoolongtofitonanylineofthethreadandmustbreaksomewhere.',
  timestamp: at('16:45'),
  edited: true,
}

const thread = (messages: React.ComponentProps<typeof ThreadView>['messages']) => (
  <ThreadView messages={messages} currentUserId="u1" onReply={nothing} onReact={nothing} />
)

const examples: Examples = {
  thread: () => thread([first, second]),
  attachments: () => thread([files]),
  long: () => thread([long]),
  single: () => thread([{ id: 's', author: ada, content: 'Just one message.', timestamp: at('09:00') }]),
  empty: () => thread([]),
  rtl: () => <div dir="rtl">{thread([first, second])}</div>,
}
export default examples
