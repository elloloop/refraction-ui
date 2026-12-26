import { ConversationExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const chatProps = [
  { name: 'conversation', type: 'UseConversationResult', description: 'The messages and what can be done with them, from `useConversation()`.' },
  { name: 'currentUserId', type: 'string', description: 'Who is reading. Messages by this person sit on the right, and can be edited and deleted.' },
  { name: 'showConversationList', type: 'boolean', default: 'true', description: 'The list of conversations at the side.' },
  { name: 'showModeToggle', type: 'boolean', default: 'true', description: 'The choice between inline replies and threads, in the header.' },
  { name: 'composerToolbar', type: 'boolean', default: 'true', description: 'The buttons that write markdown.' },
  { name: 'placeholder', type: 'string', default: "'Send a message…'", description: 'What the empty field says.' },
  { name: 'emptyState', type: 'ReactNode', description: 'Shown while a conversation has no messages.' },
  { name: 'slashCommands', type: 'SlashCommand[]', description: 'Commands offered after a `/`.' },
  { name: 'onSlashCommand', type: '(command: SlashCommand) => void', description: 'Called for a command that has no `insertText`.' },
  { name: 'mentions', type: 'Mention[] | ((query: string) => Mention[] | Promise<Mention[]>)', description: 'People offered after an `@`, as a list or a search.' },
  { name: 'emojiArtwork', type: 'boolean', default: 'false', description: 'Draws the emoji of a message the same on every system.' },
  { name: 'twemojiBaseUrl', type: 'string', description: 'Where those pictures are.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const messageListProps = [
  { name: 'messages', type: 'MessageListItem[]', description: 'The messages, the oldest first: `id`, `role` (`user`, `assistant` or `system`), `content`, and, where you have them, `createdAt`, `avatar`, `authorName`, `attachments` and `customContent`.' },
  { name: 'emptyState', type: 'ReactNode', description: 'Shown while there are no messages.' },
  { name: 'renderMessage', type: '(message: MessageListItem) => ReactNode', description: 'Draws a message, in place of its bubble.' },
  { name: 'isLoading', type: 'boolean', default: 'false', description: 'Whether an answer is on its way.' },
  { name: 'typingIndicator', type: 'ReactNode', description: 'Shown while an answer is on its way, in place of the bubble with dots.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const messageListCode = `import { MessageList } from '@refraction-ui/react'

<div className="h-96 overflow-y-auto">
  <MessageList
    aria-label="Messages"
    isLoading
    messages={[
      { id: '1', role: 'system', content: 'You are talking to the shop' },
      { id: '2', role: 'user', content: 'Where is my order?', createdAt: new Date(2026, 0, 12, 9, 41) },
      { id: '3', role: 'assistant', authorName: 'Nora', content: 'It left this morning and arrives tomorrow before noon.' },
    ]}
  />
</div>`

const usageCode = `import { useConversation, Chat, type ChatTransport } from '@refraction-ui/react'

// Your backend. Nothing else in the chat knows about it.
const transport: ChatTransport = {
  name: 'my-api',
  async *send({ message, history, signal }) {
    const res = await fetch('/api/chat', {
      method: 'POST',
      body: JSON.stringify({ message, history }),
      signal,
    })
    const reader = res.body!.pipeThrough(new TextDecoderStream()).getReader()
    for (;;) {
      const { value, done } = await reader.read()
      if (done) break
      yield { delta: value } // each piece appears as it arrives
    }
  },
}

export function MyChat() {
  const conversation = useConversation({ transport, currentUser: { id: 'me', name: 'You' } })
  return (
    <div className="h-dvh">
      <Chat conversation={conversation} currentUserId="me" />
    </div>
  )
}`

const astroCode = `---
import { Chat } from '@refraction-ui/astro'
import { loadChat } from '../lib/chat'

// { conversations, messages, activeConversationId, currentUser }
const config = await loadChat(Astro.params.id)
---

<div class="h-dvh">
  <Chat id="chat" config={config} currentUserId="me" />
</div>

<script>
  // Every action is an event: rfr:send, rfr:reply, rfr:react, rfr:edit-message, …
  document.querySelector('#chat')?.addEventListener('rfr:send', async (event) => {
    await fetch('/api/chat', {
      method: 'POST',
      body: JSON.stringify({ content: event.detail.content }),
    })
    location.reload()
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some chats */
:root {
  --rfr-conversation-bubble-bg: hsl(var(--primary));
  --rfr-conversation-bubble-fg: hsl(var(--primary-foreground));
  --rfr-conversation-bubble-radius: 1.25rem;
  --rfr-conversation-list-width: 18rem;
  --rfr-conversation-composer-radius: 0.5rem;
  --rfr-conversation-send-radius: 0.375rem;
}`

export default function ConversationPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Conversation</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A whole chat: a list of conversations, messages in markdown with reactions and threads, and a field to write
          in. <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">Chat</code> draws it, and your
          backend sits behind a <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">ChatTransport</code>, so
          fetch, server-sent events and a WebSocket all look the same.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Send a message to see an answer stream in. Inline, a reply quotes the message it answers; with Threads, it
          moves out of the way, into a panel of its own.
        </p>
        <ConversationExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Only the messages</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">MessageList</code> draws messages that your app holds, without
          threads, actions or a field: the reader at the end of the line, the answers at its start, and what the system says
          in the middle. Its bubbles are those of <code className="text-xs bg-muted px-1 rounded-sm">ChatBubble</code>, and
          its text is plain text.
        </p>
        <ConversationExamples section="list" />
        <CodeBlock code={messageListCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every color, corner, width and text size is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">conversationTokens</code> lists them all. The parts a chat is made
          of follow the components they come from: the list reads <code className="text-xs bg-muted px-1 rounded-sm">--rfr-nav-*</code>,
          the menus <code className="text-xs bg-muted px-1 rounded-sm">--rfr-menu-*</code>, avatars, reactions and files{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-avatar-*</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-thread-view-*</code>, and the text of a message{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-markdown-renderer-*</code>. The bubbles of a{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MessageList</code> read{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-chat-bubble-*</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">Chat</h3>
        <PropsTable props={chatProps} />
        <h3 className="text-sm font-semibold text-foreground">MessageList</h3>
        <PropsTable props={messageListProps} />
      </section>
    </div>
  )
}
