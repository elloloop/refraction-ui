import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import { ChatAttachmentView, type ChatAttachment } from '@refraction-ui/react-chat-bubble'
import {
  chatBubbleAuthorVariants,
  chatBubbleFooterVariants,
  chatBubbleTextStyles,
  chatBubbleVariants,
  formatChatTime,
} from '@refraction-ui/chat-bubble'
import {
  conversationLineAvatarVariants,
  conversationLinePartVariants,
  conversationLinesStyles,
  conversationLineVariants,
  conversationNoticeStyles,
  conversationTypingDotStyles,
  conversationTypingLineStyles,
  type ChatRole,
} from '@refraction-ui/conversation'

/** One message of a `MessageList`. */
export interface MessageListItem {
  id: string
  /** What was written, as plain text. */
  content?: string
  /** Who wrote it: the reader (`user`), the other side (`assistant`), or the app itself (`system`). */
  role: ChatRole
  /** When it was written, shown as the time below the bubble. */
  createdAt?: Date
  /** A picture of the writer, beside the bubble. */
  avatar?: React.ReactNode
  /** The writer's name, above the bubble. */
  authorName?: string
  /** Content of your own, in place of `content` and `attachments`. It may take the whole line. */
  customContent?: React.ReactNode
  /** Files, below the text. */
  attachments?: ChatAttachment[]
}

export interface MessageListProps extends Omit<React.HTMLAttributes<HTMLUListElement>, 'children'> {
  /** The messages, the oldest first. */
  messages: MessageListItem[]
  /** Shown in place of the list while there are no messages. */
  emptyState?: React.ReactNode
  /** Draws a message, in place of its bubble. */
  renderMessage?: (message: MessageListItem) => React.ReactNode
  /** Whether an answer is on its way. Default `false`. */
  isLoading?: boolean
  /** Shown while an answer is on its way, in place of the bubble with dots. */
  typingIndicator?: React.ReactNode
}

function Message({ message }: { message: MessageListItem }) {
  const { content = '', role, createdAt, avatar, authorName, customContent, attachments = [] } = message
  const reader = role === 'user'
  const own = reader ? 'true' : 'false'
  const custom = customContent !== undefined && customContent !== null
  return (
    <div className={conversationLineVariants({ own, custom: custom ? 'true' : 'false' })}>
      {avatar && <div className={conversationLineAvatarVariants({ own })}>{avatar}</div>}
      {authorName && (
        <div className={cn(conversationLinePartVariants({ own, part: 'name' }), chatBubbleAuthorVariants())}>{authorName}</div>
      )}
      {/* Marked here and not on the line: the name and the time lie on the page, in its colours. */}
      <div
        data-outgoing={reader || undefined}
        className={cn(conversationLinePartVariants({ own }), chatBubbleVariants({ outgoing: own }))}
      >
        {custom ? (
          customContent
        ) : (
          <div className="flex min-w-0 flex-col items-start gap-2">
            {content && <div className={chatBubbleTextStyles}>{content}</div>}
            {attachments.map((attachment) => (
              <ChatAttachmentView key={attachment.id} attachment={attachment} onFilledBubble={reader} />
            ))}
          </div>
        )}
      </div>
      {createdAt && (
        <time
          dateTime={createdAt.toISOString()}
          suppressHydrationWarning
          className={cn(conversationLinePartVariants({ own, part: 'time' }), chatBubbleFooterVariants())}
        >
          {formatChatTime(createdAt)}
        </time>
      )}
    </div>
  )
}

function Typing() {
  return (
    <div role="status" aria-label="Typing" className={chatBubbleVariants()}>
      <div className={conversationTypingLineStyles}>
        {[0, 150, 300].map((delay) => (
          <span key={delay} className={conversationTypingDotStyles} style={{ animationDelay: `${delay}ms` }} />
        ))}
      </div>
    </div>
  )
}

/**
 * The messages of a conversation that your app holds: the reader's at the end of
 * the line, the answers at its start, and what the system says in the middle. It
 * is as high as its messages; put it where it can scroll.
 *
 * `Chat` is the whole conversation, with threads, actions and a place to write.
 */
export const MessageList = React.forwardRef<HTMLUListElement, MessageListProps>(function MessageList(
  { messages, emptyState, renderMessage, isLoading = false, typingIndicator, className, ...props },
  ref,
) {
  if (messages.length === 0 && emptyState !== undefined && !isLoading) return <>{emptyState}</>
  return (
    // Without a marker, a list is no list to every browser until it says so.
    <ul ref={ref} role="list" {...props} className={cn(conversationLinesStyles, className)}>
      {messages.map((message) =>
        !renderMessage && message.role === 'system' ? (
          <li key={message.id} className={conversationNoticeStyles}>
            {message.content}
          </li>
        ) : (
          <li key={message.id}>{renderMessage ? renderMessage(message) : <Message message={message} />}</li>
        ),
      )}
      {isLoading && <li>{typingIndicator ?? <Typing />}</li>}
    </ul>
  )
})
