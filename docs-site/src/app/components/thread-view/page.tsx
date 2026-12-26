import { ThreadViewExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const threadViewProps = [
  {
    name: 'messages',
    type: 'MessageData[]',
    description:
      'The thread to render. Each message has an `author`, `content` and `timestamp`, and may have `reactions`, `replies`, `attachments` and `edited`. The replies are folded away until the reader opens them. An attachment links to its `url`, in a new tab, when that is http, https or an address of your own site; otherwise only its name shows. One with an `image/…` type is shown as a picture, and any other with its `size` in bytes.',
  },
  {
    name: 'currentUserId',
    type: 'string',
    description: 'Id of the person reading. A screen reader hears “(you)” after the name on their own messages.',
  },
  {
    name: 'onReply',
    type: '(messageId: string, content: string) => void',
    description:
      'Called when Reply is pressed on a message. Open your composer from it: `content` is empty, as the thread has no field of its own. Without it there is no Reply button.',
  },
  {
    name: 'onReact',
    type: '(messageId: string, emoji: string) => void',
    description: 'Called when a reaction is pressed, to add or take back your own. Update `messages` in answer. Without it the reactions are shown only.',
  },
  {
    name: 'onAttachmentClick',
    type: '(attachment: MessageAttachment, event: React.MouseEvent<HTMLAnchorElement>) => void',
    description:
      'Called when a linked attachment is clicked. Call `event.preventDefault()` to open the file yourself.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the thread container.',
  },
]

const usageCode = `import { ThreadView, type MessageData } from '@refraction-ui/react'

const messages: MessageData[] = [
  {
    id: 'm1',
    author: { id: 'u1', name: 'Grace', avatarUrl: '/people/grace.jpg' },
    content: 'The new map is live.',
    timestamp: new Date(2026, 0, 15, 14, 2),
    reactions: [{ emoji: '🎉', count: 4, userReacted: true }],
  },
]

export function Conversation() {
  return (
    <ThreadView
      messages={messages}
      currentUserId="u2"
      onReact={(id, emoji) => toggleReaction(id, emoji)}
      onReply={(id) => openComposer(id)}
      onAttachmentClick={(attachment, event) => {
        event.preventDefault() // leave it out to open a new tab
        openViewer(attachment)
      }}
    />
  )
}`

const astroUsageCode = `---
import { ThreadView } from '@refraction-ui/astro'

const messages = [
  {
    id: 'm1',
    author: { id: 'u1', name: 'Grace', avatarUrl: '/people/grace.jpg' },
    content: 'The new map is live.',
    timestamp: new Date(2026, 0, 15, 14, 2),
    reactions: [{ emoji: '🎉', count: 4, userReacted: true }],
  },
]
---

<!-- canReact={false} and canReply={false} leave out what your page does not listen to. -->
<ThreadView messages={messages} currentUserId="u2" id="thread" />

<script>
  const thread = document.getElementById('thread')
  thread?.addEventListener('react', (event) => {
    const { messageId, emoji } = (event as CustomEvent).detail
    toggleReaction(messageId, emoji)
  })
  thread?.addEventListener('reply', (event) => {
    openComposer((event as CustomEvent).detail.messageId)
  })
  thread?.addEventListener('attachment', (event) => {
    event.preventDefault() // leave it out to open a new tab
    openViewer((event as CustomEvent).detail.href)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around a thread. */
:root {
  --rfr-thread-view-font-size: 1rem;
  --rfr-thread-view-line-height: 1.5rem;
  --rfr-thread-view-bg-hover: hsl(var(--accent));
  --rfr-thread-view-avatar-size: 2.75rem;
  --rfr-avatar-radius: 0.75rem; /* every avatar, not only those in a thread */
  --rfr-thread-view-reaction-radius: 0.5rem;
  --rfr-thread-view-reaction-bg-pressed: hsl(var(--primary));
  --rfr-thread-view-reaction-fg-pressed: hsl(var(--primary-foreground));
}`

export default function ThreadViewPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Thread View</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A conversation, one message under the other: who wrote it and when, reactions, files and
          the replies.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Press a reaction to add yours, and the number of replies to read them. Point at a message, or move to it with Tab, to find Reply.
        </p>
        <ThreadViewExamples section="default" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it your own</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner, line, shadow and size of messages, reactions, attachments and the
          Reply button is a custom property. What you do not set follows the theme.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={threadViewProps} />
      </section>
    </div>
  )
}
