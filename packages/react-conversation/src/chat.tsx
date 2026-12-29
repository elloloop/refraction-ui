import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'
import {
  formatTimestamp,
  formatRelativeTime,
  threadAttachmentStyles,
  threadAuthorStyles,
  threadAvatarImageStyles,
  threadAvatarInitialStyles,
  threadAvatarStyles,
  threadContentStyles,
  threadEditedStyles,
  threadIconPaths,
  threadIconStyles,
  threadReactionVariants,
  threadReactionsStyles,
  threadTimestampStyles,
} from '@refraction-ui/thread-view'
import {
  selectMainTimeline,
  selectThreadMessages,
  getReplyCount,
  getQuoteSnippet,
  findMessage,
  rootIdOf,
  conversationActionVariants,
  conversationActionsVariants,
  conversationAttachmentLinkStyles,
  conversationAttachmentsStyles,
  conversationBubbleStyles,
  conversationButtonVariants,
  conversationEditFieldStyles,
  conversationEmojiButtonStyles,
  conversationEmojiMenuStyles,
  conversationEmptyStyles,
  conversationEntryButtonVariants,
  conversationEntryDateStyles,
  conversationEntryDeleteStyles,
  conversationEntryStyles,
  conversationErrorStyles,
  conversationHeaderStyles,
  conversationIconButtonVariants,
  conversationIconPaths,
  conversationImageStyles,
  conversationListStyles,
  conversationMainStyles,
  conversationMarkdownStyles,
  conversationMessageHeaderVariants,
  conversationMessageVariants,
  conversationMessagesStyles,
  conversationMessageListStyles,
  conversationModeOptionVariants,
  conversationModeStyles,
  conversationOwnColumnVariants,
  conversationQuoteStyles,
  conversationRepliesStyles,
  conversationStyles,
  conversationTargetStyles,
  conversationTextButtonStyles,
  conversationThreadStyles,
  conversationTitleStyles,
  conversationTypingDotStyles,
  conversationTypingStyles,
  type ChatMessage,
  type MessageAttachment,
  type ThreadingMode,
} from '@refraction-ui/conversation'
import { Composer, type SlashCommand, type Mention } from './composer.js'
import type { UseConversationResult } from './use-conversation.js'

const h = React.createElement

const QUICK_EMOJIS = ['👍', '❤️', '😂', '🎉', '👀', '🙏']

/** One of the drawn icons, in the colour of the text beside it. */
function Icon({ path, className }: { path: string; className?: string }) {
  return h(
    'svg',
    {
      viewBox: '0 0 24 24',
      fill: 'none',
      stroke: 'currentColor',
      strokeWidth: 2,
      strokeLinecap: 'round',
      strokeLinejoin: 'round',
      className,
      'aria-hidden': true,
    },
    h('path', { d: path }),
  )
}

export interface ChatProps {
  conversation: UseConversationResult
  showConversationList?: boolean
  showModeToggle?: boolean
  placeholder?: string
  currentUserId?: string
  emptyState?: React.ReactNode
  className?: string
  // composer extras
  slashCommands?: SlashCommand[]
  mentions?: Mention[] | ((query: string) => Mention[] | Promise<Mention[]>)
  onSlashCommand?: (cmd: SlashCommand) => void
  emojiArtwork?: boolean
  twemojiBaseUrl?: string
  composerToolbar?: boolean
}

function Avatar({ name, avatarUrl }: { name: string; avatarUrl?: string }) {
  return h(
    'div',
    { className: threadAvatarStyles },
    avatarUrl
      ? h('img', { src: avatarUrl, alt: name, className: threadAvatarImageStyles })
      : h('span', { className: threadAvatarInitialStyles }, (name.charAt(0) || '?').toUpperCase()),
  )
}

function TypingDots() {
  return h(
    'div',
    { className: conversationTypingStyles, role: 'status', 'aria-label': 'Assistant is typing' },
    ...[0, 150, 300].map((delay) =>
      h('span', {
        key: delay,
        className: conversationTypingDotStyles,
        style: { animationDelay: `${delay}ms` },
      }),
    ),
  )
}

