import * as React from 'react'
import { cn, formatBytes } from '@refraction-ui/shared'
import { FileCardKindIcon } from '@refraction-ui/react-file-card'
import {
  CHAT_MEDIA_SHOWN,
  chatAttachmentChipStyles,
  chatAttachmentDetailVariants,
  chatAttachmentFileVariants,
  chatAttachmentIconVariants,
  chatAttachmentMediaVariants,
  chatAttachmentMoreStyles,
  chatAttachmentNameStyles,
  chatAttachmentOpenFileVariants,
  chatAttachmentOpenVariants,
  chatAttachmentPictureVariants,
  chatAttachmentPlaceholderVariants,
  chatAttachmentPlayStyles,
  chatAttachmentPlayVariants,
  chatAttachmentSoundLineVariants,
  chatAttachmentSoundVariants,
  chatBubbleGridStyles,
  chatBubbleIconPaths,
  getChatAttachmentHref,
  getChatAttachmentKind,
  getChatFileKind,
  getChatImageSrc,
  type ChatAttachment,
} from '@refraction-ui/chat-bubble'

/** Draws the picture of an attachment. */
export type ChatImageRenderer = (attachment: ChatAttachment) => React.ReactNode

/** Someone pressed an attachment. */
export type ChatAttachmentClick = (
  attachment: ChatAttachment,
  event: React.MouseEvent<HTMLElement>,
) => void

type MediaShape = 'single' | 'square' | 'wide'

/** What every part of an attachment needs to know. */
interface PartProps {
  attachment: ChatAttachment
  onOpen?: ChatAttachmentClick
  filled: 'true' | 'false'
}

const flag = (on: boolean) => (on ? 'true' : 'false')

export function Icon({ name, className, label }: { name: keyof typeof chatBubbleIconPaths; className?: string; label?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill={name === 'play' ? 'currentColor' : 'none'}
      stroke="currentColor"
      strokeWidth={name === 'play' ? 0 : label ? 2 : 1.75}
      strokeLinecap="round"
      strokeLinejoin="round"
      focusable="false"
      className={className}
      {...(label ? { role: 'img', 'aria-label': label } : { 'aria-hidden': true })}
    >
      <path d={chatBubbleIconPaths[name]} />
    </svg>
  )
}

interface OpenableProps extends Omit<React.HTMLAttributes<HTMLElement>, 'onClick'> {
  attachment: ChatAttachment
  onOpen?: ChatAttachmentClick
  /** Added where it opens. */
  openClassName: string
}

const opens = (attachment: ChatAttachment, onOpen?: ChatAttachmentClick) =>
  onOpen !== undefined || getChatAttachmentHref(attachment.url) !== undefined

/** A link to the attachment, a button where only the app can open it, or neither. */
const Openable = React.forwardRef<HTMLElement, OpenableProps>(function Openable(
  { attachment, onOpen, openClassName, className, children, ...props },
  ref,
) {
  const href = getChatAttachmentHref(attachment.url)
  const onClick = onOpen && ((event: React.MouseEvent<HTMLElement>) => onOpen(attachment, event))
  if (href !== undefined) {
    return (
      <a
        ref={ref as React.Ref<HTMLAnchorElement>}
        {...props}
        href={href}
        target="_blank"
        rel="noopener noreferrer"
        onClick={onClick}
        className={cn(className, openClassName)}
      >
        {children}
        <span className="sr-only"> (opens in a new tab)</span>
      </a>
    )
  }
  if (onClick) {
    return (
      <button
        ref={ref as React.Ref<HTMLButtonElement>}
        {...props}
        type="button"
        onClick={onClick}
        className={cn(className, openClassName)}
      >
        {children}
      </button>
    )
  }
  return (
    <span ref={ref} {...props} className={className}>
      {children}
    </span>
  )
})

