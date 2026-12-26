import {
  resolveFileCardKind,
  sanitizeFileCardHref,
  segmentFileCardGraphemes,
  type FileKind,
} from '@refraction-ui/file-card'

/** How far a message of the reader's own has come. */
export type ChatMessageStatus = 'sending' | 'sent' | 'delivered' | 'read' | 'failed'

/** What a screen reader says for each. */
export const CHAT_MESSAGE_STATUS_LABELS: Record<ChatMessageStatus, string> = {
  sending: 'Sending',
  sent: 'Sent',
  delivered: 'Delivered',
  read: 'Read',
  failed: 'Not sent',
}

/** A picture, a video, a sound or another file of a message. */
export interface ChatAttachment {
  id: string
  name: string
  /** Where it is. Without an address that is safe to open, it is shown only. */
  url: string
  /** Its MIME type, as `image/png`. */
  type: string
  /** Its size in bytes. */
  size?: number
}

/** How an attachment is shown. */
export type ChatAttachmentKind = 'image' | 'video' | 'audio' | 'file'

export function getChatAttachmentKind({ type }: Pick<ChatAttachment, 'type'>): ChatAttachmentKind {
  const kind = /^(image|video|audio)\//.exec(type)?.[1]
  return (kind as ChatAttachmentKind | undefined) ?? 'file'
}

/** What kind of file it is, for its icon. */
export function getChatFileKind({ name, type }: Pick<ChatAttachment, 'name' | 'type'>): FileKind {
  return resolveFileCardKind({ name, mimeType: type })
}

/** The address an attachment opens at, or nothing where that is not safe. */
export function getChatAttachmentHref(url: string): string | undefined {
  return sanitizeFileCardHref(url)
}

/** The address of a picture: that of a link, or the picture itself as `data:`. */
export function getChatImageSrc(url: string): string | undefined {
  return /^data:image\//i.test(url) ? url : sanitizeFileCardHref(url)
}

/** How many pictures there are at most in a bubble. The last one says how many more there are. */
export const CHAT_MEDIA_SHOWN = 4

/** The most emoji that are shown large, without a bubble. */
const LONE_EMOJI = 3

/** Longer than three of the longest emoji, so that a long message is not taken apart for nothing. */
const LONE_EMOJI_LENGTH = 128

/** One character as a person sees it, drawn as an emoji: a flag, a keycap, or a picture. */
const EMOJI =
  /^(?:\p{Regional_Indicator}{2}$|[0-9#*]\uFE0F?\u20E3$|\p{Emoji_Presentation}|\p{Extended_Pictographic}(?:\uFE0F|\p{Emoji_Modifier}))/u

/** The emoji of a message that is one to three of them and nothing else. */
export function getLoneEmoji(text: string): string[] | undefined {
  if (text.length > LONE_EMOJI_LENGTH) return undefined
  const characters = segmentFileCardGraphemes(text).filter((character) => character.trim())
  if (!characters.length || characters.length > LONE_EMOJI) return undefined
  return characters.every((character) => EMOJI.test(character)) ? characters : undefined
}

/** The time of a message on the reader's clock: `09:05`. */
export function formatChatTime(date: Date): string {
  return [date.getHours(), date.getMinutes()].map((part) => String(part).padStart(2, '0')).join(':')
}

/**
 * A drawn sticker as the address of a picture. A sticker can come with somebody
 * else's message, and as a picture nothing in it can run.
 */
export function getStickerSrc(svg: string): string {
  const drawing = /\sxmlns=/.test(svg) ? svg : svg.replace(/<svg\b/, '<svg xmlns="http://www.w3.org/2000/svg"')
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(drawing)}`
}

/** A drawn sticker that moves by itself, held still. */
export function holdStickerStill(svg: string): string {
  return svg.replace(/<\/?(?:animate\w*|set)\b[^<>]*>/g, '')
}
