'use client'

import { Chat, useConversation, type ConversationConfig } from '@refraction-ui/react-conversation'
import { portraits } from '../cast'

const at = (minutes: number) => new Date(2026, 9, 14, 14, minutes)
const you = { id: 'you', name: 'You', avatarUrl: portraits.ada }
const assistant = { id: 'assistant', name: 'Assistant' }

const config: ConversationConfig = {
  currentUser: you,
  assistant,
  activeConversationId: 'c1',
  conversations: [
    { id: 'c1', title: 'Weekend by the sea', createdAt: at(0), updatedAt: at(4) },
    { id: 'c2', title: 'Notes for Monday', createdAt: at(0), updatedAt: at(0) },
    { id: 'c3', title: 'Translate the menu', createdAt: at(0), updatedAt: at(0) },
    { id: 'c4', title: 'Budget for October', createdAt: at(0), updatedAt: at(0) },
    { id: 'c5', title: 'A name for the boat', createdAt: at(0), updatedAt: at(0) },
  ],
  messages: {
    c1: [
      { id: 'm1', conversationId: 'c1', role: 'user', author: you, content: 'Where to on Sunday?', timestamp: at(2), status: 'sent' },
      {
        id: 'm2',
        conversationId: 'c1',
        role: 'assistant',
        author: assistant,
        content: 'The coast stays dry:\n\n- **Harbour walk**, two hours\n- Lunch by the `lighthouse`\n- Home before the rain at six',
        timestamp: at(3),
        status: 'sent',
      },
    ],
  },
}

/** What the components page shows for Chat: with its list of conversations where there is room. */
export default function Preview() {
  const conversation = useConversation(config)
  const chat = {
    conversation,
    currentUserId: 'you',
    showModeToggle: false,
    className: 'h-full',
  }
  return (
    <div className="h-[23.5rem] w-full @md:h-[25rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <div className="hidden h-full @md:block">
        <Chat {...chat} composerToolbar={false} />
      </div>
      <div className="h-full @md:hidden">
        <Chat {...chat} showConversationList={false} composerToolbar={false} />
      </div>
    </div>
  )
}
