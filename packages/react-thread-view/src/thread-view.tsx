import * as React from 'react'
import {
  createThreadView,
  threadContainerStyles,
  threadMessageStyles,
  threadAvatarStyles,
  threadAvatarImageStyles,
  threadAvatarInitialStyles,
  threadContentStyles,
  threadHeaderStyles,
  threadAuthorStyles,
  threadTimestampStyles,
  threadBodyStyles,
  threadReactionsStyles,
  threadReactionVariants,
  threadReplyIndicatorStyles,
  threadIconStyles,
  threadIconPaths,
  threadActionsStyles,
  threadReplyButtonStyles,
  threadAttachmentStyles,
  threadAttachmentLinkStyles,
  threadAttachmentLinkProps,
  threadAttachmentNewTabLabel,
  getAttachmentHref,
  threadEditedStyles,
  type MessageAttachment,
  type MessageData,
  type MessageReaction,
} from '@refraction-ui/thread-view'
import { cn } from '@refraction-ui/shared'

export interface ThreadViewProps {
  messages: MessageData[]
  /**
   * Called when Reply is pressed on a message, with its id. Where the reply is
   * written is the page's own, so `content` is empty.
   */
  onReply?: (messageId: string, content: string) => void
  onReact?: (messageId: string, emoji: string) => void
  /**
   * Called when a linked attachment is clicked. Call `event.preventDefault()`
   * to open it yourself instead of in a new tab.
   */
  onAttachmentClick?: (
    attachment: MessageAttachment,
    event: React.MouseEvent<HTMLAnchorElement>,
  ) => void
  currentUserId?: string
  className?: string
}

/** Decorative: the words beside it say the same. */
function ThreadIcon({ name }: { name: keyof typeof threadIconPaths }) {
  return React.createElement(
    'svg',
    {
      viewBox: '0 0 24 24',
      className: threadIconStyles,
      fill: 'none',
      stroke: 'currentColor',
      strokeWidth: 2,
      strokeLinecap: 'round',
      strokeLinejoin: 'round',
      'aria-hidden': true,
    },
    React.createElement('path', { d: threadIconPaths[name] }),
  )
}

/** A link when the attachment has an address that is safe to open, its name otherwise. */
function Attachment({
  attachment,
  onClick,
}: {
  attachment: MessageAttachment
  onClick: ThreadViewProps['onAttachmentClick']
}) {
  const href = getAttachmentHref(attachment.url)
  const icon = React.createElement(ThreadIcon, { name: 'attachment' })
  const name = React.createElement('span', { className: 'truncate' }, attachment.name)
  if (!href) return React.createElement('div', { className: threadAttachmentStyles }, icon, name)
  return React.createElement(
    'a',
    {
      ...threadAttachmentLinkProps,
      href,
      className: cn(threadAttachmentStyles, threadAttachmentLinkStyles),
      onClick: onClick && ((event: React.MouseEvent<HTMLAnchorElement>) => onClick(attachment, event)),
    },
    icon,
    name,
    React.createElement('span', { className: 'sr-only' }, threadAttachmentNewTabLabel),
  )
}

function MessageComponent({
  message,
  api,
  onAttachmentClick,
}: {
  message: MessageData
  api: ReturnType<typeof createThreadView>
  onAttachmentClick: ThreadViewProps['onAttachmentClick']
}) {
  return React.createElement(
    'div',
    { className: threadMessageStyles, ...api.getMessageAriaProps(message) },
    // Avatar
    React.createElement(
      'div',
      { className: threadAvatarStyles },
      message.author.avatarUrl
        ? React.createElement('img', {
            src: message.author.avatarUrl,
            alt: message.author.name,
            className: threadAvatarImageStyles,
          })
        : React.createElement('span', { className: threadAvatarInitialStyles }, message.author.name.charAt(0).toUpperCase()),
    ),
    // Content
    React.createElement(
      'div',
      { className: threadContentStyles },
      React.createElement(
        'div',
        { className: threadHeaderStyles },
        React.createElement('span', { className: threadAuthorStyles }, message.author.name),
        React.createElement(
          'span',
          { className: threadTimestampStyles },
          api.formatTimestamp(message.timestamp),
        ),
        message.edited &&
          React.createElement('span', { className: threadEditedStyles }, '(edited)'),
      ),
      React.createElement('div', { className: threadBodyStyles }, message.content),
      // Attachments
      message.attachments &&
        message.attachments.map((attachment) =>
          React.createElement(Attachment, {
            key: attachment.id,
            attachment,
            onClick: onAttachmentClick,
          }),
        ),
      // Reactions
      message.reactions &&
        message.reactions.length > 0 &&
        React.createElement(
          'div',
          { className: threadReactionsStyles },
          message.reactions.map((reaction, i) =>
            React.createElement(
              'button',
              {
                key: `${reaction.emoji}-${i}`,
                type: 'button',
                className: threadReactionVariants({
                  reacted: reaction.userReacted ? 'true' : 'false',
                }),
                'aria-pressed': reaction.userReacted,
                onClick: () => api.react(message.id, reaction.emoji),
              },
              `${reaction.emoji} ${reaction.count}`,
            ),
          ),
        ),
      // Reply indicator
      message.replies &&
        message.replies.length > 0 &&
        React.createElement(
          'div',
          { className: threadReplyIndicatorStyles },
          React.createElement(ThreadIcon, { name: 'reply' }),
          `${message.replies.length} ${message.replies.length === 1 ? 'reply' : 'replies'}`,
        ),
      // Actions (reply button)
      React.createElement(
        'div',
        { className: threadActionsStyles },
        React.createElement(
          'button',
          {
            type: 'button',
            className: threadReplyButtonStyles,
            onClick: () => api.reply(message.id, ''),
            ...api.getReplyButtonAriaProps(message.id),
          },
          'Reply',
        ),
      ),
    ),
  )
}

export const ThreadView = React.forwardRef<HTMLDivElement, ThreadViewProps>(
  function ThreadView({ messages, onReply, onReact, onAttachmentClick, currentUserId, className }, ref) {
  const idPrefix = `rfr-thread-${React.useId()}`
  const api = createThreadView({ messages, onReply, onReact, currentUserId, idPrefix })

  return React.createElement(
    'div',
    { ref, ...api.ariaProps, className: cn(threadContainerStyles, className) },
    messages.map((message) =>
      React.createElement(MessageComponent, {
        key: message.id,
        message,
        api,
        onAttachmentClick,
      }),
    ),
  )
  },
)
