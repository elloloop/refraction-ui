'use client'

import {
  Chat,
  MessageList,
  useConversation,
  type ChatMessage,
  type ChatTransport,
  type ConversationConfig,
  type MessageListItem,
} from '@refraction-ui/react-conversation'
import { siteFolder } from '../site-files'

interface ConversationExamplesProps {
  section: 'basic' | 'list'
}

const me = { id: 'me', name: 'You' }
const assistant = { id: 'assistant', name: 'Assistant' }

const answer = [
  'No model runs behind this page, so this answer was written beforehand. It arrives word by word, the way yours will:',
  '',
  '```ts',
  'async *send() {',
  "  yield { delta: 'One word ' }",
  "  yield { delta: 'after another.' }",
  '}',
  '```',
  '',
  'Answer in a thread, add a reaction, or edit what you wrote.',
].join('\n')

/** Stands in for a backend: it streams the same answer to every message. */
const transport: ChatTransport = {
  name: 'docs',
  async *send() {
    for (const word of answer.split(/(\s+)/)) {
      await new Promise((resolve) => setTimeout(resolve, 25))
      yield { delta: word }
    }
  },
}

// Fixed times: the clock would write other words on the server than in the browser.
const t = (minutes: number) => new Date(Date.UTC(2026, 0, 15, 12, 0, 0) - minutes * 60_000)

const say = (
  conversationId: string,
  id: string,
  author: typeof me,
  minutes: number,
  content: string,
  more?: Partial<ChatMessage>,
): ChatMessage => ({
  id,
  conversationId,
  role: author === me ? 'user' : 'assistant',
  author,
  content,
  timestamp: t(minutes),
  status: 'sent',
  ...more,
})

const config: ConversationConfig = {
  currentUser: me,
  assistant,
  transport,
  activeConversationId: 'search',
  conversations: [
    { id: 'search', title: 'Email about the new search', createdAt: t(10), updatedAt: t(5) },
    { id: 'interview', title: 'Questions for the interview', createdAt: t(152), updatedAt: t(150) },
    { id: 'pricing', title: 'A shorter pricing page', createdAt: t(1602), updatedAt: t(1600) },
    { id: 'chart', title: 'Which chart shows this best?', createdAt: t(4302), updatedAt: t(4300) },
  ],
  messages: {
    search: [
      say('search', 'm1', me, 8, 'We ship on **Thursday** and the new search is 🔥. Can you turn my notes into a short email?'),
      say(
        'search',
        'm2',
        assistant,
        7,
        [
          '**Search finds more from Thursday**',
          '',
          '- Results arrive while you type',
          '- A spelling mistake no longer matters',
          '- `Ctrl K` opens it from everywhere',
          '',
          'Reply to this email if something is missing.',
        ].join('\n'),
        { reactions: [{ emoji: '🎉', count: 1, userReacted: true }] },
      ),
      say('search', 'm3', me, 5, 'Good. Please put the shortcut first.', { parentId: 'm2' }),
    ],
    interview: [
      say('interview', 'm4', me, 152, 'Three questions about working in a team, please.'),
      say(
        'interview',
        'm5',
        assistant,
        150,
        [
          '1. When did a colleague last change your mind?',
          '2. What do you do when a plan no longer fits?',
          '3. Which feedback helped you most?',
        ].join('\n'),
      ),
    ],
    pricing: [
      say('pricing', 'm6', me, 1602, 'What can go from the pricing page?'),
      say('pricing', 'm7', assistant, 1600, 'The second table: it repeats the first one. Keep the three plans and the questions below them.'),
    ],
    chart: [
      say('chart', 'm8', me, 4302, 'Sales of five shops over a year. Which chart?'),
      say('chart', 'm9', assistant, 4300, 'A line for each shop. Give each line its name at the end, so nobody has to look at a legend.'),
    ],
  },
}

function BasicExample() {
  const conversation = useConversation(config)
  return (
    <div className="h-[38rem]">
      <Chat conversation={conversation} currentUserId="me" emojiArtwork twemojiBaseUrl={siteFolder('emoji')} />
    </div>
  )
}

const order: MessageListItem[] = [
  { id: 'joined', role: 'system', content: 'You are talking to the shop' },
  { id: 'question', role: 'user', content: 'Where is my order?', createdAt: new Date(2026, 0, 12, 9, 41) },
  {
    id: 'answer',
    role: 'assistant',
    authorName: 'Nora',
    content: 'It left this morning and arrives tomorrow before noon.',
    createdAt: new Date(2026, 0, 12, 9, 42),
  },
]

function ListExample() {
  return (
    <div className="max-h-96 overflow-y-auto rounded-lg border">
      <MessageList messages={order} isLoading aria-label="Messages" />
    </div>
  )
}

export function ConversationExamples({ section }: ConversationExamplesProps) {
  return section === 'list' ? <ListExample /> : <BasicExample />
}