/** The picture at an address, and an icon in its place until it is there or when it never comes. */
function LoadedPicture({ name, src, shape, filled }: { name: string; src?: string; shape: MediaShape; filled: PartProps['filled'] }) {
  const [state, setState] = React.useState<'loading' | 'shown' | 'failed'>('loading')
  // A picture from the server's page can be there, or have failed, before React listens.
  const ref = React.useCallback((image: HTMLImageElement | null) => {
    if (image?.complete && image.getAttribute('src')) setState(image.naturalWidth > 0 ? 'shown' : 'failed')
  }, [])
  const missing = src === undefined || state === 'failed'
  return (
    <>
      {(missing || state === 'loading') && (
        <span
          className={chatAttachmentPlaceholderVariants({ filled })}
          {...(missing ? { role: 'img', 'aria-label': name } : { 'aria-hidden': true })}
        >
          <Icon name={state === 'failed' ? 'brokenImage' : 'image'} />
        </span>
      )}
      {missing ? (
        <span className={chatAttachmentPictureVariants({ shape })} />
      ) : (
        <img
          ref={ref}
          src={src}
          alt={name}
          loading="lazy"
          decoding="async"
          onLoad={() => setState('shown')}
          onError={() => setState('failed')}
          className={chatAttachmentPictureVariants({ shape })}
        />
      )}
    </>
  )
}

interface MediaPartProps extends PartProps, Omit<React.HTMLAttributes<HTMLElement>, 'onClick'> {
  renderImage?: ChatImageRenderer
  shape?: MediaShape
  /** How many more pictures there are than are shown. */
  more?: number
}

const MediaPart = React.forwardRef<HTMLElement, MediaPartProps>(function MediaPart(
  { attachment, onOpen, filled, renderImage, shape = 'single', more = 0, className, ...props },
  ref,
) {
  const { name, size, url } = attachment
  const src = getChatImageSrc(url)
  const video = getChatAttachmentKind(attachment) === 'video'
  const own = renderImage?.(attachment)
  return (
    <Openable
      ref={ref}
      {...props}
      attachment={attachment}
      onOpen={onOpen}
      className={cn(chatAttachmentMediaVariants({ shape }), className)}
      openClassName={chatAttachmentOpenVariants({ filled })}
    >
      {video ? (
        <>
          <span aria-hidden="true" className={chatAttachmentPictureVariants({ shape })}>
            {own}
          </span>
          <span className="sr-only">{name}, </span>
          <span className={chatAttachmentPlayStyles}>
            <Icon name="play" />
          </span>
          <span className={chatAttachmentChipStyles}>
            <Icon name="video" />
            {size === undefined ? 'Video' : formatBytes(size)}
          </span>
        </>
      ) : renderImage ? (
        <span role="img" aria-label={name} className={chatAttachmentPictureVariants({ shape })}>
          {own}
        </span>
      ) : (
        <LoadedPicture key={src} name={name} src={src} shape={shape} filled={filled} />
      )}
      {more > 0 && <span className={chatAttachmentMoreStyles}>+{more}</span>}
    </Openable>
  )
})

type FilePartProps = PartProps & Omit<React.HTMLAttributes<HTMLElement>, 'onClick'>

const SoundPart = React.forwardRef<HTMLElement, FilePartProps>(function SoundPart(
  { attachment, onOpen, filled, className, ...props },
  ref,
) {
  const { name, size } = attachment
  return (
    <Openable
      ref={ref}
      {...props}
      attachment={attachment}
      onOpen={onOpen}
      className={cn(chatAttachmentSoundVariants({ filled }), className)}
      openClassName={chatAttachmentOpenFileVariants({ filled, kind: 'audio' })}
    >
      <span className={chatAttachmentPlayVariants({ filled })}>
        <Icon name="play" />
      </span>
      <span className="ms-2.5 min-w-0">
        <span aria-hidden="true" className={chatAttachmentSoundLineVariants({ filled })} />
        {size !== undefined && <span className="sr-only">{name}, </span>}
        <span className={chatAttachmentDetailVariants({ filled })}>{size === undefined ? name : formatBytes(size)}</span>
      </span>
      <span className={cn('ms-2 shrink-0', chatAttachmentDetailVariants({ filled }))}>
        <Icon name="sound" className="size-[1.125rem]" />
      </span>
    </Openable>
  )
})

const FilePart = React.forwardRef<HTMLElement, FilePartProps>(function FilePart(
  { attachment, onOpen, filled, className, ...props },
  ref,
) {
  const { name, size } = attachment
  return (
    <Openable
      ref={ref}
      {...props}
      attachment={attachment}
      onOpen={onOpen}
      className={cn(chatAttachmentFileVariants({ filled }), className)}
      openClassName={chatAttachmentOpenFileVariants({ filled })}
    >
      <span className={chatAttachmentIconVariants({ filled })}>
        <FileCardKindIcon kind={getChatFileKind(attachment)} />
      </span>
      <span className="ms-2.5 min-w-0">
        <span className={chatAttachmentNameStyles}>{name}</span>
        {size !== undefined && <span className={chatAttachmentDetailVariants({ filled })}>{formatBytes(size)}</span>}
      </span>
      {opens(attachment, onOpen) && (
        <span className={cn('me-1 ms-3 shrink-0', chatAttachmentDetailVariants({ filled }))}>
          <Icon name="download" className="size-[1.125rem]" />
        </span>
      )}
    </Openable>
  )
})

