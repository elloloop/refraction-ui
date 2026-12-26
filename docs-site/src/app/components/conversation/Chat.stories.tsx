import type { ReactNode } from 'react'
import { useEffect, useRef } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Chat,
  Composer,
  MessageList,
  useConversation,
  type ChatMessage,
  type ChatProps,
  type ChatTransport,
  type ConversationConfig,
  type MessageListItem,
} from '@refraction-ui/react-conversation'

const meta: Meta<typeof Chat> = {
  title: 'Chat & AI/Chat',
  component: Chat,
  argTypes: {},
}

export default meta

type Story = StoryObj<typeof Chat>

const me = { id: 'me', name: 'You' }
const bot = { id: 'assistant', name: 'Assistant' }

const streamingTransport: ChatTransport = {
  name: 'mock',
  async *send({ message }) {
    const reply = [
      `Sure — here's an example for **"${message.content.slice(0, 40)}"**:`,
      '',
      '```ts',
      "const greet = (name: string) => `hello, ${name}`",
      "console.log(greet('world'))",
      '```',
    ].join('\n')
    for (const token of reply.split(/(\s+)/)) {
      await new Promise((r) => setTimeout(r, 25))
      yield { delta: token }
    }
  },
}

// Fixed timestamps — deterministic rendering (matches examples.tsx).
const t = (min: number) => new Date(Date.UTC(2026, 0, 15, 12, 0, 0) - min * 60_000)

function say(id: string, author: typeof me, content: string, more: Partial<ChatMessage> = {}): ChatMessage {
  return {
    id,
    conversationId: 'c1',
    role: author === me ? 'user' : 'assistant',
    author,
    content,
    timestamp: t(8),
    status: 'sent',
    ...more,
  }
}

function seed(): ConversationConfig {
  return {
    currentUser: me,
    assistant: bot,
    transport: streamingTransport,
    activeConversationId: 'c1',
    conversations: [{ id: 'c1', title: 'Rendering rich content', createdAt: t(10), updatedAt: t(6) }],
    messages: {
      c1: [
        say('m1', me, 'How do I render **markdown** and `code` in a message?', {
          reactions: [{ emoji: '👍', count: 2, userReacted: false }],
        }),
        say('m2', bot, 'Messages are markdown, so you get code fences:\n\n```js\nfunction add(a, b) { return a + b }\n```', {
          timestamp: t(7),
          reactions: [{ emoji: '🎉', count: 1, userReacted: true }],
        }),
        say('m3', me, 'Perfect — and this is a reply in the thread.', { timestamp: t(6), parentId: 'm2' }),
      ],
    },
  }
}

export const Default: Story = {
  render: (args) => {
    const conversation = useConversation({ ...seed(), threadingMode: 'inline' })
    return (
      <div className="h-[560px]">
        <Chat {...args} conversation={conversation} currentUserId="me" />
      </div>
    )
  },
}

export const PanelThreading: Story = {
  render: (args) => {
    const conversation = useConversation({ ...seed(), threadingMode: 'panel' })
    return (
      <div className="h-[560px]">
        <Chat {...args} conversation={conversation} currentUserId="me" />
      </div>
    )
  },
}

const picture = `data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 160"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#7c93f5"/><stop offset="1" stop-color="#e59bd0"/></linearGradient></defs><rect width="320" height="160" fill="url(#g)"/><circle cx="238" cy="54" r="22" fill="#fff" fill-opacity=".85"/><path d="M0 160 96 78l54 46 40-30 130 66z" fill="#fff" fill-opacity=".55"/></svg>',
)}`

const rich: ConversationConfig = {
  ...seed(),
  conversations: [
    { id: 'c1', title: 'Release notes for the spring update', createdAt: t(10), updatedAt: t(4) },
    { id: 'c2', title: 'Opening hours', createdAt: t(60), updatedAt: t(50) },
  ],
  messages: {
    c1: [
      say('m1', me, 'Can you turn these notes into something I can send?', {
        attachments: [{ id: 'a1', name: 'spring-update-notes-second-draft.pdf', url: '#', type: 'application/pdf' }],
      }),
      say(
        'm2',
        bot,
        [
          '## Spring update',
          '',
          'Three things are new. See the [full list](#) for the rest:',
          '',
          '- **Faster search**, also with a spelling mistake',
          '- Shared folders',
          '- `Ctrl K` opens everything',
          '',
          '> Shared folders keep the rights they had.',
          '',
          '```ts',
          "const update = { name: 'Spring', ready: true }",
          '```',
        ].join('\n'),
        {
          timestamp: t(7),
          edited: true,
          attachments: [{ id: 'a2', name: 'Cover', url: picture, type: 'image/png' }],
          reactions: [
            { emoji: '🎉', count: 3, userReacted: true },
            { emoji: '👀', count: 1, userReacted: false },
          ],
        },
      ),
      say('m3', me, 'Shorter, please, with a [link](#) and `Ctrl K` first.', {
        timestamp: t(6),
        parentId: 'm2',
        reactions: [{ emoji: '👍', count: 1, userReacted: false }],
      }),
    ],
  },
}