function Attachments({ attachments }: { attachments: MessageAttachment[] }) {
  return h(
    'div',
    { className: conversationAttachmentsStyles },
    ...attachments.map((a) =>
      a.type.startsWith('image/')
        ? h('img', { key: a.id, src: a.url, alt: a.name, className: conversationImageStyles })
        : h(
            'a',
            {
              key: a.id,
              href: a.url,
              target: '_blank',
              rel: 'noreferrer',
              className: cn(threadAttachmentStyles, conversationAttachmentLinkStyles),
            },
            h(Icon, { path: threadIconPaths.attachment, className: threadIconStyles }),
            h('span', { className: 'min-w-0 truncate' }, a.name),
          ),
    ),
  )
}

function MessageBody({ message, emojiArtwork, twemojiBaseUrl }: { message: ChatMessage; emojiArtwork?: boolean; twemojiBaseUrl?: string }) {
  if (message.status === 'streaming' && message.content === '') return h(TypingDots)
  return h(
    React.Fragment,
    null,
    message.content
      ? h(MarkdownRenderer, { content: message.content, lineBreaks: true, size: 'sm', className: conversationMarkdownStyles, emojiArtwork, twemojiBaseUrl })
      : null,
    message.attachments && message.attachments.length > 0 ? h(Attachments, { attachments: message.attachments }) : null,
  )
}

function Reactions({ message, onReact, align }: { message: ChatMessage; onReact: (e: string) => void; align: 'start' | 'end' }) {
  if (!message.reactions || message.reactions.length === 0) return null
  return h(
    'div',
    { className: cn(threadReactionsStyles, align === 'end' && 'justify-end') },
    ...message.reactions.map((r) =>
      h(
        'button',
        {
          key: r.emoji,
          type: 'button',
          'aria-pressed': r.userReacted,
          onClick: () => onReact(r.emoji),
          className: threadReactionVariants({ reacted: r.userReacted ? 'true' : 'false' }),
        },
        `${r.emoji} ${r.count}`,
      ),
    ),
  )
}

function QuotedParent({ parent, onClick }: { parent: ChatMessage; onClick: () => void }) {
  return h(
    'button',
    { type: 'button', onClick, className: conversationQuoteStyles },
    h('span', { dir: 'auto', className: 'shrink-0 font-medium' }, parent.author.name),
    h('span', { className: 'min-w-0 truncate' }, getQuoteSnippet(parent.content)),
  )
}

function MessageActions({
  message,
  conversation,
  isOwn,
  onEdit,
}: {
  message: ChatMessage
  conversation: UseConversationResult
  isOwn: boolean
  onEdit: () => void
}) {
  const { replyTo, deleteMessage, react } = conversation
  const [picking, setPicking] = React.useState(false)
  const rootRef = React.useRef<HTMLDivElement>(null)
  const reactRef = React.useRef<HTMLButtonElement>(null)

  // A press anywhere else closes the emoji.
  React.useEffect(() => {
    if (!picking) return
    const onPointerDown = (e: PointerEvent) => {
      if (!rootRef.current?.contains(e.target as Node)) setPicking(false)
    }
    document.addEventListener('pointerdown', onPointerDown)
    return () => document.removeEventListener('pointerdown', onPointerDown)
  }, [picking])

  // The button that had the focus is gone, so the focus goes back to React.
  function close() {
    setPicking(false)
    reactRef.current?.focus()
  }

  return h(
    'div',
    {
      ref: rootRef,
      className: conversationActionsVariants({ own: isOwn ? 'true' : 'false', open: picking ? 'true' : 'false' }),
      onKeyDown: (e: React.KeyboardEvent) => {
        if (picking && e.key === 'Escape') {
          e.stopPropagation()
          close()
        }
      },
      onBlur: (e: React.FocusEvent) => {
        if (e.relatedTarget && !e.currentTarget.contains(e.relatedTarget as Node)) setPicking(false)
      },
    },
    // Reply targets this specific message but groups under the originating root.
    h('button', { type: 'button', className: conversationActionVariants(), onClick: () => replyTo(message.id) }, 'Reply'),
    h(
      'button',
      { ref: reactRef, type: 'button', className: conversationActionVariants(), 'aria-expanded': picking, onClick: () => setPicking((v) => !v) },
      'React',
    ),
    picking
      ? h(
          'div',
          // Others' messages stand at the start of the line, so their emojis open
          // towards the end; hung from the end they would be cut off.
          { className: cn(conversationEmojiMenuStyles, !isOwn && 'start-0 end-auto'), role: 'group', 'aria-label': 'Add a reaction' },
          ...QUICK_EMOJIS.map((emoji) =>
            h(
              'button',
              {
                key: emoji,
                type: 'button',
                className: conversationEmojiButtonStyles,
                onClick: () => {
                  react(message.id, emoji)
                  close()
                },
              },
              emoji,
            ),
          ),
        )
      : null,
    isOwn ? h('button', { type: 'button', className: conversationActionVariants(), onClick: onEdit }, 'Edit') : null,
    isOwn
      ? h('button', { type: 'button', className: conversationActionVariants({ tone: 'destructive' }), onClick: () => deleteMessage(message.id) }, 'Delete')
      : null,
  )
}

