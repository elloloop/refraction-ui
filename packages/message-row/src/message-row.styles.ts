import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a message row reads. The buttons in its toolbar follow
 * Button (`--rfr-button-*`, `--rfr-icon-button-*`), the menu under "More
 * actions" follows every menu (`--rfr-menu-*`).
 */
export const messageRowTokens: TokenContract = {
  name: 'message-row',
  tokens: {
    bg: { variable: '--rfr-message-row-bg', fallback: 'transparent', description: 'Fill of a row' },
    'bg-active': { variable: '--rfr-message-row-bg-active', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill of the row under the pointer, or with the focus inside' },
    fg: { variable: '--rfr-message-row-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the message' },
    radius: { variable: '--rfr-message-row-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of a row and of its highlight' },
    'padding-x': { variable: '--rfr-message-row-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-message-row-padding-y', fallback: '0.375rem', description: 'Room above and below' },
    gap: { variable: '--rfr-message-row-gap', fallback: '0.75rem', description: 'Room between the avatar and the message' },
    'font-size': { variable: '--rfr-message-row-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name and the message' },
    'line-height': { variable: '--rfr-message-row-line-height', fallback: '1.25rem', description: 'Height of a line of the message' },
    'author-fg': { variable: '--rfr-message-row-author-fg', fallback: 'hsl(var(--foreground))', description: 'Name of the author' },
    'author-font-weight': { variable: '--rfr-message-row-author-font-weight', fallback: '600', description: 'Weight of the name' },
    'meta-fg': { variable: '--rfr-message-row-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Time, labels, status, "(edited)", the quote and a deleted message' },
    'meta-font-size': { variable: '--rfr-message-row-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time, labels, status and "(edited)"' },
    'avatar-radius': { variable: '--rfr-message-row-avatar-radius', fallback: 'var(--rfr-avatar-radius,var(--avatar-radius,9999px))', description: 'Corners the avatar is cut to' },
    'quote-border': { variable: '--rfr-message-row-quote-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Rule beside a quote' },
    'quote-border-width': { variable: '--rfr-message-row-quote-border-width', fallback: '2px', description: 'Width of that rule' },
    'highlight-bg': { variable: '--rfr-message-row-highlight-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill of a message somebody jumped to' },
    'highlight-border': { variable: '--rfr-message-row-highlight-border', fallback: 'hsl(var(--primary))', description: 'Edge of that message' },
    'highlight-border-width': { variable: '--rfr-message-row-highlight-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that edge' },
    'toolbar-bg': { variable: '--rfr-message-row-toolbar-bg', fallback: 'hsl(var(--popover))', description: 'Fill of the toolbar' },
    'toolbar-fg': { variable: '--rfr-message-row-toolbar-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Icons in the toolbar' },
    'toolbar-border': { variable: '--rfr-message-row-toolbar-border', fallback: 'hsl(var(--border))', description: 'Outline of the toolbar' },
    'toolbar-border-width': { variable: '--rfr-message-row-toolbar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of the toolbar' },
    'toolbar-radius': { variable: '--rfr-message-row-toolbar-radius', fallback: 'calc(var(--button-radius,calc(var(--radius) - 2px)) + 2px)', description: 'Corners of the toolbar: those of the buttons plus the room around them' },
    'toolbar-shadow': { variable: '--rfr-message-row-toolbar-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the toolbar' },
    'destructive-fg': { variable: '--rfr-message-row-destructive-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'An action that destroys something' },
    ring: { variable: '--rfr-message-row-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a row that can be tapped' },
    duration: { variable: '--rfr-message-row-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the toolbar takes to appear' },
  },
}

const metaTextClass =
  'text-[length:var(--rfr-message-row-meta-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-message-row-meta-fg,hsl(var(--muted-foreground)))]'

const revealClass =
  'transition-opacity duration-[var(--rfr-message-row-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

/**
 * The row. `active` (hovered or focus inside) gives a quiet background so the
 * reader can see which row the toolbar belongs to. The row is only focusable
 * when it has a tap action, so it carries the shared focus ring.
 *
 * `outgoing` is the reader's own message: the avatar and the words stand at the
 * end of the line. What is inside follows the `data-outgoing` of the row.
 */
export const messageRowVariants = cva({
  base: [
    'group relative flex gap-[var(--rfr-message-row-gap,0.75rem)] rounded-[var(--rfr-message-row-radius,calc(var(--radius)_-_2px))]',
    'px-[var(--rfr-message-row-padding-x,1rem)] py-[var(--rfr-message-row-padding-y,0.375rem)]',
    'text-[length:var(--rfr-message-row-font-size,var(--font-size-sm,0.875rem))] leading-[var(--rfr-message-row-line-height,1.25rem)] text-[color:var(--rfr-message-row-fg,hsl(var(--foreground)))]',
    'focus-visible:[outline:2px_solid_var(--rfr-message-row-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
  ].join(' '),
  variants: {
    active: {
      true: 'bg-[var(--rfr-message-row-bg-active,hsl(var(--muted)/0.5))]',
      false: 'bg-[var(--rfr-message-row-bg,transparent)]',
    },
    outgoing: {
      true: 'flex-row-reverse',
      false: '',
    },
  },
  defaultVariants: {
    active: 'false',
    outgoing: 'false',
  },
})

/**
 * Jump-target highlight, painted on an overlay behind the content so it never
 * fights the row's own background. The inset edge is a shape cue, so the
 * highlight is not carried by colour alone. Only `fading` transitions
 * (duration matches `MESSAGE_ROW_HIGHLIGHT_FADE_MS`); reduced motion never
 * reaches `fading`, and `motion-reduce:transition-none` backs that up.
 */
export const messageRowHighlightVariants = cva({
  base: 'pointer-events-none absolute inset-0 rounded-[var(--rfr-message-row-radius,calc(var(--radius)_-_2px))] bg-[var(--rfr-message-row-highlight-bg,hsl(var(--primary-soft,var(--accent))))] [box-shadow:inset_0_0_0_var(--rfr-message-row-highlight-border-width,max(1px,var(--border-width,1px)))_var(--rfr-message-row-highlight-border,hsl(var(--primary)))]',
  variants: {
    phase: {
      on: 'opacity-100',
      fading: 'opacity-0 transition-opacity duration-1000 ease-out motion-reduce:transition-none',
      off: 'opacity-0',
    },
  },
  defaultVariants: {
    phase: 'off',
  },
})

/** Avatar column. Its width is set inline from `avatarSize`. */
export const messageRowGutterClass = 'relative flex shrink-0 justify-end group-data-[outgoing]:justify-start'

/** Wrapper that sizes whatever avatar node the consumer passes. */
export const messageRowAvatarClass =
  'mt-0.5 inline-flex shrink-0 items-center justify-center overflow-hidden rounded-[var(--rfr-message-row-avatar-radius,var(--rfr-avatar-radius,var(--avatar-radius,9999px)))] [&>*]:h-full [&>*]:w-full'

/**
 * Continuation rows show their time in the gutter on hover / focus only. It is
 * hidden with opacity (not `display`) so it stays in the accessibility tree
 * and keeps naming the row.
 */
export const messageRowGutterTimeVariants = cva({
  base: `whitespace-nowrap pt-0.5 tabular-nums ${metaTextClass} ${revealClass}`,
  variants: {
    visible: {
      true: 'opacity-100',
      false: 'opacity-0',
    },
  },
  defaultVariants: {
    visible: 'false',
  },
})

export const messageRowContentClass =
  'relative min-w-0 flex-1 group-data-[outgoing]:flex group-data-[outgoing]:flex-col group-data-[outgoing]:items-end'

export const messageRowHeaderClass = 'flex flex-wrap items-baseline gap-x-2 group-data-[outgoing]:justify-end'

export const messageRowAuthorClass =
  'min-w-0 break-words text-[color:var(--rfr-message-row-author-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-message-row-author-font-weight,600)]'

export const messageRowTimeClass = `whitespace-nowrap tabular-nums ${metaTextClass}`

/** "Forwarded · author", bot badge… */
export const messageRowLabelsClass = `inline-flex flex-wrap items-center gap-1.5 ${metaTextClass}`

/** Reply preview. The rule is a shape cue that this is quoted, not new, text. */
export const messageRowQuoteClass =
  'my-0.5 max-w-full break-words border-s-[length:var(--rfr-message-row-quote-border-width,2px)] border-solid border-[color:var(--rfr-message-row-quote-border,hsl(var(--foreground)/0.2))] ps-2 text-[color:var(--rfr-message-row-meta-fg,hsl(var(--muted-foreground)))]'

/** Body plus its trailing edited marker and status. */
export const messageRowBodyLineClass =
  'flex max-w-full flex-wrap items-baseline gap-x-1.5 group-data-[outgoing]:justify-end'

/** `select-text` keeps the body selectable even inside a parent that disables selection. */
export const messageRowBodyClass = 'min-w-0 select-text whitespace-pre-wrap break-words'

export const messageRowEditedClass = metaTextClass

export const messageRowStatusClass = `inline-flex items-center ${metaTextClass}`

/** Italic + the explicit text say "deleted"; colour only supports it. */
export const messageRowTombstoneClass =
  'min-w-0 select-text break-words italic text-[color:var(--rfr-message-row-meta-fg,hsl(var(--muted-foreground)))]'

export const messageRowFooterClass = 'mt-1.5'

/** What a menu that a held finger opened stands beside: the place of the finger, set inline. */
export const messageRowHeldAnchorClass = 'pointer-events-none fixed size-0'

/**
 * Floating toolbar: at the top of the row, inside it, at the trailing edge, so
 * that it never covers what stands above the row, such as a header the rows
 * scroll under; at the other edge of a row of the reader's own. Hidden with opacity +
 * `pointer-events-none` (not `display`) so its buttons stay in the Tab order
 * and focusing one reveals it.
 */
export const messageRowToolbarVariants = cva({
  base: [
    'absolute top-0 end-[var(--rfr-message-row-padding-x,1rem)] z-10 flex items-center gap-0.5 p-0.5',
    'group-data-[outgoing]:end-auto group-data-[outgoing]:start-[var(--rfr-message-row-padding-x,1rem)]',
    'rounded-[var(--rfr-message-row-toolbar-radius,calc(var(--button-radius,calc(var(--radius)_-_2px))_+_2px))]',
    'border-solid border-[length:var(--rfr-message-row-toolbar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-message-row-toolbar-border,hsl(var(--border)))]',
    'bg-[var(--rfr-message-row-toolbar-bg,hsl(var(--popover)))] text-[color:var(--rfr-message-row-toolbar-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-message-row-toolbar-shadow,var(--shadow-sm))]',
    revealClass,
  ].join(' '),
  variants: {
    visible: {
      true: 'opacity-100',
      false: 'pointer-events-none opacity-0',
    },
  },
  defaultVariants: {
    visible: 'false',
  },
})

/** Consumer quick-reaction slot inside the toolbar. */
export const messageRowToolbarLeadingClass = 'flex items-center gap-0.5'

/** Destructive inline action; the label (tooltip + name) says what it does. */
export const messageRowDestructiveActionClass =
  'text-[color:var(--rfr-message-row-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] hover:text-[color:var(--rfr-message-row-destructive-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** A destructive menu item keeps its colour while the menu marks it. */
export const messageRowMenuItemVariants = cva({
  base: '',
  variants: {
    destructive: {
      true: 'text-[color:var(--rfr-message-row-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] focus:text-[color:var(--rfr-message-row-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] data-[highlighted]:text-[color:var(--rfr-message-row-destructive-fg,hsl(var(--destructive-text,var(--destructive))))]',
      false: '',
    },
  },
  defaultVariants: {
    destructive: 'false',
  },
})

/** Icon wrapper inside an overflow menu item. */
export const messageRowMenuIconClass =
  'inline-flex size-[var(--rfr-menu-icon-size,1rem)] shrink-0 items-center justify-center [&>svg]:h-full [&>svg]:w-full'
