import { generateId } from '@refraction-ui/shared'

export interface MessageReaction {
  emoji: string
  count: number
  userReacted: boolean
}

export interface MessageAttachment {
  id: string
  name: string
  /** The name links here when `getAttachmentHref` accepts it. */
  url: string
  /** Its MIME type. An `image/…` that can be opened is shown as a picture. */
  type: string
  /** In bytes; shown beside the name. */
  size?: number
}

export interface MessageData {
  /** Unique message ID */
  id: string
  /** Author display info */
  author: {
    id: string
    name: string
    avatarUrl?: string
  }
  /** Message content (can contain markdown) */
  content: string
  /** Message timestamp */
  timestamp: Date
  /** Reactions on this message */
  reactions?: MessageReaction[]
  /** Threaded replies. They are folded away until the reader opens them. */
  replies?: MessageData[]
  /** File attachments */
  attachments?: MessageAttachment[]
  /** Whether this message has been edited */
  edited?: boolean
}

export interface ThreadViewProps {
  /** Messages to display */
  messages: MessageData[]
  /** Called when a reply is sent. Without it there is no Reply button. */
  onReply?: (messageId: string, content: string) => void
  /** Called when a reaction is pressed. Without it the reactions are shown only. */
  onReact?: (messageId: string, emoji: string) => void
  /** Current user ID (for highlighting own messages) */
  currentUserId?: string
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
}

export interface ThreadViewState {
  messages: MessageData[]
  replyingTo: string | null
}

export interface ThreadViewAPI {
  /** Current state */
  state: ThreadViewState
  /** Start replying to a message */
  startReply(messageId: string): void
  /** Cancel reply */
  cancelReply(): void
  /** Send a reply */
  reply(messageId: string, content: string): void
  /** Toggle a reaction on a message */
  react(messageId: string, emoji: string): void
  /** Format a timestamp for display */
  formatTimestamp(date: Date): string
  /** Format relative time (e.g., "2 minutes ago") */
  formatRelativeTime(date: Date): string
  /** ARIA props for the thread container */
  ariaProps: Record<string, string | number | boolean>
  /** Get ARIA props for a message */
  getMessageAriaProps(message: MessageData): Record<string, string | number | boolean>
  /** ARIA props of a reaction: a toggle button, or a picture where nobody listens. */
  getReactionAriaProps(reaction: MessageReaction): Record<string, string | number | boolean>
  /** ARIA props of the button that shows and hides the answers with `repliesId`. */
  getRepliesAriaProps(open: boolean, repliesId: string): Record<string, string | number | boolean>
  /** Get ARIA props for a reply button */
  getReplyButtonAriaProps(messageId: string): Record<string, string | number | boolean>
  /** Generated IDs */
  ids: {
    thread: string
    label: string
  }
}

/** Schemes an attachment may be opened with. */
const ATTACHMENT_PROTOCOLS: readonly string[] = ['http:', 'https:']

/** Stands for the page's own address, which a server does not know. */
const OWN_ORIGIN = 'https://own-origin.invalid'

/** An attachment opens beside the conversation, and cannot reach back into it. */
export const threadAttachmentLinkProps = { target: '_blank', rel: 'noopener noreferrer' } as const

/** Spoken after the name of an attachment that is a link. */
export const threadAttachmentNewTabLabel = '(opens in a new tab)'

/**
 * The address an attachment links to: http, https, or one of the page's own
 * site (`/files/a.pdf`). `undefined` for every other scheme (`javascript:`,
 * `data:`, …), and for an empty address or a bare `#…`, which is the page itself.
 */
export function getAttachmentHref(url: string | undefined): string | undefined {
  const address = url?.trim()
  if (!address || address.startsWith('#')) return undefined
  try {
    // Parsed as a browser does, so `java\nscript:` is seen for what it is.
    return ATTACHMENT_PROTOCOLS.includes(new URL(address, OWN_ORIGIN).protocol) ? address : undefined
  } catch {
    return undefined
  }
}

/** Whether an attachment is a picture, which is shown as one. */
export function isImageAttachment(attachment: MessageAttachment): boolean {
  return /^image\//.test(attachment.type)
}