function RichChat({ thread, ...props }: Partial<ChatProps> & { thread?: boolean }) {
  const conversation = useConversation({ ...rich, threadingMode: 'inline' })
  const { openThread, replyTo } = conversation
  useEffect(() => {
    if (!thread) return
    openThread('m2')
    replyTo('m3')
    // Once: the thread is open when the picture is taken.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])
  return <Chat {...props} conversation={conversation} currentUserId="me" />
}

/** Presses a button of what it holds, once, as a person would. */
function Pressed({ name, children }: { name: string; children: ReactNode }) {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const buttons = Array.from(ref.current?.querySelectorAll('button') ?? [])
    buttons.find((button) => button.textContent === name)?.click()
  }, [name])
  return <div ref={ref}>{children}</div>
}

function Small({ config, height = 'h-72', ...props }: { config: ConversationConfig; height?: string } & Partial<ChatProps>) {
  const conversation = useConversation(config)
  return (
    <div className={height}>
      <Chat {...props} conversation={conversation} currentUserId="me" showConversationList={false} />
    </div>
  )
}

const only = (...messages: ChatMessage[]): ConversationConfig => ({ ...seed(), messages: { c1: messages } })

const people = [
  { id: 'ada', label: 'Ada', avatarUrl: picture },
  { id: 'grace', label: 'Grace' },
]
const commands = [
  { id: 'summary', label: 'Summary', description: 'In three lines', icon: '≡', insertText: '/summary ' },
  { id: 'translate', label: 'Translate', description: 'Into another language', icon: '文', insertText: '/translate ' },
  { id: 'clear', label: 'Clear', description: 'Start again', icon: '×' },
]

/** Types into the composer once, so that its menu is open. */
function Typed({ text }: { text: string }) {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const field = ref.current?.querySelector('textarea')
    if (!field) return
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')?.set?.call(field, text)
    field.setSelectionRange(text.length, text.length)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  }, [text])
  return <Composer ref={ref} onSubmit={() => {}} slashCommands={commands} mentions={people} />
}

const label = 'text-xs font-medium text-muted-foreground'

export const Everything: Story = {
  render: () => (
    <div className="flex w-[62rem] max-w-full flex-col gap-8">
      <div>
        <p className={`${label} mb-2`}>With the list and an open thread</p>
        <div className="h-[52rem]">
          <RichChat thread />
        </div>
      </div>
      <div className="grid gap-6 md:grid-cols-2">
        <div>
          <p className={`${label} mb-2`}>Empty</p>
          <Small config={{ ...seed(), messages: {} }} />
        </div>
        <div>
          <p className={`${label} mb-2`}>Choosing a reaction</p>
          <Pressed name="React">
            <Small config={only(say('m1', bot, 'The first draft is ready.'))} showModeToggle={false} />
          </Pressed>
        </div>
        <div>
          <p className={`${label} mb-2`}>Editing</p>
          <Pressed name="Edit">
            <Small config={only(say('m1', me, 'Make the title shorter.'))} showModeToggle={false} height="h-96" />
          </Pressed>
        </div>
        <div>
          <p className={`${label} mb-2`}>Not sent, and an answer on its way</p>
          <Small
            config={only(
              say('m1', me, 'https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all', {
                status: 'error',
                error: 'Not sent. Check your connection.',
              }),
              say('m2', bot, '', { timestamp: t(7), status: 'streaming' }),
            )}
            showModeToggle={false}
            height="h-96"
          />
        </div>
        <div>
          <p className={`${label} mb-36`}>Commands</p>
          <Typed text="/" />
        </div>
        <div>
          <p className={`${label} mb-36`}>People</p>
          <Typed text="Ask @" />
        </div>
        <div>
          <p className={`${label} mb-2`}>An error, and an answer on its way</p>
          <Composer busy error="The answer did not arrive. Check your connection, then try again." onRetry={() => {}} onSubmit={() => {}} />
        </div>
        <div className="w-72 max-w-full">
          <p className={`${label} mb-2`}>In a narrow place</p>
          <Composer onSubmit={() => {}} />
        </div>
      </div>
    </div>
  ),
}

