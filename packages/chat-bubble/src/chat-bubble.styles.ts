import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a bubble reads. Each holds for both sides; one side
 * alone is set through its attribute:
 *
 *   [data-outgoing] { --rfr-chat-bubble-bg: … }
 *
 * A fallback is that of a message that came in. The reader's own message has the
 * primary colours in its place, and what lies in it follows its text.
 */
export const chatBubbleTokens: TokenContract = {
  name: 'chat-bubble',
  tokens: {
    bg: { variable: '--rfr-chat-bubble-bg', fallback: 'hsl(var(--muted))', description: "Fill; that of the reader's own message is the primary colour" },
    fg: { variable: '--rfr-chat-bubble-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    'muted-fg': { variable: '--rfr-chat-bubble-muted-fg', fallback: 'hsl(var(--muted-foreground))', description: "The writer's name, the time and the ticks" },
    radius: { variable: '--rfr-chat-bubble-radius', fallback: 'min(1rem,calc(var(--radius) * 2))', description: 'Corners' },
    'radius-tail': { variable: '--rfr-chat-bubble-radius-tail', fallback: 'min(0.25rem,var(--radius))', description: "The lower corner on the writer's side, which says whose message it is" },
    'padding-x': { variable: '--rfr-chat-bubble-padding-x', fallback: '0.75rem', description: 'Room left and right of the text' },
    'padding-y': { variable: '--rfr-chat-bubble-padding-y', fallback: '0.5rem', description: 'Room above and below the text' },
    'font-size': { variable: '--rfr-chat-bubble-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'line-height': { variable: '--rfr-chat-bubble-line-height', fallback: '1.5', description: 'Height of a line' },
    'author-font-size': { variable: '--rfr-chat-bubble-author-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: "Text size of the writer's name" },
    'author-font-weight': { variable: '--rfr-chat-bubble-author-font-weight', fallback: '500', description: "Weight of the writer's name" },
    'time-font-size': { variable: '--rfr-chat-bubble-time-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time' },
    'status-icon-size': { variable: '--rfr-chat-bubble-status-icon-size', fallback: '0.875rem', description: 'Size of the ticks' },
    'read-fg': { variable: '--rfr-chat-bubble-read-fg', fallback: 'hsl(var(--info-text,var(--info)))', description: 'The ticks of a message that has been read' },
    'failed-fg': { variable: '--rfr-chat-bubble-failed-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'The mark of a message that was not sent' },
    'emoji-size': { variable: '--rfr-chat-bubble-emoji-size', fallback: '3.5rem', description: 'Size of an emoji that is sent alone; two or three are smaller' },
    'sticker-size': { variable: '--rfr-chat-bubble-sticker-size', fallback: '6rem', description: 'Size of a sticker' },
    'footer-bg': { variable: '--rfr-chat-bubble-footer-bg', fallback: 'hsl(var(--muted))', description: 'Fill behind the time of a message without a bubble: a sticker, or emoji alone' },
    'attachment-bg': { variable: '--rfr-chat-bubble-attachment-bg', fallback: 'hsl(var(--card))', description: 'Fill of a file' },
    'attachment-bg-hover': { variable: '--rfr-chat-bubble-attachment-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--card)),hsl(var(--foreground)) 4%)', description: 'The same under the pointer' },
    'attachment-fg': { variable: '--rfr-chat-bubble-attachment-fg', fallback: 'hsl(var(--card-foreground))', description: 'Name of a file' },
    'attachment-muted-fg': { variable: '--rfr-chat-bubble-attachment-muted-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Size of a file and its download mark' },
    'attachment-border': { variable: '--rfr-chat-bubble-attachment-border', fallback: 'hsl(var(--border))', description: "Outline of a file; there is none in the reader's own message" },
    'attachment-border-width': { variable: '--rfr-chat-bubble-attachment-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that outline' },
    'attachment-radius': { variable: '--rfr-chat-bubble-attachment-radius', fallback: 'max(0px,var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius) * 2))) - 4px)', description: 'Corners of a file and of a picture. They follow those of the bubble' },
    'attachment-padding': { variable: '--rfr-chat-bubble-attachment-padding', fallback: '0.5rem', description: 'Room in a file' },
    'attachment-icon-bg': { variable: '--rfr-chat-bubble-attachment-icon-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill behind the icon of a file, and of the button that plays a sound' },
    'attachment-icon-fg': { variable: '--rfr-chat-bubble-attachment-icon-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'That icon' },
    'attachment-name-font-size': { variable: '--rfr-chat-bubble-attachment-name-font-size', fallback: '0.8125rem', description: 'Text size of the name of a file' },
    'attachment-name-font-weight': { variable: '--rfr-chat-bubble-attachment-name-font-weight', fallback: '500', description: 'Weight of the name of a file' },
    'attachment-detail-font-size': { variable: '--rfr-chat-bubble-attachment-detail-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the size of a file' },
    'attachment-placeholder-bg': { variable: '--rfr-chat-bubble-attachment-placeholder-bg', fallback: 'color-mix(in srgb,currentColor 10%,transparent)', description: 'Fill where a picture is missing or not there yet' },
    'attachment-scrim-bg': { variable: '--rfr-chat-bubble-attachment-scrim-bg', fallback: 'color-mix(in srgb,black 60%,transparent)', description: 'What lies over a picture, behind the words and icons on it' },
    'attachment-on-scrim-fg': { variable: '--rfr-chat-bubble-attachment-on-scrim-fg', fallback: 'white', description: 'The words and icons on a picture' },
    'attachment-ring': { variable: '--rfr-chat-bubble-attachment-ring', fallback: 'hsl(var(--ring))', description: "Focus ring; the colour of the text in the reader's own message" },
  },
}

/** The line a message stands in, with a little room to the next one. */
export const chatBubbleRowVariants = cva({
  base: 'flex w-full min-w-0 [:where(&)]:mb-2',
  variants: { outgoing: { true: 'justify-end', false: 'justify-start' } },
  defaultVariants: { outgoing: 'false' },
})

/** The bubble. `media` is one with pictures, which come close to its edge. */
export const chatBubbleVariants = cva({
  base: [
    'flex min-w-0 max-w-full flex-col items-stretch text-start',
    'rounded-[var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius)_*_2)))]',
    'text-[length:var(--rfr-chat-bubble-font-size,var(--font-size-sm,0.875rem))] [line-height:var(--rfr-chat-bubble-line-height,1.5)]',
  ].join(' '),
  variants: {
    outgoing: {
      true: 'rounded-ee-[var(--rfr-chat-bubble-radius-tail,min(0.25rem,var(--radius)))] bg-[var(--rfr-chat-bubble-bg,hsl(var(--primary)))] text-[color:var(--rfr-chat-bubble-fg,hsl(var(--primary-foreground)))]',
      false: 'rounded-es-[var(--rfr-chat-bubble-radius-tail,min(0.25rem,var(--radius)))] bg-[var(--rfr-chat-bubble-bg,hsl(var(--muted)))] text-[color:var(--rfr-chat-bubble-fg,hsl(var(--foreground)))]',
    },
    media: {
      true: 'w-full p-1',
      false: 'w-fit px-[var(--rfr-chat-bubble-padding-x,0.75rem)] py-[var(--rfr-chat-bubble-padding-y,0.5rem)]',
    },
  },
  defaultVariants: { outgoing: 'false', media: 'false' },
})

/** The words of a message, as they were written. */
export const chatBubbleTextStyles = 'min-w-0 grow whitespace-pre-wrap [overflow-wrap:anywhere]'

/** The writer's name. `outgoing` says what it lies on. */
export const chatBubbleAuthorVariants = cva({
  base: 'truncate text-[length:var(--rfr-chat-bubble-author-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-chat-bubble-author-font-weight,500)]',
  variants: {
    outgoing: {
      true: 'text-[color:var(--rfr-chat-bubble-muted-fg,currentColor)]',
      false: 'text-[color:var(--rfr-chat-bubble-muted-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: { outgoing: 'false' },
})

/** The time and the ticks. `outgoing` says what they lie on. */
export const chatBubbleFooterVariants = cva({
  base: 'inline-flex shrink-0 items-center gap-1 text-[length:var(--rfr-chat-bubble-time-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums',
  variants: {
    outgoing: {
      true: 'text-[color:var(--rfr-chat-bubble-muted-fg,currentColor)]',
      false: 'text-[color:var(--rfr-chat-bubble-muted-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: { outgoing: 'false' },
})

/** Around the time of a message without a bubble. */
export const chatBubbleFooterPillStyles =
  'mt-1 inline-flex rounded-[var(--radius-pill,9999px)] bg-[var(--rfr-chat-bubble-footer-bg,hsl(var(--muted)))] px-2 py-0.5'

/** The ticks. On the reader's own bubble their colour comes close to its text, so that it is seen on any primary colour. */
export const chatBubbleStatusVariants = cva({
  base: 'size-[var(--rfr-chat-bubble-status-icon-size,0.875rem)] shrink-0',
  variants: {
    status: { sending: '', sent: '', delivered: '', read: '', failed: '' },
    outgoing: { true: '', false: '' },
  },
  compoundVariants: [
    { status: 'read', outgoing: 'false', class: 'text-[color:var(--rfr-chat-bubble-read-fg,hsl(var(--info-text,var(--info))))]' },
    { status: 'read', outgoing: 'true', class: 'text-[color:var(--rfr-chat-bubble-read-fg,color-mix(in_srgb,hsl(var(--info)),currentColor_75%))]' },
    { status: 'failed', outgoing: 'false', class: 'text-[color:var(--rfr-chat-bubble-failed-fg,hsl(var(--destructive-text,var(--destructive))))]' },
    { status: 'failed', outgoing: 'true', class: 'text-[color:var(--rfr-chat-bubble-failed-fg,color-mix(in_srgb,hsl(var(--destructive)),currentColor_80%))]' },
  ],
  defaultVariants: { status: 'sent', outgoing: 'false' },
})

/** One to three emoji alone, larger the fewer they are. */
export const chatBubbleEmojiVariants = cva({
  base: 'inline-flex text-foreground [line-height:1.1]',
  variants: {
    count: {
      1: 'text-[length:var(--rfr-chat-bubble-emoji-size,3.5rem)]',
      2: 'text-[length:calc(var(--rfr-chat-bubble-emoji-size,3.5rem)*11/14)]',
      3: 'text-[length:calc(var(--rfr-chat-bubble-emoji-size,3.5rem)*9/14)]',
    },
  },
  defaultVariants: { count: 1 },
})

export const chatBubbleStickerStyles =
  'grid size-[var(--rfr-chat-bubble-sticker-size,6rem)] place-items-center text-center text-xs [&_img]:size-full [&_img]:object-contain [&_svg]:size-full'

/** Two pictures and more. */
export const chatBubbleGridStyles =
  'grid grid-cols-2 gap-0.5 overflow-hidden rounded-[var(--rfr-chat-bubble-attachment-radius,max(0px,var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius)_*_2)))_-_4px))]'

/** A picture or a video. `shape` is `single`, or its place among others: `square`, or `wide` alone in its row. */
export const chatAttachmentMediaVariants = cva({
  base: [
    'relative isolate block w-full overflow-hidden bg-[var(--rfr-chat-bubble-attachment-placeholder-bg,color-mix(in_srgb,currentColor_10%,transparent))]',
    "after:pointer-events-none after:absolute after:inset-0 after:rounded-[inherit] after:content-['']",
  ].join(' '),
  variants: {
    shape: {
      single: 'min-h-[7.5rem] max-h-[16.25rem] rounded-[var(--rfr-chat-bubble-attachment-radius,max(0px,var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius)_*_2)))_-_4px))]',
      square: 'aspect-square',
      wide: 'col-span-2 aspect-[2/1]',
    },
  },
  defaultVariants: { shape: 'single' },
})

/** Added to a picture or a video that opens: the focus ring lies over it, so nothing cuts it off. */
export const chatAttachmentOpenVariants = cva({
  base: 'group/media cursor-pointer text-start focus-visible:outline-none focus-visible:after:[outline-offset:-2px]',
  variants: {
    filled: {
      true: 'focus-visible:after:[outline:2px_solid_var(--rfr-chat-bubble-attachment-ring,currentColor)]',
      false: 'focus-visible:after:[outline:2px_solid_var(--rfr-chat-bubble-attachment-ring,hsl(var(--ring)))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

/** The picture itself. One alone keeps its shape, others fill their place. */
export const chatAttachmentPictureVariants = cva({
  base: 'block w-full object-cover [&>img]:block [&>img]:size-full [&>img]:object-cover',
  variants: {
    shape: {
      single: 'min-h-[7.5rem] max-h-[16.25rem]',
      square: 'absolute inset-0 h-full',
      wide: 'absolute inset-0 h-full',
    },
  },
  defaultVariants: { shape: 'single' },
})

/** The icon where a picture is missing or not there yet. */
export const chatAttachmentPlaceholderVariants = cva({
  base: 'absolute inset-0 grid place-items-center [&>svg]:size-6',
  variants: {
    filled: { true: '', false: 'text-[color:var(--rfr-chat-bubble-attachment-muted-fg,hsl(var(--muted-foreground)))]' },
  },
  defaultVariants: { filled: 'false' },
})

/** The button on a video. */
export const chatAttachmentPlayStyles =
  "absolute inset-0 m-auto grid size-12 place-items-center overflow-hidden rounded-[var(--radius-pill,9999px)] bg-[var(--rfr-chat-bubble-attachment-scrim-bg,color-mix(in_srgb,black_60%,transparent))] text-[color:var(--rfr-chat-bubble-attachment-on-scrim-fg,white)] before:absolute before:inset-0 before:bg-[var(--rfr-chat-bubble-attachment-scrim-bg,color-mix(in_srgb,black_60%,transparent))] before:opacity-0 before:content-[''] group-hover/media:before:opacity-40 [&>svg]:relative [&>svg]:size-8"

/** The size of a video, in its corner. */
export const chatAttachmentChipStyles =
  'absolute bottom-2 start-2 inline-flex items-center gap-1 rounded-[var(--radius-pill,9999px)] bg-[var(--rfr-chat-bubble-attachment-scrim-bg,color-mix(in_srgb,black_60%,transparent))] px-1.5 py-0.5 text-[length:var(--rfr-chat-bubble-attachment-detail-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums text-[color:var(--rfr-chat-bubble-attachment-on-scrim-fg,white)] [&>svg]:size-3.5'

/** How many more pictures there are, over the last one that is shown. */
export const chatAttachmentMoreStyles =
  'absolute inset-0 grid place-items-center bg-[var(--rfr-chat-bubble-attachment-scrim-bg,color-mix(in_srgb,black_60%,transparent))] text-lg font-semibold text-[color:var(--rfr-chat-bubble-attachment-on-scrim-fg,white)]'

/**
 * A file. `filled` is one in the reader's own message: its fill steps away from
 * the colour of the text, so its name is read better there than on the bubble.
 */
export const chatAttachmentFileVariants = cva({
  base: 'inline-flex w-fit max-w-full items-center rounded-[var(--rfr-chat-bubble-attachment-radius,max(0px,var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius)_*_2)))_-_4px))] border-solid border-[length:var(--rfr-chat-bubble-attachment-border-width,max(1px,var(--border-width,1px)))] p-[var(--rfr-chat-bubble-attachment-padding,0.5rem)] text-start',
  variants: {
    filled: {
      true: 'border-[color:var(--rfr-chat-bubble-attachment-border,transparent)] bg-[var(--rfr-chat-bubble-attachment-bg,lch(from_currentColor_calc((50_-_l)_*_100)_0_0_/_0.12))] text-[color:var(--rfr-chat-bubble-attachment-fg,var(--rfr-chat-bubble-fg,hsl(var(--primary-foreground))))]',
      false: 'border-[color:var(--rfr-chat-bubble-attachment-border,hsl(var(--border)))] bg-[var(--rfr-chat-bubble-attachment-bg,hsl(var(--card)))] text-[color:var(--rfr-chat-bubble-attachment-fg,hsl(var(--card-foreground)))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

/** Added to a file or a sound that opens. */
export const chatAttachmentOpenFileVariants = cva({
  base: 'group/file cursor-pointer no-underline transition-[background-color] duration-[var(--transition-duration,150ms)] focus-visible:[outline-offset:2px] motion-reduce:transition-none',
  variants: {
    filled: {
      true: 'focus-visible:[outline:2px_solid_var(--rfr-chat-bubble-attachment-ring,currentColor)]',
      false: 'focus-visible:[outline:2px_solid_var(--rfr-chat-bubble-attachment-ring,hsl(var(--ring)))]',
    },
    kind: { file: '', audio: '' },
  },
  compoundVariants: [
    { kind: 'file', filled: 'true', class: 'hover:bg-[var(--rfr-chat-bubble-attachment-bg-hover,lch(from_currentColor_calc((50_-_l)_*_100)_0_0_/_0.21))]' },
    { kind: 'file', filled: 'false', class: 'hover:bg-[var(--rfr-chat-bubble-attachment-bg-hover,color-mix(in_srgb,hsl(var(--card)),hsl(var(--foreground))_4%))]' },
  ],
  defaultVariants: { filled: 'false', kind: 'file' },
})

/** The icon of a file, on its tile. */
export const chatAttachmentIconVariants = cva({
  base: 'grid size-9 shrink-0 place-items-center rounded-[max(0px,var(--rfr-chat-bubble-attachment-radius,max(0px,var(--rfr-chat-bubble-radius,min(1rem,calc(var(--radius)_*_2)))_-_4px))_-_4px)] [&>svg]:size-5',
  variants: {
    filled: {
      true: 'bg-[var(--rfr-chat-bubble-attachment-icon-bg,color-mix(in_srgb,currentColor_16%,transparent))] text-[color:var(--rfr-chat-bubble-attachment-icon-fg,currentColor)]',
      false: 'bg-[var(--rfr-chat-bubble-attachment-icon-bg,hsl(var(--primary-soft,var(--accent))))] text-[color:var(--rfr-chat-bubble-attachment-icon-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

export const chatAttachmentNameStyles =
  'block truncate text-[length:var(--rfr-chat-bubble-attachment-name-font-size,0.8125rem)] [font-weight:var(--rfr-chat-bubble-attachment-name-font-weight,500)] [line-height:1.5]'

/** The size of a file, and its download mark. */
export const chatAttachmentDetailVariants = cva({
  base: 'block truncate text-[length:var(--rfr-chat-bubble-attachment-detail-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums',
  variants: {
    filled: {
      true: 'text-[color:var(--rfr-chat-bubble-attachment-muted-fg,currentColor)]',
      false: 'text-[color:var(--rfr-chat-bubble-attachment-muted-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

/** A sound: the button that plays it, a line, and its size. */
export const chatAttachmentSoundVariants = cva({
  base: 'inline-flex w-fit max-w-full items-center rounded-[var(--radius-pill,9999px)] py-0.5 text-start',
  variants: {
    filled: { true: 'text-[color:var(--rfr-chat-bubble-attachment-fg,var(--rfr-chat-bubble-fg,hsl(var(--primary-foreground))))]', false: '' },
  },
  defaultVariants: { filled: 'false' },
})

/** That button. It lies on the bubble itself, so it is the primary colour and not the soft one. */
export const chatAttachmentPlayVariants = cva({
  base: "relative grid size-9 shrink-0 place-items-center overflow-hidden rounded-[var(--radius-pill,9999px)] before:absolute before:inset-0 before:bg-current before:opacity-0 before:content-[''] before:transition-opacity before:duration-[var(--transition-duration,150ms)] group-hover/file:before:opacity-[0.12] motion-reduce:before:transition-none [&>svg]:relative [&>svg]:size-6",
  variants: {
    filled: {
      true: 'bg-[var(--rfr-chat-bubble-attachment-icon-bg,color-mix(in_srgb,currentColor_16%,transparent))] text-[color:var(--rfr-chat-bubble-attachment-icon-fg,currentColor)]',
      false: 'bg-[var(--rfr-chat-bubble-attachment-icon-bg,hsl(var(--primary)))] text-[color:var(--rfr-chat-bubble-attachment-icon-fg,hsl(var(--primary-foreground)))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

export const chatAttachmentSoundLineVariants = cva({
  base: 'mb-1 block h-1 min-w-[7.5rem] rounded-[var(--radius-pill,9999px)] bg-current opacity-[0.35]',
  variants: {
    filled: {
      true: 'text-[color:var(--rfr-chat-bubble-attachment-muted-fg,currentColor)]',
      false: 'text-[color:var(--rfr-chat-bubble-attachment-muted-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: { filled: 'false' },
})

/** Drawn on 24×24, as a line. `play` is filled. */
export const chatBubbleIconPaths = {
  sending: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3 2',
  sent: 'M5 12.5l4.5 4.5L19 7.5',
  delivered: 'M1.5 12.5L6 17l9.5-9.5M12 16l1 1 9.5-9.5',
  read: 'M1.5 12.5L6 17l9.5-9.5M12 16l1 1 9.5-9.5',
  failed: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8v4.5M12 16h.01',
  image: 'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM9 7a2 2 0 1 0 0 4 2 2 0 0 0 0-4zM21 15l-3.1-3.1a2 2 0 0 0-2.8 0L6 21',
  brokenImage: 'M10.4 3H19a2 2 0 0 1 2 2v8.6M3 5v14a2 2 0 0 0 2 2h14M2 2l20 20M13.5 13.5L6 21M18 12l3 3',
  play: 'M8 5.5v13l10.5-6.5z',
  video: 'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM22 8l-6 4 6 4z',
  sound: 'M3 10v4M7.5 7v10M12 4v16M16.5 7v10M21 10v4',
  download: 'M12 3v12M7 10l5 5 5-5M5 21h14',
} as const
