import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import { EmojiGlyph } from '@refraction-ui/react-emoji-glyph'
import type { StickerItem } from '@refraction-ui/emoji-picker'
import {
  CHAT_MESSAGE_STATUS_LABELS,
  chatBubbleAuthorVariants,
  chatBubbleEmojiVariants,
  chatBubbleFooterPillStyles,
  chatBubbleFooterVariants,
  chatBubbleRowVariants,
  chatBubbleStatusVariants,
  chatBubbleStickerStyles,
  chatBubbleTextStyles,
  chatBubbleVariants,
  formatChatTime,
  getChatImageSrc,
  getLoneEmoji,
  getStickerSrc,
  holdStickerStill,
  type ChatAttachment,
  type ChatMessageStatus,
} from '@refraction-ui/chat-bubble'
import {
  ChatAttachments,
  hasMedia,
  Icon,
  type ChatAttachmentClick,
  type ChatImageRenderer,
} from './chat-attachment.js'

export interface ChatBubbleProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children'> {
  /** What was written. Below attachments, it is their caption. One to three emoji alone are shown large, without a bubble. */
  text?: string
  /** Pictures, videos, sounds and other files, above the text. */
  attachments?: ChatAttachment[]
  /** A sticker, shown large and without a bubble in place of the text and the attachments. */
  sticker?: StickerItem
  /** Draws the sticker, for one that needs a player of its own. */
  stickerRenderer?: (sticker: StickerItem) => React.ReactNode
  /** Whether the message is the reader's own: in the primary colour at the end of the line, and not in a quiet one at its start. */
  outgoing?: boolean
  /** Who wrote it, above the message. */
  authorName?: string
  /** When it was written, below the message. */
  createdAt?: Date
  /** How far it has come, shown beside the time of the reader's own message. */
  status?: ChatMessageStatus
  /** Draws a picture, or that of a video, in place of the one at its `url`. */
  renderImage?: ChatImageRenderer
  /**
   * Called when an attachment is pressed. Without it, an attachment opens in a
   * new tab; call `event.preventDefault()` to open it yourself instead. With it,
   * more than four pictures are shown as four and a number.
   */
  onAttachmentClick?: ChatAttachmentClick
  /** How wide the bubble gets, in pixels or as a CSS length. Default `320`. */
  maxWidth?: number | string
  /** Draws emoji that are sent alone as moving pictures, which come over the network. */
  emojiArtwork?: boolean
  /** Where the still pictures of those emoji are, in place of the public address. */
  twemojiBaseUrl?: string
}

/** The time and, on the reader's own message, how far it has come. */
function Footer({ createdAt, status, filled, className }: { createdAt?: Date; status?: ChatMessageStatus; filled: boolean; className?: string }) {
  const outgoing = filled ? 'true' : 'false'
  return (
    <span className={cn(chatBubbleFooterVariants({ outgoing }), className)}>
      {createdAt && (
        <time dateTime={createdAt.toISOString()} suppressHydrationWarning>
          {formatChatTime(createdAt)}
        </time>
      )}
      {status && (
        <Icon
          name={status}
          label={CHAT_MESSAGE_STATUS_LABELS[status]}
          className={chatBubbleStatusVariants({ status, outgoing })}
        />
      )}
    </span>
  )
}

function StickerPicture({ sticker }: { sticker: StickerItem }) {
  if (sticker.kind === 'svg') {
    const still = holdStickerStill(sticker.source)
    return (
      <picture className="contents">
        {still !== sticker.source && (
          <source media="(prefers-reduced-motion: reduce)" srcSet={getStickerSrc(still)} />
        )}
        <img src={getStickerSrc(sticker.source)} alt={sticker.label} draggable={false} />
      </picture>
    )
  }
  const src = sticker.kind === 'image' || /^(?:https?:|data:)/i.test(sticker.source) ? getChatImageSrc(sticker.source) : undefined
  return src ? <img src={src} alt={sticker.label} loading="lazy" draggable={false} /> : <>{sticker.label}</>
}