export const Branded: Story = {
  render: () => (
    <div
      className="h-[46rem] w-[62rem] max-w-full"
      style={
        {
          '--rfr-conversation-radius': '0px',
          '--rfr-conversation-border': 'hsl(var(--foreground)/0.7)',
          '--rfr-conversation-list-bg': 'hsl(var(--foreground))',
          '--rfr-conversation-list-width': '13rem',
          '--rfr-nav-fg': 'hsl(var(--background)/0.8)',
          '--rfr-nav-fg-hover': 'hsl(var(--background))',
          '--rfr-nav-bg-hover': 'hsl(var(--background)/0.15)',
          '--rfr-nav-bg-current': 'hsl(var(--background))',
          '--rfr-nav-fg-current': 'hsl(var(--foreground))',
          '--rfr-nav-radius': '0px',
          '--rfr-conversation-bubble-bg': 'hsl(var(--foreground))',
          '--rfr-conversation-bubble-fg': 'hsl(var(--background))',
          '--rfr-conversation-bubble-radius': '1.25rem',
          '--rfr-conversation-bubble-radius-tail': '1.25rem',
          '--rfr-conversation-bubble-padding-x': '1rem',
          '--rfr-conversation-composer-radius': '0px',
          '--rfr-conversation-composer-border': 'hsl(var(--foreground)/0.7)',
          '--rfr-conversation-composer-shadow': 'none',
          '--rfr-conversation-send-radius': '0px',
          '--rfr-button-radius': '0px',
          '--rfr-avatar-radius': '0px',
        } as React.CSSProperties
      }
    >
      <RichChat />
    </div>
  ),
}

const face = (name: string) => (
  <span className="flex size-8 items-center justify-center rounded-full bg-accent text-xs font-medium text-accent-foreground">
    {name.charAt(0)}
  </span>
)

const lines: MessageListItem[] = [
  { id: '1', role: 'system', content: 'Nora joined the conversation' },
  { id: '2', role: 'user', content: 'Where is my order?', createdAt: new Date(2026, 0, 12, 9, 41), avatar: face('You') },
  {
    id: '3',
    role: 'assistant',
    authorName: 'Nora',
    avatar: face('Nora'),
    content: 'It left this morning and arrives tomorrow before noon. Here is the slip, and a picture of the parcel as it left us.',
    createdAt: new Date(2026, 0, 12, 9, 42),
    attachments: [
      { id: 'a1', name: 'delivery-slip.pdf', url: '#', type: 'application/pdf', size: 48213 },
      { id: 'a2', name: 'parcel.svg', url: picture, type: 'image/svg+xml' },
    ],
  },
  {
    id: '4',
    role: 'user',
    content: 'https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all',
    attachments: [{ id: 'a3', name: 'address.txt', url: '#', type: 'text/plain', size: 210 }],
  },
  {
    id: '5',
    role: 'assistant',
    customContent: (
      <div className="grid w-full grid-cols-3 gap-4">
        <span>Packed</span>
        <span>On its way</span>
        <span className="opacity-60">Delivered</span>
      </div>
    ),
  },
]

export const Messages: Story = {
  render: () => (
    <div className="flex w-[62rem] max-w-full flex-col gap-8">
      <MessageList messages={lines} isLoading aria-label="Messages" />
      <div className="grid gap-6 md:grid-cols-2">
        <div dir="rtl">
          <MessageList messages={lines.slice(0, 3)} aria-label="Messages from right to left" />
        </div>
        <div className="w-72 max-w-full">
          <MessageList messages={lines.slice(1, 4)} aria-label="Messages in a narrow place" />
        </div>
        <MessageList messages={[]} emptyState={<p className="p-4 text-sm text-muted-foreground">Say hello</p>} />
        <div
          style={
            {
              '--rfr-conversation-gap': '0.5rem',
              '--rfr-conversation-bubble-max-width': '16rem',
              '--rfr-conversation-notice-bg': 'transparent',
              '--rfr-conversation-notice-font-size': 'var(--font-size-sm,0.875rem)',
              '--rfr-chat-bubble-radius': '0px',
              '--rfr-chat-bubble-radius-tail': '0px',
            } as React.CSSProperties
          }
        >
          <MessageList messages={lines.slice(0, 3)} aria-label="Messages in the look of a brand" />
        </div>
      </div>
    </div>
  ),
}