function EditField({ message, conversation, onDone }: { message: ChatMessage; conversation: UseConversationResult; onDone: () => void }) {
  const [draft, setDraft] = React.useState(message.content)
  function save() {
    const t = draft.trim()
    if (t && t !== message.content) conversation.editMessage(message.id, t)
    onDone()
  }
  return h(
    'div',
    { className: 'w-full' },
    h('textarea', {
      className: conversationEditFieldStyles,
      value: draft,
      autoFocus: true,
      'aria-label': 'Edit message',
      onChange: (e: React.ChangeEvent<HTMLTextAreaElement>) => setDraft(e.target.value),
      onKeyDown: (e: React.KeyboardEvent) => {
        // Enter chooses a word while one is being composed.
        if (e.nativeEvent.isComposing) return
        if (e.key === 'Enter' && !e.shiftKey) {
          e.preventDefault()
          save()
        }
        if (e.key === 'Escape') onDone()
      },
    }),
    h(
      'div',
      { className: 'mt-2 flex justify-end gap-2' },
      h('button', { type: 'button', className: conversationButtonVariants({ variant: 'ghost', size: 'xs' }), onClick: onDone }, 'Cancel'),
      h('button', { type: 'button', className: conversationButtonVariants({ size: 'xs' }), onClick: save }, 'Save'),
    ),
  )
}

function MessageRow({
  message,
  conversation,
  currentUserId,
  showThreadAffordance,
  quotedParent,
  emojiArtwork,
  twemojiBaseUrl,
}: {
  message: ChatMessage
  conversation: UseConversationResult
  currentUserId?: string
  showThreadAffordance: boolean
  quotedParent?: ChatMessage
  emojiArtwork?: boolean
  twemojiBaseUrl?: string
}) {
  const { state, react, openThread } = conversation
  const [editing, setEditing] = React.useState(false)

  const isUser = currentUserId ? message.author.id === currentUserId : message.role === 'user'
  const own = isUser ? 'true' : 'false'
  const replyCount = getReplyCount(state.messages, message.id)
  const body = h(MessageBody, { message, emojiArtwork, twemojiBaseUrl })

  const header = h(
    'div',
    { className: conversationMessageHeaderVariants({ own }) },
    h('span', { dir: 'auto', className: threadAuthorStyles }, message.author.name),
    h('span', { className: threadTimestampStyles, title: message.timestamp.toISOString() }, formatTimestamp(message.timestamp)),
    message.edited ? h('span', { className: threadEditedStyles }, '(edited)') : null,
    h(MessageActions, { message, conversation, isOwn: isUser, onEdit: () => setEditing(true) }),
  )

  const inner = h(
    React.Fragment,
    null,
    quotedParent ? h(QuotedParent, { parent: quotedParent, onClick: () => openThread(rootIdOf(state.messages, quotedParent.id)) }) : null,
    editing
      ? h(EditField, { message, conversation, onDone: () => setEditing(false) })
      : isUser
        ? h('div', { className: conversationBubbleStyles }, body)
        : body,
    message.status === 'error' ? h('div', { className: conversationErrorStyles, role: 'alert' }, message.error ?? 'Failed to send.') : null,
    h(Reactions, { message, onReact: (e: string) => react(message.id, e), align: isUser ? 'end' : 'start' }),
    showThreadAffordance && replyCount > 0
      ? h(
          'button',
          { type: 'button', className: conversationRepliesStyles, onClick: () => openThread(message.id) },
          h(Icon, { path: threadIconPaths.reply, className: threadIconStyles }),
          `${replyCount} ${replyCount === 1 ? 'reply' : 'replies'}`,
        )
      : null,
  )

  return h(
    'div',
    {
      className: conversationMessageVariants({ own }),
      role: 'article',
      'aria-label': `Message from ${message.author.name}`,
      'data-message-id': message.id,
    },
    // Assistant / system: full-width flat row with avatar + name. User: right-aligned bubble column.
    isUser
      ? h(React.Fragment, null, header, h('div', { className: conversationOwnColumnVariants({ editing: editing ? 'true' : 'false' }) }, inner))
      : h(
          React.Fragment,
          null,
          h(Avatar, { name: message.author.name, avatarUrl: message.author.avatarUrl }),
          h('div', { className: threadContentStyles }, header, inner),
        ),
  )
}