/**
 * One message of a chat: what was written, with pictures, videos, sounds and
 * files, the writer's name, the time, and how far it has come. A sticker, or one
 * to three emoji alone, stands large and without a bubble.
 *
 * List one for each message; a whole conversation with a place to write is `Chat`.
 */
export const ChatBubble = React.forwardRef<HTMLDivElement, ChatBubbleProps>(function ChatBubble(
  {
    text = '',
    attachments = [],
    sticker,
    stickerRenderer,
    outgoing = false,
    authorName,
    createdAt,
    status,
    renderImage,
    onAttachmentClick,
    maxWidth = 320,
    emojiArtwork = false,
    twemojiBaseUrl,
    className,
    ...props
  },
  ref,
) {
  const side = outgoing ? 'true' : 'false'
  const shownStatus = outgoing ? status : undefined
  const footer = createdAt || shownStatus ? { createdAt, status: shownStatus } : undefined
  const emoji = attachments.length ? undefined : getLoneEmoji(text)

  let large: React.ReactNode
  if (sticker) {
    large = (
      <div className={chatBubbleStickerStyles}>
        {stickerRenderer ? stickerRenderer(sticker) : <StickerPicture sticker={sticker} />}
      </div>
    )
  } else if (emoji) {
    large = (
      <div className={chatBubbleEmojiVariants({ count: emoji.length as 1 | 2 | 3 })}>
        {emojiArtwork ? (
          <>
            <span className="sr-only">{emoji.join('')}</span>
            {emoji.map((one, i) => (
              <EmojiGlyph key={i} emoji={one} twemojiBaseUrl={twemojiBaseUrl} />
            ))}
          </>
        ) : (
          emoji.join('')
        )}
      </div>
    )
  }

  let message: React.ReactNode
  if (large) {
    message = (
      <div className={cn('flex min-w-0 flex-col', outgoing ? 'items-end' : 'items-start')}>
        {large}
        {footer && (
          <div className={chatBubbleFooterPillStyles}>
            <Footer {...footer} filled={false} />
          </div>
        )}
      </div>
    )
  } else {
    const media = hasMedia(attachments)
    // Pictures come close to the edge; the words keep the distance they have in every other bubble.
    const words = media && 'px-2'
    message = (
      <div
        className={chatBubbleVariants({ outgoing: side, media: media ? 'true' : 'false' })}
        style={{ maxWidth: `min(100%, ${typeof maxWidth === 'number' ? `${maxWidth}px` : maxWidth})` }}
      >
        {authorName && (
          <div className={cn(chatBubbleAuthorVariants({ outgoing: side }), words, media && 'pt-0.5', attachments.length > 0 && 'pb-1')}>
            {authorName}
          </div>
        )}
        {attachments.length > 0 ? (
          <>
            <ChatAttachments
              attachments={attachments}
              renderImage={renderImage}
              onAttachmentClick={onAttachmentClick}
              onFilledBubble={outgoing}
            />
            {text && <div className={cn(chatBubbleTextStyles, 'pt-1.5', words, media && !footer && 'pb-1')}>{text}</div>}
            {footer && <Footer {...footer} filled={outgoing} className={cn('self-end pt-0.5', words, media && 'pb-0.5')} />}
          </>
        ) : (
          // Beside a short message, below a long one.
          <div className="flex min-w-0 flex-wrap items-end justify-end gap-x-2">
            {text && <div className={chatBubbleTextStyles}>{text}</div>}
            {footer && <Footer {...footer} filled={outgoing} />}
          </div>
        )}
      </div>
    )
  }

  return (
    <div
      ref={ref}
      {...props}
      data-outgoing={outgoing || undefined}
      className={cn(chatBubbleRowVariants({ outgoing: side }), className)}
    >
      {message}
    </div>
  )
})
