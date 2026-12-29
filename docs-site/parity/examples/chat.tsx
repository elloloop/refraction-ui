import * as React from 'react'
import { Chat, useConversation } from '@refraction-ui/react-conversation'
import type { ChatMessage, ConversationConfig } from '@refraction-ui/react-conversation'
import type { Examples } from '../main'

const at = (minute: number) => new Date(2024, 2, 5, 9, minute)
const me = { id: 'user', name: 'Grace Hopper' }
const assistant = { id: 'assistant', name: 'Ada Lovelace' }

const message = (id: string, minute: number, own: boolean, content: string, more: Partial<ChatMessage> = {}): ChatMessage => ({
  id,
  conversationId: 'c1',
  role: own ? 'user' : 'assistant',
  author: own ? me : assistant,
  content,
  timestamp: at(minute),
  status: 'sent',
  ...more,
})

const seed: ConversationConfig = {
  conversations: [
    { id: 'c1', title: 'Quarterly figures', createdAt: at(0), updatedAt: at(9) },
    { id: 'c2', title: 'Release notes', createdAt: at(0), updatedAt: at(0) },
  ],
  messages: {
    c1: [
      message('m1', 5, true, 'Are the figures ready?'),
      message('m2', 6, false, 'Here is what I have.\n\n- **Totals** agree\n- One `ledger` row is open', {
        reactions: [{ emoji: '👍', count: 2, userReacted: true }],
      }),
      message('m3', 7, true, 'Which row?', { parentId: 'm2', replyToId: 'm2', edited: true }),
      message('m4', 8, false, 'The last one.', { parentId: 'm2', replyToId: 'm3' }),
    ],
  },
  activeConversationId: 'c1',
  currentUser: me,
  assistant,
}

const Frame = ({ config, dir, list = true }: { config: ConversationConfig; dir?: 'rtl'; list?: boolean }) => {
  const conversation = useConversation(config)
  return (
    <div dir={dir} style={{ height: 700 }}>
      <Chat
        conversation={conversation}
        showConversationList={list}
        slashCommands={[
          { id: 'sum', label: 'summarise', description: 'Shorten the thread' },
          { id: 'fix', label: 'fix', description: 'Correct the spelling' },
        ]}
        mentions={[{ id: 'al', label: 'Ada Lovelace' }, { id: 'gh', label: 'Grace Hopper' }]}
      />
    </div>
  )
}

const examples: Examples = {
  full: () => <Frame config={seed} />,
  plain: () => <Frame config={seed} list={false} />,
  empty: () => <Frame config={{ currentUser: me, assistant }} />,
  error: () => (
    <Frame
      list={false}
      config={{
        ...seed,
        transport: {
          name: 'broken',
          // eslint-disable-next-line require-yield
          async *send() {
            throw new Error('The server did not answer.')
          },
        },
      }}
    />
  ),
  streaming: () => (
    <Frame
      list={false}
      config={{
        ...seed,
        transport: {
          name: 'slow',
          async *send() {
            await new Promise(() => {})
            yield { delta: '' }
          },
        },
      }}
    />
  ),
  rtl: () => <Frame config={seed} dir="rtl" />,
}
export default examples