function ConversationSidebar({ conversation }: { conversation: UseConversationResult }) {
  const { state, newConversation, selectConversation, deleteConversation } = conversation
  return h(
    'aside',
    { className: conversationListStyles, 'aria-label': 'Conversations' },
    h(
      'button',
      { type: 'button', className: cn('mb-1.5 w-full', conversationButtonVariants()), onClick: () => newConversation() },
      '+ New chat',
    ),
    ...state.conversations.map((conv) => {
      const current = conv.id === state.activeConversationId
      return h(
        'div',
        { key: conv.id, className: conversationEntryStyles },
        h(
          'button',
          {
            type: 'button',
            'aria-current': current ? 'true' : undefined,
            onClick: () => selectConversation(conv.id),
            className: conversationEntryButtonVariants({ current: current ? 'true' : 'false' }),
          },
          // It reads its own way and stands at the start of the list.
          h('span', { dir: 'auto', className: 'w-full truncate ltr:text-left rtl:text-right' }, conv.title),
          h('span', { className: conversationEntryDateStyles }, formatRelativeTime(conv.updatedAt)),
        ),
        h(
          'button',
          {
            type: 'button',
            className: cn(conversationIconButtonVariants({ size: 'xs' }), conversationEntryDeleteStyles),
            'aria-label': `Delete ${conv.title}`,
            onClick: () => deleteConversation(conv.id),
          },
          h(Icon, { path: conversationIconPaths.close }),
        ),
      )
    }),
  )
}

function ThreadPanel({ conversation, currentUserId, composer, emojiArtwork, twemojiBaseUrl }: { conversation: UseConversationResult; currentUserId?: string; composer: React.ReactNode; emojiArtwork?: boolean; twemojiBaseUrl?: string }) {
  const { state } = conversation
  const rootId = state.openThreadRootId
  if (!rootId) return null
  const messages = selectThreadMessages(state.messages, rootId)
  // Hint when the next reply targets a specific mid-thread message rather than the root.
  const target = state.replyTarget && state.replyTarget !== rootId ? findMessage(state.messages, state.replyTarget) : undefined
  return h(
    'aside',
    { className: conversationThreadStyles, 'aria-label': 'Thread' },
    h(
      'div',
      { className: conversationHeaderStyles },
      h(
        'span',
        { dir: 'auto', className: conversationTitleStyles },
        messages.length === 1 ? 'Thread' : `Thread · ${messages.length - 1} ${messages.length === 2 ? 'reply' : 'replies'}`,
      ),
      h(
        'button',
        { type: 'button', className: conversationIconButtonVariants(), 'aria-label': 'Close thread', onClick: () => conversation.closeThread() },
        h(Icon, { path: conversationIconPaths.close }),
      ),
    ),
    h(
      'div',
      { className: conversationMessagesStyles },
      h(
        'div',
        { className: conversationMessageListStyles },
        ...messages.map((m) => h(MessageRow, { key: m.id, message: m, conversation, currentUserId, emojiArtwork, twemojiBaseUrl, showThreadAffordance: false })),
      ),
    ),
    target
      ? h(
          'div',
          { className: conversationTargetStyles },
          h(Icon, { path: conversationIconPaths.answer, className: threadIconStyles }),
          h('span', { className: 'min-w-0 flex-1 truncate' }, `Replying to ${target.author.name}`),
          h('button', { type: 'button', className: conversationTextButtonStyles, onClick: () => conversation.openThread(rootId) }, 'Reply to thread instead'),
        )
      : null,
    composer,
  )
}

