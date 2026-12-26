import { cn, cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonVariants } from '@refraction-ui/button'
import {
  menuEnterClass,
  menuLabelClass,
  menuPaddingClass,
  menuRingClass,
  menuRowActiveClass,
  menuRowClass,
  menuRowRadiusClass,
  menuSurfaceClass,
} from '@refraction-ui/dropdown-menu'
import { iconButtonVariants } from '@refraction-ui/icon-button'
import { navEntryClass, navEntryCurrentClass, navEntryIdleClass, navTokens } from '@refraction-ui/nav-item'
import { segmentedControlItemVariants, segmentedControlVariants } from '@refraction-ui/segmented-control'
import { textareaVariants } from '@refraction-ui/textarea'

// An entry of the list has no icon.
const { 'nav-icon-size': _iconSize, ...entryTokens } = navTokens

/**
 * Every custom property a chat reads for itself, and those of every navigation
 * entry (`--rfr-nav-*`), which its list of conversations reads. The menu of the
 * composer also reads what every menu reads (`menuTokens` of
 * `@refraction-ui/dropdown-menu`). The parts of a message (avatar, name, time,
 * reactions, attachments) follow ThreadView, its text MarkdownRenderer, buttons
 * Button and IconButton, the choice of threading SegmentedControl, and the field
 * a message is edited in Textarea. The bubbles of MessageList are those of
 * ChatBubble.
 */