const isMedia = (attachment: ChatAttachment) => ['image', 'video'].includes(getChatAttachmentKind(attachment))

const Part = React.forwardRef<HTMLElement, FilePartProps & { renderImage?: ChatImageRenderer }>(function Part(
  { renderImage, ...props },
  ref,
) {
  if (isMedia(props.attachment)) return <MediaPart ref={ref} renderImage={renderImage} {...props} />
  return getChatAttachmentKind(props.attachment) === 'audio' ? <SoundPart ref={ref} {...props} /> : <FilePart ref={ref} {...props} />
})

/** One picture, two side by side, or rows of two. */
function MediaGrid({ media, onOpen, ...part }: { media: ChatAttachment[]; renderImage?: ChatImageRenderer } & Omit<PartProps, 'attachment'>) {
  if (media.length === 1) return <MediaPart attachment={media[0]} onOpen={onOpen} {...part} />
  // Only an app that opens them itself can also show the ones left out.
  const shown = onOpen ? media.slice(0, CHAT_MEDIA_SHOWN) : media
  return (
    <div className={cn('w-full', chatBubbleGridStyles)}>
      {shown.map((attachment, i) => (
        <MediaPart
          key={attachment.id}
          attachment={attachment}
          onOpen={onOpen}
          shape={i % 2 === 0 && i === shown.length - 1 ? 'wide' : 'square'}
          more={i === shown.length - 1 ? media.length - shown.length : 0}
          {...part}
        />
      ))}
    </div>
  )
}

/** Whether there is a picture or a video among them, which a bubble is as wide as it can be for. */
export const hasMedia = (attachments: ChatAttachment[]) => attachments.some(isMedia)

export interface ChatAttachmentsProps {
  attachments: ChatAttachment[]
  renderImage?: ChatImageRenderer
  onAttachmentClick?: ChatAttachmentClick
  /** Whether they lie on a filled bubble, the reader's own. */
  onFilledBubble?: boolean
}

/** All attachments of one message: the pictures and videos together, then the others below each other. */
export function ChatAttachments({ attachments, renderImage, onAttachmentClick, onFilledBubble = false }: ChatAttachmentsProps) {
  const media = attachments.filter(isMedia)
  const files = attachments.filter((attachment) => !isMedia(attachment))
  const part = { renderImage, onOpen: onAttachmentClick, filled: flag(onFilledBubble) } as const
  return (
    <div data-filled={onFilledBubble || undefined} className="flex w-full min-w-0 flex-col items-start gap-1">
      {media.length > 0 && <MediaGrid media={media} {...part} />}
      {files.map((attachment) => (
        <Part key={attachment.id} attachment={attachment} {...part} />
      ))}
    </div>
  )
}

export interface ChatAttachmentViewProps extends Omit<React.HTMLAttributes<HTMLElement>, 'onClick' | 'children'> {
  attachment: ChatAttachment
  /** Draws a picture, or that of a video, in place of the one at `url`. */
  renderImage?: ChatImageRenderer
  /**
   * Called when it is pressed. Without it, an attachment opens in a new tab;
   * call `event.preventDefault()` to open it yourself instead.
   */
  onClick?: ChatAttachmentClick
  /** How wide a picture or a video is, in pixels or as a CSS length, where there is room. Default `320`. A sound or a file is as wide as its name. */
  maxWidth?: number | string
  /** Whether it lies on a filled bubble, the reader's own. */
  onFilledBubble?: boolean
}

/** One attachment outside a bubble: a picture, a video, a sound or a file. */
export const ChatAttachmentView = React.forwardRef<HTMLElement, ChatAttachmentViewProps>(function ChatAttachmentView(
  { attachment, renderImage, onClick, maxWidth = 320, onFilledBubble = false, style, ...props },
  ref,
) {
  return (
    <Part
      ref={ref}
      {...props}
      attachment={attachment}
      renderImage={renderImage}
      onOpen={onClick}
      filled={flag(onFilledBubble)}
      data-filled={onFilledBubble || undefined}
      style={isMedia(attachment) ? { width: maxWidth, maxWidth: '100%', ...style } : style}
    />
  )
})
