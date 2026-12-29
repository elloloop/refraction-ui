import { avatarFallbackVariants, avatarImageVariants, avatarVariants } from '@refraction-ui/avatar'
import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a thread reads. A brand sets any of them; each falls
 * back to the theme's tokens. The avatars also follow Avatar's fill, text and
 * corners (`--rfr-avatar-bg`, `--rfr-avatar-fg`, `--rfr-avatar-radius`).
 */
export const threadViewTokens: TokenContract = {
  name: 'thread-view',
  tokens: {
    gap: { variable: '--rfr-thread-view-gap', fallback: '0.25rem', description: 'Room between messages' },
    radius: { variable: '--rfr-thread-view-radius', fallback: 'var(--radius)', description: 'Corners of a message under the pointer' },
    'bg-hover': { variable: '--rfr-thread-view-bg-hover', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill of a message under the pointer' },
    'padding-x': { variable: '--rfr-thread-view-padding-x', fallback: '1rem', description: 'Room left and right of a message' },
    'padding-y': { variable: '--rfr-thread-view-padding-y', fallback: '0.5rem', description: 'Room above and below a message' },
    fg: { variable: '--rfr-thread-view-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a message' },
    'font-size': { variable: '--rfr-thread-view-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the author and the message' },
    'line-height': { variable: '--rfr-thread-view-line-height', fallback: '1.25rem', description: 'Height of a line of the message and of the name' },
    'author-fg': { variable: '--rfr-thread-view-author-fg', fallback: 'hsl(var(--foreground))', description: 'Name of the author' },
    'author-font-weight': { variable: '--rfr-thread-view-author-font-weight', fallback: '600', description: 'Weight of the name' },
    'meta-fg': { variable: '--rfr-thread-view-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Time, "(edited)" and the size of a file' },
    'meta-font-size': { variable: '--rfr-thread-view-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of those' },
    'avatar-size': { variable: '--rfr-thread-view-avatar-size', fallback: '2.25rem', description: 'Width and height of the avatar' },
    'avatar-gap': { variable: '--rfr-thread-view-avatar-gap', fallback: '0.75rem', description: 'Room between the avatar and the words' },
    indent: { variable: '--rfr-thread-view-indent', fallback: 'calc(var(--rfr-thread-view-avatar-size,2.25rem) + var(--rfr-thread-view-avatar-gap,0.75rem))', description: 'How far the answers to a message step in; the answers to answers take half of it' },
    'replies-fg': { variable: '--rfr-thread-view-replies-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Number of answers, which opens them' },
    'reaction-height': { variable: '--rfr-thread-view-reaction-height', fallback: '1.5rem', description: 'Height of a reaction' },
    'reaction-radius': { variable: '--rfr-thread-view-reaction-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a reaction' },
    'reaction-bg': { variable: '--rfr-thread-view-reaction-bg', fallback: 'hsl(var(--background))', description: 'Fill of a reaction' },
    'reaction-fg': { variable: '--rfr-thread-view-reaction-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a reaction' },
    'reaction-border': { variable: '--rfr-thread-view-reaction-border', fallback: 'hsl(var(--border))', description: 'Outline of a reaction' },
    'reaction-bg-hover': { variable: '--rfr-thread-view-reaction-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of a reaction under the pointer' },
    'reaction-bg-pressed': { variable: '--rfr-thread-view-reaction-bg-pressed', fallback: 'linear-gradient(hsl(var(--primary)/0.08) 0 0) var(--rfr-thread-view-reaction-bg,hsl(var(--background)))', description: 'Fill of a reaction the reader added: a tint over the usual fill, as in a reaction bar' },
    'reaction-fg-pressed': { variable: '--rfr-thread-view-reaction-fg-pressed', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of a reaction the reader added' },
    'reaction-border-pressed': { variable: '--rfr-thread-view-reaction-border-pressed', fallback: 'hsl(var(--primary))', description: 'Outline of a reaction the reader added' },
    'action-radius': { variable: '--rfr-thread-view-action-radius', fallback: 'var(--button-radius,calc(var(--radius) - 2px))', description: 'Corners of the Reply button' },
    'action-bg': { variable: '--rfr-thread-view-action-bg', fallback: 'hsl(var(--background))', description: 'Fill of the Reply button' },
    'action-fg': { variable: '--rfr-thread-view-action-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the Reply button' },
    'action-border': { variable: '--rfr-thread-view-action-border', fallback: 'hsl(var(--border))', description: 'Outline of the Reply button' },
    'action-bg-hover': { variable: '--rfr-thread-view-action-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the Reply button under the pointer' },
    'action-fg-hover': { variable: '--rfr-thread-view-action-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the Reply button under the pointer' },
    'action-shadow': { variable: '--rfr-thread-view-action-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the Reply button' },
    'attachment-radius': { variable: '--rfr-thread-view-attachment-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of an attachment' },
    'attachment-bg': { variable: '--rfr-thread-view-attachment-bg', fallback: 'hsl(var(--background))', description: 'Fill of an attachment' },
    'attachment-bg-hover': { variable: '--rfr-thread-view-attachment-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of an attachment that opens, under the pointer' },
    'attachment-fg': { variable: '--rfr-thread-view-attachment-fg', fallback: 'hsl(var(--foreground))', description: 'Text of an attachment' },
    'attachment-border': { variable: '--rfr-thread-view-attachment-border', fallback: 'hsl(var(--border))', description: 'Outline of an attachment' },
    'border-width': { variable: '--rfr-thread-view-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of reactions, attachments and the Reply button' },
    ring: { variable: '--rfr-thread-view-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-thread-view-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
  },
}

/**
 * Keyboard focus indicator for the thread's own controls. Every focusable
 * element the thread renders carries it, so keyboard users can see where they
 * are without relying on a global `:focus-visible` rule in the host app.
 */
const threadFocusRingStyles =
  'focus-visible:[outline:2px_solid_var(--rfr-thread-view-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

const threadMotionStyles =
  'duration-[var(--rfr-thread-view-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

const threadOutlineStyles =
  'border-solid border-[length:var(--rfr-thread-view-border-width,max(1px,var(--border-width,1px)))]'

const threadMetaStyles =
  'text-[length:var(--rfr-thread-view-meta-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-thread-view-meta-fg,hsl(var(--muted-foreground)))]'

export const threadContainerStyles =
  'flex flex-col gap-[var(--rfr-thread-view-gap,0.25rem)]'

export const threadMessageStyles =
  `group relative flex gap-[var(--rfr-thread-view-avatar-gap,0.75rem)] px-[var(--rfr-thread-view-padding-x,1rem)] py-[var(--rfr-thread-view-padding-y,0.5rem)] rounded-[var(--rfr-thread-view-radius,var(--radius))] hover:bg-[var(--rfr-thread-view-bg-hover,hsl(var(--muted)/0.5))] transition-[background-color] ${threadMotionStyles}`

/** An Avatar, centred on the first two lines, the name and the start of the message. */
export const threadAvatarStyles =
  `${avatarVariants()} mt-0.5 [--rfr-avatar-size:var(--rfr-thread-view-avatar-size,2.25rem)]`

/** The author's photo in it. */
export const threadAvatarImageStyles = avatarImageVariants()

/** The author's initial, where there is no photo. */
export const threadAvatarInitialStyles = avatarFallbackVariants()

export const threadContentStyles =
  'flex-1 min-w-0'

/** The line with the name and the time. */
export const threadHeaderStyles =
  'flex min-w-0 flex-wrap items-baseline gap-x-2 pe-16 leading-[var(--rfr-thread-view-line-height,1.25rem)]'

export const threadAuthorStyles =
  'truncate text-[length:var(--rfr-thread-view-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-thread-view-author-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-thread-view-author-font-weight,600)]'

export const threadTimestampStyles =
  `shrink-0 whitespace-nowrap tabular-nums ${threadMetaStyles}`

export const threadBodyStyles =
  'text-[length:var(--rfr-thread-view-font-size,var(--font-size-sm,0.875rem))] leading-[var(--rfr-thread-view-line-height,1.25rem)] text-[color:var(--rfr-thread-view-fg,hsl(var(--foreground)))] whitespace-pre-wrap break-words'

export const threadReactionsStyles =
  'flex flex-wrap gap-1 mt-1.5'

/**
 * A reaction pill; `reacted` marks the reactions the current user added. One that
 * is not `interactive` is shown only, and does not answer to the pointer.
 */
export const threadReactionVariants = cva({
  base: `inline-flex h-[var(--rfr-thread-view-reaction-height,1.5rem)] items-center rounded-[var(--rfr-thread-view-reaction-radius,var(--radius-pill,9999px))] ${threadOutlineStyles} px-2 text-[length:var(--rfr-thread-view-meta-font-size,var(--font-size-xs,0.75rem))] font-medium tabular-nums transition-[background-color,border-color] ${threadMotionStyles} ${threadFocusRingStyles}`,
  variants: {
    reacted: {
      true: 'border-[color:var(--rfr-thread-view-reaction-border-pressed,hsl(var(--primary)))] [background:var(--rfr-thread-view-reaction-bg-pressed,linear-gradient(hsl(var(--primary)/0.08)_0_0)_var(--rfr-thread-view-reaction-bg,hsl(var(--background))))] text-[color:var(--rfr-thread-view-reaction-fg-pressed,hsl(var(--primary-text,var(--primary))))]',
      false: 'border-[color:var(--rfr-thread-view-reaction-border,hsl(var(--border)))] bg-[var(--rfr-thread-view-reaction-bg,hsl(var(--background)))] text-[color:var(--rfr-thread-view-reaction-fg,hsl(var(--foreground)))]',
    },
    interactive: {
      true: 'cursor-pointer',
      false: 'cursor-default',
    },
  },
  compoundVariants: [
    { reacted: 'false', interactive: 'true', class: 'hover:bg-[var(--rfr-thread-view-reaction-bg-hover,hsl(var(--muted)))]' },
  ],
  defaultVariants: {
    reacted: 'false',
    interactive: 'true',
  },
})

/** Says how many replies there are. It opens nothing, so it does not look like a link. */
export const threadReplyIndicatorStyles =
  `flex items-center gap-1.5 mt-1.5 font-medium leading-4 ${threadMetaStyles}`

/** The button that says how many answers a message has, and shows or hides them. */
export const threadRepliesToggleStyles =
  `inline-flex items-center gap-0.5 mt-1 py-0.5 cursor-pointer rounded-[calc(var(--radius)_-_2px)] font-medium leading-4 tabular-nums underline-offset-2 hover:underline text-[length:var(--rfr-thread-view-meta-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-thread-view-replies-fg,hsl(var(--primary-text,var(--primary))))] ${threadFocusRingStyles}`

/** The arrow after it, which turns round while the answers show. */
export const threadRepliesIconVariants = cva({
  base: `size-4 shrink-0 transition-transform ${threadMotionStyles}`,
  variants: {
    open: {
      true: 'rotate-180',
      false: 'rotate-0',
    },
  },
  defaultVariants: {
    open: 'false',
  },
})

/** The answers to a message, under the words they answer. */
export const threadRepliesVariants = cva({
  base: 'flex flex-col gap-[var(--rfr-thread-view-gap,0.25rem)] [&[hidden]]:hidden',
  variants: {
    nested: {
      true: 'ms-[calc(var(--rfr-thread-view-indent,calc(var(--rfr-thread-view-avatar-size,2.25rem)_+_var(--rfr-thread-view-avatar-gap,0.75rem)))_/_2)]',
      false: 'ms-[var(--rfr-thread-view-indent,calc(var(--rfr-thread-view-avatar-size,2.25rem)_+_var(--rfr-thread-view-avatar-gap,0.75rem)))]',
    },
  },
  defaultVariants: {
    nested: 'false',
  },
})

/** The drawn icons, beside the number of replies and the name of an attachment. */
export const threadIconStyles =
  'size-3.5 shrink-0'

/**
 * The message actions are revealed on hover; `focus-within` reveals them for
 * keyboard users too, so a focused action is never invisible. A touch screen
 * has no hover, so there they always show. They sit over the message's end
 * corner and take no room under it.
 */
export const threadActionsStyles =
  `absolute end-[var(--rfr-thread-view-padding-x,1rem)] top-[calc(var(--rfr-thread-view-padding-y,0.5rem)_-_0.125rem)] flex items-center gap-1 opacity-0 group-hover:opacity-100 focus-within:opacity-100 [@media(hover:none)]:opacity-100 transition-opacity ${threadMotionStyles}`

/** Button's outlined variant, lower than the smallest button: it stays inside the message. */
export const threadReplyButtonStyles =
  `${buttonVariants({ variant: 'outline', size: 'xs' })} h-6 cursor-pointer ${threadMotionStyles} [--rfr-button-radius:var(--rfr-thread-view-action-radius,var(--button-radius,calc(var(--radius)_-_2px)))] [--rfr-button-border-width:var(--rfr-thread-view-border-width,max(1px,var(--border-width,1px)))] [--rfr-button-border:var(--rfr-thread-view-action-border,hsl(var(--border)))] [--rfr-button-shadow:var(--rfr-thread-view-action-shadow,var(--shadow-sm))] [--rfr-button-font-size-xs:var(--rfr-thread-view-meta-font-size,var(--font-size-xs,0.75rem))] [--rfr-button-outline-bg:var(--rfr-thread-view-action-bg,hsl(var(--background)))] [--rfr-button-outline-fg:var(--rfr-thread-view-action-fg,hsl(var(--foreground)))] [--rfr-button-outline-bg-hover:var(--rfr-thread-view-action-bg-hover,hsl(var(--accent)))] [--rfr-button-outline-fg-hover:var(--rfr-thread-view-action-fg-hover,hsl(var(--accent-foreground)))] [--rfr-button-ring:var(--rfr-thread-view-ring,hsl(var(--ring)))]`

export const threadAttachmentStyles =
  `flex w-fit max-w-full items-center gap-2 mt-1.5 px-2.5 py-1.5 rounded-[var(--rfr-thread-view-attachment-radius,calc(var(--radius)_-_2px))] ${threadOutlineStyles} border-[color:var(--rfr-thread-view-attachment-border,hsl(var(--border)))] bg-[var(--rfr-thread-view-attachment-bg,hsl(var(--background)))] text-[length:var(--rfr-thread-view-meta-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-thread-view-attachment-fg,hsl(var(--foreground)))]`

/** Added to an attachment that can be opened. */
export const threadAttachmentLinkStyles =
  `cursor-pointer no-underline underline-offset-2 hover:underline hover:bg-[var(--rfr-thread-view-attachment-bg-hover,hsl(var(--muted)))] transition-[background-color] ${threadMotionStyles} ${threadFocusRingStyles}`

/** Around an attachment that is a picture. */
export const threadAttachmentImageLinkStyles =
  `block w-fit max-w-full mt-1.5 rounded-[var(--rfr-thread-view-attachment-radius,calc(var(--radius)_-_2px))] ${threadFocusRingStyles}`

/** That picture. */
export const threadAttachmentImageStyles =
  `block h-auto max-h-80 w-auto max-w-[min(100%,20rem)] object-cover rounded-[var(--rfr-thread-view-attachment-radius,calc(var(--radius)_-_2px))] ${threadOutlineStyles} border-[color:var(--rfr-thread-view-attachment-border,hsl(var(--border)))]`

/** The size of a file, after its name. */
export const threadAttachmentSizeStyles =
  `shrink-0 tabular-nums ${threadMetaStyles}`

export const threadEditedStyles =
  `shrink-0 whitespace-nowrap ${threadMetaStyles}`

/** Paths of the drawn icons, on a 24 px grid. */
export const threadIconPaths = {
  reply: 'M7.9 20A9 9 0 1 0 4 16.1L2 22Z',
  attachment:
    'm21.44 11.05-9.19 9.19a6 6 0 0 1-8.49-8.49l8.57-8.57A4 4 0 1 1 18 8.84l-8.59 8.57a2 2 0 0 1-2.83-2.83l8.49-8.48',
  replies: 'm6 9 6 6 6-6',
} as const
