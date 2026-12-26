import { Chat, useConversation, type ChatMessage, type ConversationConfig } from '@refraction-ui/react-conversation'
import type { ReactNode } from 'react'
import { astroOnly, type Pair } from '../to-astro'

const AstroChat = astroOnly('Chat')
const at = (minutes: number) => new Date(2026, 0, 15, 14, minutes)
const you = { id: 'you', name: 'You' }
const assistant = { id: 'assistant', name: 'Assistant' }

const message = (id: string, own: boolean, content: string, more: Partial<ChatMessage> = {}): ChatMessage => ({
  id,
  conversationId: 'weekend',
  role: own ? 'user' : 'assistant',
  author: own ? you : assistant,
  content,
  timestamp: at(Number(id)),
  status: 'sent',
  ...more,
})

const config: ConversationConfig = {
  activeConversationId: 'weekend',
  conversations: [
    { id: 'weekend', title: 'Weekend', createdAt: at(0), updatedAt: at(9) },
    { id: 'shopping', title: 'Shopping', createdAt: at(0), updatedAt: at(1) },
  ],
  messages: {
    weekend: [
      message('1', true, 'Where to on Sunday?', { edited: true }),
      message('2', false, 'The coast stays dry:\n\n- **Harbour walk**\n- Lunch by the `lighthouse`\n\n```\n10:30 ferry\n```', {
        reactions: [{ emoji: '🎉', count: 1, userReacted: true }],
      }),
      message('3', true, 'Which ferry?', {
        parentId: '2',
        reactions: [{ emoji: '👍', count: 2, userReacted: false }],
        attachments: [
          { id: 'map', name: 'map.svg', url: '/map.svg', type: 'image/svg+xml' },
          { id: 'times', name: 'times.pdf', url: '/times.pdf', type: 'application/pdf' },
        ],
      }),
      message('4', true, 'Hello?', { status: 'error' }),
      message('5', false, '', { status: 'streaming' }),
    ],
  },
}

type Options = { showConversationList?: boolean; showModeToggle?: boolean; composerToolbar?: boolean; placeholder?: string }

function ReactChat({ config, empty, ...options }: Options & { config: ConversationConfig; empty?: ReactNode }) {
  return <Chat conversation={useConversation(config)} currentUserId="you" emptyState={empty} {...options} />
}

/** React takes the live conversation, Astro what it starts from. The field of React also offers menus while one types. */
const pair = (config: ConversationConfig, options: Options = {}): Pair => ({
  react: <ReactChat config={config} {...options} />,
  astro: <AstroChat config={config} currentUserId="you" {...options} />,
  except: 'textarea, [data-rfr-attachments]',
})

export default pair(config)

export const threads = pair({ ...config, threadingMode: 'panel' })

export const plain = pair({}, { showConversationList: false, showModeToggle: false, composerToolbar: false })