export function formatTimestamp(date: Date): string {
  const hours = date.getHours()
  const minutes = date.getMinutes()
  const ampm = hours >= 12 ? 'PM' : 'AM'
  const displayHours = hours % 12 || 12
  const displayMinutes = minutes < 10 ? `0${minutes}` : `${minutes}`
  return `${displayHours}:${displayMinutes} ${ampm}`
}

export function formatRelativeTime(date: Date, now?: Date): string {
  const reference = now ?? new Date()
  const diffMs = reference.getTime() - date.getTime()
  const diffSeconds = Math.floor(diffMs / 1000)
  const diffMinutes = Math.floor(diffSeconds / 60)
  const diffHours = Math.floor(diffMinutes / 60)
  const diffDays = Math.floor(diffHours / 24)

  if (diffSeconds < 60) return 'just now'
  if (diffMinutes < 60) return `${diffMinutes} minute${diffMinutes === 1 ? '' : 's'} ago`
  if (diffHours < 24) return `${diffHours} hour${diffHours === 1 ? '' : 's'} ago`
  if (diffDays < 7) return `${diffDays} day${diffDays === 1 ? '' : 's'} ago`

  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })
}

/** The words of the button that opens the answers. */
export function formatReplyCount(count: number): string {
  return `${count} ${count === 1 ? 'reply' : 'replies'}`
}

function findMessage(messages: MessageData[], id: string): MessageData | undefined {
  for (const message of messages) {
    const found = message.id === id ? message : findMessage(message.replies ?? [], id)
    if (found) return found
  }
  return undefined
}

export function createThreadView(props: ThreadViewProps): ThreadViewAPI {
  const { messages, onReply, onReact, currentUserId } = props

  let replyingTo: string | null = null

  const threadId = props.idPrefix ? `${props.idPrefix}-thread` : generateId('rfr-thread')
  const labelId = props.idPrefix ? `${props.idPrefix}-label` : generateId('rfr-thread-label')

  function startReply(messageId: string): void {
    replyingTo = messageId
  }

  function cancelReply(): void {
    replyingTo = null
  }

  function reply(messageId: string, content: string): void {
    onReply?.(messageId, content)
    replyingTo = null
  }

  function react(messageId: string, emoji: string): void {
    onReact?.(messageId, emoji)
  }

  const ariaProps: Record<string, string | number | boolean> = {
    role: 'log',
    'aria-label': 'Message thread',
    'aria-live': 'polite',
    id: threadId,
  }

  function getMessageAriaProps(message: MessageData): Record<string, string | number | boolean> {
    const isOwn = currentUserId && message.author.id === currentUserId
    return {
      role: 'article',
      'aria-label': `Message from ${message.author.name}${isOwn ? ' (you)' : ''} at ${formatTimestamp(message.timestamp)}`,
    }
  }

  function getReactionAriaProps(reaction: MessageReaction): Record<string, string | number | boolean> {
    const label = `${reaction.emoji} ${reaction.count} ${reaction.count === 1 ? 'reaction' : 'reactions'}`
    if (onReact) return { 'aria-pressed': reaction.userReacted, 'aria-label': label }
    return { role: 'img', 'aria-label': `${label}${reaction.userReacted ? ', you reacted' : ''}` }
  }

  function getRepliesAriaProps(open: boolean, repliesId: string): Record<string, string | number | boolean> {
    // While they are hidden there is nothing for it to point at.
    return open ? { 'aria-expanded': true, 'aria-controls': repliesId } : { 'aria-expanded': false }
  }

  function getReplyButtonAriaProps(messageId: string): Record<string, string | number | boolean> {
    return {
      role: 'button',
      'aria-label': `Reply to ${findMessage(messages, messageId)?.author.name ?? 'message'}`,
    }
  }

  return {
    state: {
      messages,
      get replyingTo() { return replyingTo },
    },
    startReply,
    cancelReply,
    reply,
    react,
    formatTimestamp,
    formatRelativeTime,
    ariaProps,
    getMessageAriaProps,
    getReactionAriaProps,
    getRepliesAriaProps,
    getReplyButtonAriaProps,
    ids: {
      thread: threadId,
      label: labelId,
    },
  }
}