function ModeToggle({ conversation }: { conversation: UseConversationResult }) {
  const { state, setThreadingMode } = conversation
  const opt = (mode: ThreadingMode, label: string) =>
    h(
      'button',
      {
        type: 'button',
        'aria-pressed': state.threadingMode === mode,
        onClick: () => setThreadingMode(mode),
        className: conversationModeOptionVariants({ chosen: state.threadingMode === mode ? 'true' : 'false' }),
      },
      label,
    )
  return h(
    'div',
    { className: conversationModeStyles, role: 'group', 'aria-label': 'Threading mode' },
    opt('inline', 'Inline'),
    opt('panel', 'Threads'),
  )
}

/**
 * Chat — batteries-included composite over `useConversation()`:
 * conversation sidebar + main timeline + rich composer + thread side panel.
 * Hybrid layout: assistant replies full-width, user messages in a right-aligned
 * bubble. Markdown/code/gifs, reactions, edit/delete, streaming, and a composer
 * with `/` commands, `@` mentions, `:` emoji, and a formatting toolbar.
 */
export const Chat = React.forwardRef<HTMLDivElement, ChatProps>(
  function Chat({ conversation, showConversationList = true, showModeToggle = true, placeholder, currentUserId, emptyState, className, slashCommands, mentions, onSlashCommand, composerToolbar = true, emojiArtwork = false, twemojiBaseUrl }: ChatProps, ref) {
  const { state, sendMessage } = conversation
  const timeline = selectMainTimeline(state.messages, state.threadingMode)
  const activeConv = state.conversations.find((c) => c.id === state.activeConversationId)
  const busy = state.status === 'sending' || state.status === 'streaming'
  const error = state.status === 'error' ? state.error : null
  const onRetry = () => void conversation.retryLast()

  const mainComposer = h(Composer, {
    placeholder,
    busy,
    error,
    onRetry,
    slashCommands,
    mentions,
    onSlashCommand,
    toolbar: composerToolbar,
    onSubmit: (content: string, atts?: MessageAttachment[]) => void sendMessage(content, { attachments: atts }),
    onStop: () => conversation.stop(),
  })

  const threadComposer = state.openThreadRootId
    ? h(Composer, {
        // A reply that is half written belongs to its own thread.
        key: state.openThreadRootId,
        placeholder: 'Reply…',
        busy,
        error,
        onRetry,
        slashCommands,
        mentions,
        onSlashCommand,
        toolbar: composerToolbar,
        onSubmit: (content: string, atts?: MessageAttachment[]) =>
          void sendMessage(content, { replyTo: state.replyTarget ?? state.openThreadRootId!, attachments: atts }),
        onStop: () => conversation.stop(),
      })
    : null

  const body =
    timeline.length === 0
      ? h('div', { className: conversationEmptyStyles }, emptyState ?? 'No messages yet. Say hello 👋')
      : h(
          'div',
          { className: conversationMessagesStyles },
          h(
            'div',
            { className: conversationMessageListStyles },
            ...timeline.map((m) =>
              h(MessageRow, {
                key: m.id,
                message: m,
                conversation,
                currentUserId,
                emojiArtwork,
                twemojiBaseUrl,
                // Show the "N replies" count on originating messages in BOTH modes.
                showThreadAffordance: true,
                // Inline: quote the specific message replied to (falls back to the root).
                quotedParent: state.threadingMode === 'inline' && m.parentId ? findMessage(state.messages, m.replyToId ?? m.parentId) : undefined,
              }),
            ),
          ),
        )

  return h(
    'div',
    { ref, className: cn(conversationStyles, className) },
    showConversationList ? h(ConversationSidebar, { conversation }) : null,
    h(
      'div',
      { className: conversationMainStyles },
      h(
        'div',
        { className: conversationHeaderStyles },
        h('span', { dir: 'auto', className: conversationTitleStyles }, activeConv?.title ?? 'Chat'),
        showModeToggle ? h(ModeToggle, { conversation }) : null,
      ),
      body,
      mainComposer,
    ),
    h(ThreadPanel, { conversation, currentUserId, composer: threadComposer, emojiArtwork, twemojiBaseUrl }),
  )
  },
)