export const conversationTokens: TokenContract = {
  name: 'conversation',
  tokens: {
    bg: { variable: '--rfr-conversation-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-conversation-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    border: { variable: '--rfr-conversation-border', fallback: 'hsl(var(--border))', description: 'Outline, and the lines between the columns' },
    'border-width': { variable: '--rfr-conversation-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of those lines' },
    radius: { variable: '--rfr-conversation-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    ring: { variable: '--rfr-conversation-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-conversation-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'header-height': { variable: '--rfr-conversation-header-height', fallback: '3rem', description: 'Height of the title bars' },
    'title-font-size': { variable: '--rfr-conversation-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the titles' },
    'title-font-weight': { variable: '--rfr-conversation-title-font-weight', fallback: '600', description: 'Weight of the titles' },
    'list-bg': { variable: '--rfr-conversation-list-bg', fallback: 'hsl(var(--surface-subtle,var(--background)))', description: 'Fill of the list of conversations' },
    'list-width': { variable: '--rfr-conversation-list-width', fallback: '14rem', description: 'Width of the list of conversations' },
    'thread-bg': { variable: '--rfr-conversation-thread-bg', fallback: 'hsl(var(--background))', description: 'Fill of the open thread' },
    'thread-width': { variable: '--rfr-conversation-thread-width', fallback: '20rem', description: 'Width of the open thread' },
    'bubble-bg': { variable: '--rfr-conversation-bubble-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: "Fill of the reader's own messages" },
    'bubble-fg': { variable: '--rfr-conversation-bubble-fg', fallback: 'hsl(var(--foreground))', description: 'Text, links and code in them' },
    'bubble-radius': { variable: '--rfr-conversation-bubble-radius', fallback: 'min(1rem,calc(var(--radius) * 2))', description: 'Their corners' },
    'bubble-radius-tail': { variable: '--rfr-conversation-bubble-radius-tail', fallback: 'min(0.25rem,var(--radius))', description: 'Their last corner' },
    'bubble-padding-x': { variable: '--rfr-conversation-bubble-padding-x', fallback: '0.75rem', description: 'Room left and right in them' },
    'bubble-padding-y': { variable: '--rfr-conversation-bubble-padding-y', fallback: '0.5rem', description: 'Room above and below in them' },
    'line-height': { variable: '--rfr-conversation-line-height', fallback: '1.5', description: 'Height of a line of a message' },
    'media-radius': { variable: '--rfr-conversation-media-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of pictures' },
    'typing-fg': { variable: '--rfr-conversation-typing-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Dots while an answer is on its way' },
    'typing-dot-size': { variable: '--rfr-conversation-typing-dot-size', fallback: '0.375rem', description: 'Size of those dots' },
    gap: { variable: '--rfr-conversation-gap', fallback: '1rem', description: 'Room between two messages of a MessageList' },
    'bubble-max-width': { variable: '--rfr-conversation-bubble-max-width', fallback: '40rem', description: 'The widest a bubble of a MessageList gets, so that its lines stay easy to read. Content of your own is not held to it' },
    'notice-bg': { variable: '--rfr-conversation-notice-bg', fallback: 'hsl(var(--muted))', description: 'Fill of a message from the system in a MessageList' },
    'notice-fg': { variable: '--rfr-conversation-notice-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Its text' },
    'notice-radius': { variable: '--rfr-conversation-notice-radius', fallback: 'min(1rem,calc(var(--radius) * 2))', description: 'Its corners' },
    'notice-font-size': { variable: '--rfr-conversation-notice-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Its text size' },
    'action-bg': { variable: '--rfr-conversation-action-bg', fallback: 'hsl(var(--background))', description: 'Fill behind Reply, React, Edit and Delete' },
    'action-fg': { variable: '--rfr-conversation-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Reply, React, Edit, Delete and the icons' },
    'action-fg-hover': { variable: '--rfr-conversation-action-fg-hover', fallback: 'hsl(var(--foreground))', description: 'The same under the pointer' },
    'action-bg-hover': { variable: '--rfr-conversation-action-bg-hover', fallback: 'hsl(var(--muted))', description: 'Their fill under the pointer' },
    'quote-bg': { variable: '--rfr-conversation-quote-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the message an answer quotes' },
    'quote-bg-hover': { variable: '--rfr-conversation-quote-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'The same under the pointer' },
    'quote-fg': { variable: '--rfr-conversation-quote-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Its text' },
    'quote-border': { variable: '--rfr-conversation-quote-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'The line beside it' },
    'quote-radius': { variable: '--rfr-conversation-quote-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Its corners' },
    'link-fg': { variable: '--rfr-conversation-link-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'The number of replies, which opens them' },
    'empty-fg': { variable: '--rfr-conversation-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'What stands where there are no messages' },
    'error-fg': { variable: '--rfr-conversation-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Words of an error' },
    'error-bg': { variable: '--rfr-conversation-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.06)', description: 'Fill of an error in the composer' },
    'composer-bg': { variable: '--rfr-conversation-composer-bg', fallback: 'hsl(var(--background))', description: 'Fill of the composer' },
    'composer-border': { variable: '--rfr-conversation-composer-border', fallback: 'hsl(var(--input))', description: 'Outline of the composer' },
    'composer-border-hover': { variable: '--rfr-conversation-composer-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'The same under the pointer' },
    'composer-border-focus': { variable: '--rfr-conversation-composer-border-focus', fallback: 'hsl(var(--ring))', description: 'The same while somebody writes' },
    'composer-radius': { variable: '--rfr-conversation-composer-radius', fallback: 'min(1rem,calc(var(--radius) * 2))', description: 'Corners of the composer' },
    'composer-shadow': { variable: '--rfr-conversation-composer-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the composer' },
    'composer-font-size': { variable: '--rfr-conversation-composer-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the composer' },
    'composer-placeholder': { variable: '--rfr-conversation-composer-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text of the empty composer' },
    'chip-bg': { variable: '--rfr-conversation-chip-bg', fallback: 'hsl(var(--muted))', description: 'Fill of a file about to be sent' },
    'chip-radius': { variable: '--rfr-conversation-chip-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Its corners' },
    'send-size': { variable: '--rfr-conversation-send-size', fallback: '2.25rem', description: 'Height and width of the Send button' },
    'send-radius': { variable: '--rfr-conversation-send-radius', fallback: 'var(--radius-pill,9999px)', description: 'Its corners' },
    'send-bg-disabled': { variable: '--rfr-conversation-send-bg-disabled', fallback: 'hsl(var(--muted))', description: 'Its fill while there is nothing to send' },
    'send-fg-disabled': { variable: '--rfr-conversation-send-fg-disabled', fallback: 'hsl(var(--muted-foreground))', description: 'Its arrow while there is nothing to send' },
    ...entryTokens,
    'menu-item-height': { variable: '--rfr-menu-item-height', fallback: '2rem', description: 'Least height of a row' },
    'menu-item-bg-active': { variable: '--rfr-menu-item-bg-active', fallback: 'hsl(var(--accent))', description: 'Fill of the row under the pointer or the keyboard' },
    'menu-icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
    'menu-shortcut-fg': { variable: '--rfr-menu-shortcut-fg', fallback: 'hsl(var(--muted-foreground))', description: 'What a command does, at the end of its row' },
    'menu-shortcut-font-size': { variable: '--rfr-menu-shortcut-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Its text size' },
  },
}

const ring =
  'focus-visible:[outline:2px_solid_var(--rfr-conversation-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

const motion =
  'duration-[var(--rfr-conversation-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

const line = 'border-solid border-[color:var(--rfr-conversation-border,hsl(var(--border)))]'

// ── the frame and its columns ───────────────────────────────────────────────

export const conversationStyles =
  `relative flex h-full min-h-0 overflow-hidden ${line} border-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] rounded-[var(--rfr-conversation-radius,var(--card-radius,var(--radius)))] bg-[var(--rfr-conversation-bg,hsl(var(--background)))] text-[color:var(--rfr-conversation-fg,hsl(var(--foreground)))]`

export const conversationListStyles =
  `flex w-[var(--rfr-conversation-list-width,14rem)] max-w-[40%] shrink-0 flex-col gap-0.5 overflow-y-auto ${line} border-e-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-conversation-list-bg,hsl(var(--surface-subtle,var(--background))))] p-2`

export const conversationMainStyles = 'flex min-w-0 flex-1 flex-col'

/** Beside the messages; on a small screen over them, where two columns have no room. */
export const conversationThreadStyles =
  `flex w-[var(--rfr-conversation-thread-width,20rem)] shrink-0 flex-col ${line} border-s-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-conversation-thread-bg,hsl(var(--background)))] max-md:absolute max-md:inset-y-0 max-md:end-0 max-md:z-10 max-md:w-full`

/** The bar with the title; the one of the thread is as high, so their lines meet. */
export const conversationHeaderStyles =
  `flex min-h-[var(--rfr-conversation-header-height,3rem)] shrink-0 items-center justify-between gap-2 ${line} border-b-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] ps-4 pe-2`

export const conversationTitleStyles =
  'min-w-0 truncate text-[length:var(--rfr-conversation-title-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-conversation-title-font-weight,600)]'

/**
 * Where the messages scroll. Turned around, a box starts at its end and stays
 * there while messages come in, until the reader scrolls up: no script needed.
 */
export const conversationMessagesStyles = 'flex min-h-0 flex-1 flex-col-reverse overflow-y-auto px-1 py-2'

/** The messages in it, in reading order; a few of them stay at the top. */
export const conversationMessageListStyles = 'mb-auto min-w-0 shrink-0 space-y-0.5'

export const conversationEmptyStyles =
  'flex h-full flex-1 items-center justify-center p-6 text-center text-sm text-[color:var(--rfr-conversation-empty-fg,hsl(var(--muted-foreground)))]'

// ── buttons, which look like ours ───────────────────────────────────────────

/** Button, for the few buttons with words in a chat. */
export const conversationButtonVariants = (props?: {
  variant?: 'default' | 'ghost'
  size?: 'xs' | 'sm' | 'default'
}): string => cn(buttonVariants(props), 'shrink-0 cursor-pointer gap-1.5')

// What a message and its actions share with Button, in the colours of a chat.
const quiet =
  'cursor-pointer [--rfr-button-ghost-fg:var(--rfr-conversation-action-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-conversation-action-bg-hover,hsl(var(--muted)))] focus-visible:[outline-offset:-2px]!'
const quietFgHover =
  '[--rfr-button-ghost-fg-hover:var(--rfr-conversation-action-fg-hover,hsl(var(--foreground)))]'

const iconButtonSizes = cva({
  base: `${quiet} ${quietFgHover} [--rfr-icon-button-ring:var(--rfr-conversation-ring,hsl(var(--ring)))] transition-[color,background-color,opacity]! ${motion}`,
  variants: {
    size: {
      // Small enough for a line of text.
      xs: '[--rfr-icon-button-height-xs:1.5rem] [&_svg]:size-3.5',
      sm: '[&_svg]:size-4',
    },
  },
  defaultVariants: {
    size: 'sm',
  },
})

/** IconButton, in the calm colour of the actions around a message. */
export const conversationIconButtonVariants = ({ size = 'sm' }: { size?: 'xs' | 'sm' } = {}): string =>
  cn(buttonVariants({ variant: 'ghost', size: `icon-${size}` }), iconButtonVariants({ size }), iconButtonSizes({ size }))

// ── the choice of threading ─────────────────────────────────────────────────

export const conversationModeStyles = `${segmentedControlVariants({ size: 'sm' })} shrink-0`

export const conversationModeOptionVariants = ({ chosen = 'false' }: { chosen?: 'true' | 'false' } = {}): string =>
  cn(
    segmentedControlItemVariants({ size: 'sm', state: chosen === 'true' ? 'checked' : 'unchecked' }),
    'cursor-pointer',
  )

// ── the list of conversations ───────────────────────────────────────────────

/** Holds an entry and, beside it, its delete button: a button cannot be in a button. */
export const conversationEntryStyles = 'group/entry relative'

export const conversationEntryButtonVariants = cva({
  base: `flex w-full min-w-0 cursor-pointer flex-col rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] py-1.5 pe-9 ps-2 text-start text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5 ${navEntryClass}`,
  variants: {
    current: {
      true: navEntryCurrentClass,
      false: navEntryIdleClass,
    },
  },
  defaultVariants: {
    current: 'false',
  },
})

/** In the colour of its entry: a paler one is hard to read on the fill of the open conversation. */
export const conversationEntryDateStyles = 'w-full truncate text-xs font-normal'

export const conversationEntryDeleteStyles =
  'absolute end-1.5 top-1/2 -translate-y-1/2 opacity-0 group-hover/entry:opacity-100 focus-visible:opacity-100 [@media(hover:none)]:opacity-100'

// ── messages ────────────────────────────────────────────────────────────────

/** `own` is what the reader wrote: a bubble on the right. Anybody else's runs the whole width. */
export const conversationMessageVariants = cva({
  base: 'group/message relative flex px-3 py-2',
  variants: {
    own: {
      true: 'flex-col items-end',
      false: `gap-3 rounded-[var(--rfr-thread-view-radius,var(--radius))] hover:bg-[var(--rfr-thread-view-bg-hover,hsl(var(--muted)/0.5))] transition-[background-color] ${motion}`,
    },
  },
  defaultVariants: {
    own: 'false',
  },
})

/** The line with name, time and actions; for the reader's own messages it runs from the right. */
export const conversationMessageHeaderVariants = cva({
  base: 'relative flex min-w-0 max-w-full items-baseline gap-2 leading-5',
  variants: {
    own: {
      true: 'flex-row-reverse',
      false: '',
    },
  },
  defaultVariants: {
    own: 'false',
  },
})

/** What the reader wrote takes the width it needs, and all there is while it is edited. */
export const conversationOwnColumnVariants = cva({
  base: 'mt-1 flex max-w-[80%] flex-col items-end',
  variants: {
    editing: {
      true: 'w-full',
      false: '',
    },
  },
  defaultVariants: {
    editing: 'false',
  },
})

/**
 * The renderer's own colours do not know this fill, so in the bubble its text,
 * links and code take the bubble's.
 */
export const conversationBubbleStyles = [
  'inline-block max-w-full rounded-[var(--rfr-conversation-bubble-radius,min(1rem,calc(var(--radius)_*_2)))] rounded-ee-[var(--rfr-conversation-bubble-radius-tail,min(0.25rem,var(--radius)))]',
  'bg-[var(--rfr-conversation-bubble-bg,hsl(var(--primary-soft,var(--accent))))] px-[var(--rfr-conversation-bubble-padding-x,0.75rem)] py-[var(--rfr-conversation-bubble-padding-y,0.5rem)] text-start text-[color:var(--rfr-conversation-bubble-fg,hsl(var(--foreground)))]',
  '[--rfr-markdown-renderer-fg:currentColor] [--rfr-markdown-renderer-heading-fg:currentColor] [--rfr-markdown-renderer-link:currentColor] [--rfr-markdown-renderer-link-hover:currentColor] [--rfr-markdown-renderer-code-fg:currentColor] [--rfr-markdown-renderer-marker:currentColor] [--rfr-markdown-renderer-quote-fg:currentColor] [--rfr-markdown-renderer-code-bg:color-mix(in_srgb,currentColor_8%,transparent)]',
].join(' ')

/** Sizes MarkdownRenderer for a message: gaps and headings of an article are too large for one. */
export const conversationMarkdownStyles = [
  '[--rfr-markdown-renderer-line-height:var(--rfr-conversation-line-height,1.5)] [--rfr-markdown-renderer-code-block-padding-x:0.75rem] [--rfr-markdown-renderer-code-block-padding-y:0.625rem]',
  '[&_p]:my-1.5 [&_pre]:my-2 [&_ul]:my-1.5 [&_ol]:my-1.5 [&_li]:my-0.5 [&_blockquote]:my-2 [&_table]:my-2',
  '[&_:is(h1,h2,h3)]:mb-1 [&_:is(h1,h2,h3)]:mt-3 [&_h1]:text-[length:1.15em] [&_h2]:text-[length:1.05em] [&_h3]:text-[length:1em]',
  '[&_img]:my-1.5 [&_img]:max-h-60 [&_img]:rounded-[var(--rfr-conversation-media-radius,calc(var(--radius)_-_2px))]',
  '[&>:first-child]:mt-0 [&>:last-child]:mb-0',
].join(' ')

/** The files of a message, under its text. */
export const conversationAttachmentsStyles = 'flex flex-wrap items-start gap-x-2'

export const conversationImageStyles =
  `mt-1.5 max-h-60 max-w-full ${line} border-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] rounded-[var(--rfr-conversation-media-radius,calc(var(--radius)_-_2px))] object-contain`

/** Added to ThreadView's attachment, which is no link. */
export const conversationAttachmentLinkStyles =
  `no-underline hover:border-[color:var(--rfr-conversation-composer-border-hover,hsl(var(--foreground)/0.25))] transition-[border-color] ${motion} ${ring}`

export const conversationTypingStyles = 'flex h-6 items-center gap-1'

export const conversationTypingDotStyles =
  'size-[var(--rfr-conversation-typing-dot-size,0.375rem)] animate-bounce rounded-full bg-[var(--rfr-conversation-typing-fg,hsl(var(--muted-foreground)))] motion-reduce:animate-none'

// ── a list of messages on its own ───────────────────────────────────────────

export const conversationLinesStyles =
  'm-0 flex list-none flex-col gap-[var(--rfr-conversation-gap,1rem)] [:where(&)]:p-4'

/**
 * One message with its picture, name and time: the picture level with the bubble,
 * the name above it and the time below. A long one leaves the other side of the
 * line free, so that it still shows whose it is.
 */
export const conversationLineVariants = cva({
  base: 'grid min-w-0',
  variants: {
    own: { true: 'justify-end justify-items-end', false: 'justify-start justify-items-start' },
    custom: { true: '', false: '' },
  },
  compoundVariants: [
    { own: 'true', custom: 'false', class: 'ps-12 grid-cols-[minmax(0,var(--rfr-conversation-bubble-max-width,40rem))_auto]' },
    { own: 'false', custom: 'false', class: 'pe-12 grid-cols-[auto_minmax(0,var(--rfr-conversation-bubble-max-width,40rem))]' },
    { own: 'true', custom: 'true', class: 'grid-cols-[minmax(0,1fr)_auto]' },
    { own: 'false', custom: 'true', class: 'grid-cols-[auto_minmax(0,1fr)]' },
  ],
  defaultVariants: { own: 'false', custom: 'false' },
})

/** The picture of who wrote it, on the outer side of the bubble. */
export const conversationLineAvatarVariants = cva({
  base: 'row-start-2 self-end',
  variants: { own: { true: 'col-start-2 ms-2', false: 'col-start-1 me-2' } },
  defaultVariants: { own: 'false' },
})

/** The name, the bubble and the time, below each other. */
export const conversationLinePartVariants = cva({
  base: 'min-w-0 max-w-full',
  variants: {
    own: { true: 'col-start-1', false: 'col-start-2' },
    part: { name: 'row-start-1 mb-1 px-1', bubble: 'row-start-2', time: 'row-start-3 mt-1 px-1' },
  },
  defaultVariants: { own: 'false', part: 'bubble' },
})

/** What the system says, in the middle of the talk. */
export const conversationNoticeStyles =
  'max-w-full self-center rounded-[var(--rfr-conversation-notice-radius,min(1rem,calc(var(--radius)_*_2)))] bg-[var(--rfr-conversation-notice-bg,hsl(var(--muted)))] px-3 py-1 text-center text-[length:var(--rfr-conversation-notice-font-size,var(--font-size-xs,0.75rem))] leading-4 [overflow-wrap:anywhere] text-[color:var(--rfr-conversation-notice-fg,hsl(var(--muted-foreground)))]'

/** The dots in a bubble, as high as a line of text, so that the answer takes the same place. */
export const conversationTypingLineStyles = 'flex h-[1lh] items-center gap-1'

export const conversationErrorStyles =
  'mt-1 break-words text-xs text-[color:var(--rfr-conversation-error-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The message an answer quotes; it opens the thread. */
export const conversationQuoteStyles =
  `mb-1 flex w-fit max-w-full cursor-pointer items-baseline gap-2 rounded-e-[var(--rfr-conversation-quote-radius,calc(var(--radius)_-_2px))] border-solid border-s-2 border-[color:var(--rfr-conversation-quote-border,hsl(var(--foreground)/0.2))] bg-[var(--rfr-conversation-quote-bg,hsl(var(--muted)))] px-2 py-1 text-start text-xs text-[color:var(--rfr-conversation-quote-fg,hsl(var(--muted-foreground)))] hover:bg-[var(--rfr-conversation-quote-bg-hover,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))] transition-[background-color] ${motion} ${ring}`

/** The number of replies, which opens them. */
export const conversationRepliesStyles =
  `mt-1.5 inline-flex cursor-pointer items-center gap-1.5 rounded-sm text-xs font-medium leading-4 text-[color:var(--rfr-conversation-link-fg,hsl(var(--primary-text,var(--primary))))] underline-offset-2 hover:underline ${ring}`

/**
 * Reply, React, Edit and Delete stand in the line with the name, so a message
 * is no higher for them. They show for the pointer and for the keyboard, and
 * always on a touch screen, which has no pointer to show them to. Hidden, they
 * take no room from the name; shown, they lie over the end of the line, or
 * before the reader's own name.
 */
export const conversationActionsVariants = cva({
  base: `flex shrink-0 self-center ${line} border-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] rounded-[var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))] bg-[var(--rfr-conversation-action-bg,hsl(var(--background)))] transition-opacity ${motion} [@media(hover:none)]:relative [@media(hover:none)]:border-transparent [@media(hover:none)]:bg-transparent`,
  variants: {
    own: {
      true: '-my-2',
      false: 'absolute end-0 top-1/2 -translate-y-1/2 [@media(hover:none)]:-my-2 [@media(hover:none)]:ms-auto [@media(hover:none)]:translate-y-0',
    },
    open: {
      true: 'opacity-100',
      false: 'opacity-0 group-hover/message:opacity-100 focus-within:opacity-100 [@media(hover:none)]:opacity-100',
    },
  },
  compoundVariants: [
    { own: 'true', open: 'true', class: 'relative' },
    { own: 'true', open: 'false', class: 'absolute group-hover/message:relative focus-within:relative' },
  ],
  defaultVariants: {
    own: 'false',
    open: 'false',
  },
})

const actionTones = cva({
  base: `${quiet} [--rfr-button-ring:var(--rfr-conversation-ring,hsl(var(--ring)))] h-6 px-1.5 ${motion}`,
  variants: {
    tone: {
      default: quietFgHover,
      destructive:
        '[--rfr-button-ghost-fg-hover:var(--rfr-conversation-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    tone: 'default',
  },
})

export const conversationActionVariants = (props?: { tone?: 'default' | 'destructive' }): string =>
  cn(buttonVariants({ variant: 'ghost', size: 'xs' }), actionTones(props))

/** Textarea, for a message that is being edited. */
export const conversationEditFieldStyles = `${textareaVariants()} resize-none`

/** Says which message in the thread the next one answers. */
export const conversationTargetStyles =
  `flex items-center gap-1.5 ${line} border-t-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] py-1.5 pe-2 ps-4 text-xs text-[color:var(--rfr-conversation-action-fg,hsl(var(--muted-foreground)))]`

// ── menus: the emoji of React, and the composer's commands, people and emoji ─

const menuSurface = `${menuSurfaceClass} ${menuPaddingClass} ${menuEnterClass}`

/** Opens under the actions and does not move the messages below. */
export const conversationEmojiMenuStyles = `absolute end-0 top-full z-20 mt-1 flex ${menuSurface}`

export const conversationEmojiButtonStyles =
  `flex size-[var(--rfr-menu-item-height,2rem)] shrink-0 cursor-pointer items-center justify-center text-base leading-none hover:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] ${menuRowRadiusClass} ${menuRingClass}`

export const conversationMenuStyles =
  `absolute bottom-full start-0 z-20 mb-1 max-h-80 w-72 max-w-full overflow-y-auto overflow-x-hidden ${menuSurface}`

export const conversationMenuHeadingStyles = menuLabelClass

export const conversationMenuItemVariants = cva({
  base: `group/item cursor-default text-start ${menuRowClass} ${menuRingClass}`,
  variants: {
    active: {
      true: menuRowActiveClass,
      false: '',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** In the row's own colour while it is active, like what stands at its end. */
export const conversationMenuIconVariants = cva({
  base: 'flex w-5 shrink-0 items-center justify-center',
  variants: {
    active: {
      true: '',
      false: 'text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

export const conversationMenuAvatarStyles =
  'size-5 rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))] bg-[var(--rfr-avatar-bg,hsl(var(--muted)))] object-cover'

export const conversationMenuHintVariants = cva({
  base: 'min-w-0 truncate ps-4 text-[length:var(--rfr-menu-shortcut-font-size,var(--font-size-xs,0.75rem))]',
  variants: {
    active: {
      true: '',
      false: 'text-[color:var(--rfr-menu-shortcut-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

// ── the composer ────────────────────────────────────────────────────────────

export const conversationComposerStyles = 'shrink-0 p-3'

/**
 * Field and buttons in one frame. While somebody writes only its outline
 * changes: a ring around something this large, all the time, is loud.
 */
export const conversationComposerCardStyles =
  `overflow-hidden rounded-[var(--rfr-conversation-composer-radius,min(1rem,calc(var(--radius)_*_2)))] border-solid border-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-conversation-composer-border,hsl(var(--input)))] bg-[var(--rfr-conversation-composer-bg,hsl(var(--background)))] [box-shadow:var(--rfr-conversation-composer-shadow,var(--shadow-sm))] hover:border-[color:var(--rfr-conversation-composer-border-hover,hsl(var(--foreground)/0.25))] has-[textarea:focus]:border-[color:var(--rfr-conversation-composer-border-focus,hsl(var(--ring)))] transition-[border-color] ${motion}`

/** It grows with its text where the browser can, and scrolls from there on. */
export const conversationComposerFieldStyles =
  `block max-h-40 w-full resize-none bg-transparent px-4 pb-2 pt-3 text-[length:var(--rfr-conversation-composer-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-conversation-composer-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-conversation-fg,hsl(var(--foreground)))] outline-none [field-sizing:content] placeholder:text-[color:var(--rfr-conversation-composer-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] ${touchTextClass}`

export const conversationComposerBarStyles = 'flex items-end gap-2 px-2 pb-2'

/**
 * The groups wrap where there is no room for all, as in a thread. Each has a
 * line before it; the one at the start of a row lies outside the box and is
 * clipped.
 */
export const conversationToolsStyles = 'min-h-[var(--rfr-conversation-send-size,2.25rem)] min-w-0 flex-1 overflow-hidden'

export const conversationToolsRowStyles =
  '-ms-[0.5625rem] flex min-h-[var(--rfr-conversation-send-size,2.25rem)] flex-wrap content-center items-center'

export const conversationToolGroupStyles =
  "relative flex items-center gap-0.5 ps-[0.5625rem] before:absolute before:inset-y-1.5 before:start-1 before:w-px before:bg-[var(--rfr-conversation-border,hsl(var(--border)))] before:content-['']"

export const conversationSendStyles =
  `inline-flex size-[var(--rfr-conversation-send-size,2.25rem)] shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-conversation-send-radius,var(--radius-pill,9999px))] bg-[var(--rfr-button-bg,hsl(var(--primary)))] text-[color:var(--rfr-button-fg,hsl(var(--primary-foreground)))] enabled:hover:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))] disabled:cursor-default disabled:bg-[var(--rfr-conversation-send-bg-disabled,hsl(var(--muted)))] disabled:text-[color:var(--rfr-conversation-send-fg-disabled,hsl(var(--muted-foreground)))] transition-[color,background-color] ${motion} focus-visible:[outline:2px_solid_var(--rfr-conversation-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-4px]`

/** An error above the field, whole: what went wrong may stand at its end. */
export const conversationComposerErrorStyles =
  `flex items-start gap-3 ${line} border-b-[length:var(--rfr-conversation-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-conversation-error-bg,hsl(var(--destructive-text,var(--destructive))/0.06))] px-4 py-2 text-xs text-[color:var(--rfr-conversation-error-fg,hsl(var(--destructive-text,var(--destructive))))]`

/** A button that is no more than a few words in a line: Retry, Reply to thread instead. */
export const conversationTextButtonStyles =
  `shrink-0 cursor-pointer rounded-sm font-medium underline underline-offset-2 ${ring}`

export const conversationChipsStyles = 'flex flex-wrap gap-1.5 px-3 pt-3'

export const conversationChipStyles =
  'inline-flex max-w-full items-center gap-1 rounded-[var(--rfr-conversation-chip-radius,calc(var(--radius)_-_2px))] bg-[var(--rfr-conversation-chip-bg,hsl(var(--muted)))] py-0.5 pe-0.5 ps-2 text-xs text-[color:var(--rfr-conversation-fg,hsl(var(--foreground)))]'

/** Paths of the drawn icons, on a 24 px grid. */
export const conversationIconPaths = {
  close: 'M18 6 6 18M6 6l12 12',
  answer: 'm15 10 5 5-5 5M4 4v7a4 4 0 0 0 4 4h12',
  send: 'M12 19V5M5 12l7-7 7 7',
} as const
