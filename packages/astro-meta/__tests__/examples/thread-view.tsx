import { ThreadView } from '@refraction-ui/react-thread-view'

const at = (minutes: number) => new Date(2026, 0, 15, 14, minutes)
const theo = { id: 'u1', name: 'Theo' }

export const withFile = (
  <ThreadView
    currentUserId="u2"
    onReact={() => {}}
    onReply={() => {}}
    messages={[
      { id: 'm1', author: theo, content: 'The map is live.', timestamp: at(2), reactions: [{ emoji: '👍', count: 2, userReacted: false }] },
      {
        id: 'm2',
        author: theo,
        content: 'Here are my notes.',
        timestamp: at(5),
        attachments: [{ id: 'a1', name: 'notes.pdf', url: 'https://example.com/notes.pdf', type: 'application/pdf', size: 2048 }, { id: 'a2', name: 'Map', url: '/map.png', type: 'image/png' }],
      },
    ]}
  />
)
