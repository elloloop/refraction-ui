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
  threadRepliesToggleStyles,
  threadRepliesIconVariants,
  threadRepliesVariants,
  threadIconStyles,
  threadIconPaths,
  threadActionsStyles,
  threadReplyButtonStyles,
  threadAttachmentStyles,
  threadAttachmentLinkStyles,
  threadAttachmentImageLinkStyles,
  threadAttachmentImageStyles,
  threadAttachmentSizeStyles,
  threadAttachmentLinkProps,
  threadAttachmentNewTabLabel,
  getAttachmentHref,
  formatReplyCount,
  isImageAttachment,
  threadEditedStyles,
  type MessageAttachment,
  type MessageData,
} from '@refraction-ui/thread-view'
import { cn, formatBytes } from '@refraction-ui/shared'

export interface ThreadViewProps {
  messages: MessageData[]
  /**
   * Called when Reply is pressed on a message, with its id. Where the reply is
   * written is the page's own, so `content` is empty. Without it there is no
   * Reply button.
   */
  onReply?: (messageId: string, content: string) => void
  /** Called when a reaction is pressed. Without it the reactions are shown only. */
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
function ThreadIcon({
  name,
  className = threadIconStyles,
}: {
  name: keyof typeof threadIconPaths
  className?: string
}) {
  return React.createElement(
    'svg',
    {
      viewBox: '0 0 24 24',
      className,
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
  const isImage = isImageAttachment(attachment)
  const size = formatBytes(attachment.size)
  const file = [
    React.createElement(ThreadIcon, { key: 'icon', name: 'attachment' }),
    React.createElement('span', { key: 'name', className: 'truncate' }, attachment.name),
    size && React.createElement('span', { key: 'size', className: threadAttachmentSizeStyles }, size),
  ]
  if (!href) return React.createElement('div', { className: threadAttachmentStyles }, file)
  return React.createElement(
    'a',
    {
      ...threadAttachmentLinkProps,
      href,
      className: isImage
        ? threadAttachmentImageLinkStyles
        : cn(threadAttachmentStyles, threadAttachmentLinkStyles),
      onClick: onClick && ((event: React.MouseEvent<HTMLAnchorElement>) => onClick(attachment, event)),
    },
    isImage
      ? React.createElement('img', {
          src: href,
          alt: attachment.name,
          loading: 'lazy',
          className: threadAttachmentImageStyles,
        })
      : file,
    React.createElement('span', { className: 'sr-only' }, threadAttachmentNewTabLabel),
  )
}

function MessageComponent({
  message,
  api,
  canReact,
  canReply,
  nested = false,
  onAttachmentClick,
}: {
  message: MessageData
  api: ReturnType<typeof createThreadView>
  canReact: boolean
  canReply: boolean
  /** Whether this is an answer already. */
  nested?: boolean
  onAttachmentClick: ThreadViewProps['onAttachmentClick']
}): React.ReactElement {
  const [open, setOpen] = React.useState(false)
  const [brokenAvatar, setBrokenAvatar] = React.useState<string>()
  const repliesId = `rfr-thread-replies-${React.useId()}`
  const replies = message.replies ?? []

  const row = React.createElement(
    'div',
    { className: threadMessageStyles, ...api.getMessageAriaProps(message) },
    // Avatar
    React.createElement(
      'div',
      { className: threadAvatarStyles },
      message.author.avatarUrl && message.author.avatarUrl !== brokenAvatar
        ? React.createElement('img', {
            src: message.author.avatarUrl,
            alt: message.author.name,
            className: threadAvatarImageStyles,
            // The initial stands in for a picture that does not load.
            onError: () => setBrokenAvatar(message.author.avatarUrl),
          })
        : React.createElement('span', { className: threadAvatarInitialStyles }, Array.from(message.author.name)[0]?.toUpperCase()),
    ),
    // Content
    React.createElement(
      'div',
      { className: threadContentStyles },
      React.createElement(
        'div',
        { className: threadHeaderStyles },
        // A name reads in its own direction, whichever way the thread does.
        React.createElement('span', { className: threadAuthorStyles, dir: 'auto' }, message.author.name),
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
              canReact ? 'button' : 'span',
              {
                key: `${reaction.emoji}-${i}`,
                className: threadReactionVariants({
                  reacted: reaction.userReacted ? 'true' : 'false',
                  interactive: canReact ? 'true' : 'false',
                }),
                ...api.getReactionAriaProps(reaction),
                ...(canReact && {
                  type: 'button',
                  onClick: () => api.react(message.id, reaction.emoji),
                }),
              },
              reaction.count > 0 ? `${reaction.emoji} ${reaction.count}` : reaction.emoji,
            ),
          ),
        ),
      // The button that shows the replies
      replies.length > 0 &&
        React.createElement(
          'button',
          {
            type: 'button',
            className: threadRepliesToggleStyles,
            ...api.getRepliesAriaProps(open, repliesId),
            onClick: () => setOpen((shown) => !shown),
          },
          formatReplyCount(replies.length),
          React.createElement(ThreadIcon, {
            name: 'replies',
            className: threadRepliesIconVariants({ open: open ? 'true' : 'false' }),
          }),
        ),
      // Actions (reply button)
      canReply &&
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

  return React.createElement(
    React.Fragment,
    null,
    row,
    open &&
      replies.length > 0 &&
      React.createElement(
        'div',
        { id: repliesId, className: threadRepliesVariants({ nested: nested ? 'true' : 'false' }) },
        replies.map((reply) =>
          React.createElement(MessageComponent, {
            key: reply.id,
            message: reply,
            api,
            canReact,
            canReply,
            nested: true,
            onAttachmentClick,
          }),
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
        canReact: onReact !== undefined,
        canReply: onReply !== undefined,
        onAttachmentClick,
      }),
    ),
  )
  },
)
