import { ChatBubbleExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const renderImage = {
  name: 'renderImage',
  type: '(attachment: ChatAttachment) => ReactNode',
  description:
    'Draws a picture, or that of a video, in place of the one at its `url`: with the image component of your framework, or one that sends a token.',
}

const chatBubbleProps = [
  {
    name: 'text',
    type: 'string',
    description:
      'What was written. Below attachments it is their caption. One to three emoji and nothing else are shown large, without a bubble.',
  },
  {
    name: 'attachments',
    type: 'ChatAttachment[]',
    description: 'Pictures, videos, sounds and other files, above the text.',
  },
  {
    name: 'sticker',
    type: 'StickerItem',
    description: 'A sticker, as `EmojiPicker` hands it over. It takes the place of the text and the attachments.',
  },
  {
    name: 'stickerRenderer',
    type: '(sticker: StickerItem) => ReactNode',
    description: 'Draws the sticker, for one that needs a player of its own.',
  },
  {
    name: 'outgoing',
    type: 'boolean',
    default: 'false',
    description: 'Whether the message is the reader’s own: in the primary color, at the end of the line.',
  },
  {
    name: 'authorName',
    type: 'string',
    description: 'Who wrote it, above the message. For groups.',
  },
  {
    name: 'createdAt',
    type: 'Date',
    description: 'When it was written, shown as the time on the reader’s clock.',
  },
  {
    name: 'status',
    type: "'sending' | 'sent' | 'delivered' | 'read' | 'failed'",
    description: 'How far the reader’s own message has come. It is not shown on the messages of others.',
  },
  {
    name: 'onAttachmentClick',
    type: '(attachment: ChatAttachment, event: MouseEvent) => void',
    description:
      'Called when an attachment is pressed. Call `event.preventDefault()` to open it yourself in place of a new tab. With it, more than four pictures are shown as four and a number.',
  },
  renderImage,
  {
    name: 'maxWidth',
    type: 'number | string',
    default: '320',
    description: 'How wide the bubble gets, in pixels or as a CSS length. It is never wider than its place.',
  },
  {
    name: 'emojiArtwork',
    type: 'boolean',
    default: 'false',
    description: 'Draws emoji that are sent alone as moving pictures. They come over the network.',
  },
  {
    name: 'twemojiBaseUrl',
    type: 'string',
    description: 'Where the still pictures of those emoji are, to serve them yourself.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of the line the message stands in.',
  },
]

const attachmentProps = [
  { name: 'id', type: 'string', description: 'Tells it apart from the others of the message.' },
  { name: 'name', type: 'string', description: 'The name of the file. Screen readers say it for a picture, a video and a sound.' },
  {
    name: 'url',
    type: 'string',
    description: 'Where it is. An address that is not safe to open, such as `javascript:`, is not made a link.',
  },
  { name: 'type', type: 'string', description: 'Its MIME type, which decides how it is shown.' },
  { name: 'size', type: 'number', description: 'Its size in bytes.' },
]

const viewProps = [
  { name: 'attachment', type: 'ChatAttachment', description: 'The attachment to show.' },
  {
    name: 'onClick',
    type: '(attachment: ChatAttachment, event: MouseEvent) => void',
    description: 'Called when it is pressed, as `onAttachmentClick` of a bubble.',
  },
  renderImage,
  {
    name: 'maxWidth',
    type: 'number | string',
    default: '320',
    description: 'How wide a picture or a video is, where there is room. A sound or a file is as wide as its name.',
  },
  {
    name: 'onFilledBubble',
    type: 'boolean',
    default: 'false',
    description: 'Whether it lies on a bubble in the primary color, whose text color it then follows.',
  },
]

const usageCode = `import { ChatBubble, type ChatAttachment, type ChatMessageStatus } from '@refraction-ui/react'

type Message = {
  id: string
  userId: string
  author: string
  text: string
  attachments: ChatAttachment[]
  sentAt: Date
  status: ChatMessageStatus
}

export function Messages({ messages, me }: { messages: Message[]; me: string }) {
  return messages.map((message) => (
    <ChatBubble
      key={message.id}
      outgoing={message.userId === me}
      authorName={message.userId === me ? undefined : message.author}
      text={message.text}
      attachments={message.attachments}
      createdAt={message.sentAt}
      status={message.status}
    />
  ))
}`

const openCode = `<ChatBubble
  attachments={message.attachments}
  onAttachmentClick={(attachment, event) => {
    if (!attachment.type.startsWith('image/')) return // opens in a new tab
    event.preventDefault()
    showInViewer(attachment)
  }}
/>`

const brandCode = `/* Both sides, once for the whole app or on any element around the messages. */
:root {
  --rfr-chat-bubble-radius: 1.25rem;
  --rfr-chat-bubble-radius-tail: 1.25rem;
  --rfr-chat-bubble-padding-x: 1rem;
  --rfr-chat-bubble-font-size: 0.9375rem;
}

/* Only the reader's own messages. */
[data-outgoing] {
  --rfr-chat-bubble-bg: hsl(var(--foreground));
  --rfr-chat-bubble-fg: hsl(var(--background));
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function ChatBubblePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Chat Bubble</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          One message between people: its words, pictures and files, when it was sent and whether it
          has been read.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <ChatBubbleExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          List one bubble for each message. For a team&apos;s channel, with faces and actions, there is{' '}
          <code className={code}>MessageRow</code>, and for a whole conversation with a place to write,{' '}
          <code className={code}>Chat</code>.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Attachments</h2>
        <p className="text-sm text-muted-foreground">
          Its type decides how an attachment is shown. Pictures and videos come first and reach close
          to the edge; sounds and files follow, one below the other.
        </p>
        <ChatBubbleExamples section="attachments" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Open them yourself</h2>
        <p className="text-sm text-muted-foreground">
          An attachment opens in a new tab. Give <code className={code}>onAttachmentClick</code> to show
          it in a viewer of your own. Of many pictures the bubble then shows four, and how many more
          there are.
        </p>
        <ChatBubbleExamples section="open" />
        <CodeBlock frameworks={{ react: openCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Emoji and stickers</h2>
        <p className="text-sm text-muted-foreground">
          One, two or three emoji on their own stand large and without a bubble, and so does a sticker.
        </p>
        <ChatBubbleExamples section="large" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 ps-5 text-sm text-muted-foreground">
          <li>How far a message has come is said in words, as &quot;Read&quot; or &quot;Not sent&quot;.</li>
          <li>
            Attachments are links, or buttons where only your app can open them. The Tab key reaches each
            of them, and a link says that it opens in a new tab.
          </li>
          <li>A picture, a video and a sound are named by the name of their file, so give it one that says what it is.</li>
          <li>A drawn sticker holds still for people who asked for less motion.</li>
          <li>
            Color and side alone say whose message it is. Where several people write, give each message
            of others its <code className={code}>authorName</code>.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, the corners, the spacing and the sizes are custom properties. The ones you leave out
          follow your theme; <code className={code}>chatBubbleTokens</code> lists them all. Set one on{' '}
          <code className={code}>[data-outgoing]</code> for the reader&apos;s own messages only.
        </p>
        <ChatBubbleExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={chatBubbleProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ChatAttachment</h2>
        <PropsTable props={attachmentProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ChatAttachmentView</h2>
        <p className="text-sm text-muted-foreground">One attachment as a bubble shows it, for a place of your own.</p>
        <PropsTable props={viewProps} />
      </section>
    </div>
  )
}
