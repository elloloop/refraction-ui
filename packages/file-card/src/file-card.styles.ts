import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a file card, on any element around it. */
export const fileCardTokens = {
  name: 'file-card',
  tokens: {
    bg: { variable: '--rfr-file-card-bg', fallback: 'hsl(var(--card))', description: 'Fill of the card' },
    bgHover: { variable: '--rfr-file-card-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--card)),hsl(var(--muted)) 50%)', description: 'Fill of a card that opens, under the pointer' },
    bgActive: { variable: '--rfr-file-card-bg-active', fallback: 'color-mix(in srgb,hsl(var(--card)),hsl(var(--muted)) 80%)', description: 'Fill of a card that opens, while pressed' },
    border: { variable: '--rfr-file-card-border', fallback: 'hsl(var(--border))', description: 'Line around the card' },
    borderFailed: { variable: '--rfr-file-card-border-failed', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.4)', description: 'That line when the upload failed' },
    borderWidth: { variable: '--rfr-file-card-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    radius: { variable: '--rfr-file-card-radius', fallback: 'var(--radius)', description: 'Corners of the card' },
    shadow: { variable: '--rfr-file-card-shadow', fallback: 'none', description: 'Shadow of the card' },
    padding: { variable: '--rfr-file-card-padding', fallback: '0.75rem', description: 'Room inside the card' },
    gap: { variable: '--rfr-file-card-gap', fallback: '0.75rem', description: 'Room between icon, text and buttons' },
    maxWidth: { variable: '--rfr-file-card-max-width', fallback: '24rem', description: 'Greatest width of a card that is given none' },
    ring: { variable: '--rfr-file-card-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring, around the whole card' },
    'ring-width': { variable: '--rfr-file-card-ring-width', fallback: '2px', description: 'Width of that ring' },
    duration: { variable: '--rfr-file-card-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover changes' },
    iconBg: { variable: '--rfr-file-card-icon-bg', fallback: 'hsl(var(--muted))', description: 'Tile behind the icon' },
    iconFg: { variable: '--rfr-file-card-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The icon' },
    iconBgFailed: { variable: '--rfr-file-card-icon-bg-failed', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'That tile when the upload failed' },
    iconRadius: { variable: '--rfr-file-card-icon-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of that tile' },
    iconSize: { variable: '--rfr-file-card-icon-size', fallback: '2.5rem', description: 'Width and height of that tile' },
    nameFg: { variable: '--rfr-file-card-name-fg', fallback: 'hsl(var(--card-foreground))', description: 'The name' },
    nameFontSize: { variable: '--rfr-file-card-name-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the name' },
    nameFontWeight: { variable: '--rfr-file-card-name-font-weight', fallback: '500', description: 'Weight of the name' },
    metaFg: { variable: '--rfr-file-card-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Kind, size and how far the upload is' },
    metaFontSize: { variable: '--rfr-file-card-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of that text, and of the reason below it' },
    errorFg: { variable: '--rfr-file-card-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Icon and reason of an upload that failed' },
    progressBg: { variable: '--rfr-file-card-progress-bg', fallback: 'hsl(var(--muted-foreground)/0.2)', description: 'Track of the progress bar' },
    progressFg: { variable: '--rfr-file-card-progress-fg', fallback: 'hsl(var(--primary))', description: 'Filled part of the progress bar' },
    progressHeight: { variable: '--rfr-file-card-progress-height', fallback: '0.25rem', description: 'Height of the progress bar' },
  },
} satisfies TokenContract

/**
 * Card shell. `relative` anchors the stretched open control's `::after`
 * overlay; `isolate` keeps the actions' `z-10` local to the card.
 */
export const fileCardVariants = cva({
  base: [
    'relative isolate flex w-full flex-wrap items-center gap-[var(--rfr-file-card-gap,0.75rem)] [:where(&)]:max-w-[var(--rfr-file-card-max-width,24rem)]',
    'rounded-[var(--rfr-file-card-radius,var(--radius))] border-[length:var(--rfr-file-card-border-width,max(1px,var(--border-width,1px)))] border-solid',
    'bg-[var(--rfr-file-card-bg,hsl(var(--card)))] p-[var(--rfr-file-card-padding,0.75rem)] [box-shadow:var(--rfr-file-card-shadow,none)]',
    'transition-colors duration-[var(--rfr-file-card-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  ].join(' '),
  variants: {
    status: {
      uploading: 'border-[color:var(--rfr-file-card-border,hsl(var(--border)))]',
      failed: 'border-[color:var(--rfr-file-card-border-failed,hsl(var(--destructive-text,var(--destructive))/0.4))]',
      done: 'border-[color:var(--rfr-file-card-border,hsl(var(--border)))]',
    },
    interactive: {
      true: [
        'hover:bg-[var(--rfr-file-card-bg-hover,color-mix(in_srgb,hsl(var(--card)),hsl(var(--muted))_50%))]',
        // Pressed only by the control that opens the file, not by the buttons.
        '[&:has([data-file-card-open]:active)]:bg-[var(--rfr-file-card-bg-active,color-mix(in_srgb,hsl(var(--card)),hsl(var(--muted))_80%))]',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    status: 'done',
    interactive: 'false',
  },
})

/** Square tile behind the kind glyph (or a custom icon/thumbnail). */
export const fileCardIconVariants = cva({
  base: 'flex h-[var(--rfr-file-card-icon-size,2.5rem)] w-[var(--rfr-file-card-icon-size,2.5rem)] shrink-0 items-center justify-center overflow-hidden rounded-[var(--rfr-file-card-icon-radius,calc(var(--radius)-2px))] [&_svg]:h-[calc(var(--rfr-file-card-icon-size,2.5rem)/2)] [&_svg]:w-[calc(var(--rfr-file-card-icon-size,2.5rem)/2)]',
  variants: {
    status: {
      uploading: 'bg-[var(--rfr-file-card-icon-bg,hsl(var(--muted)))] text-[color:var(--rfr-file-card-icon-fg,hsl(var(--muted-foreground)))]',
      failed: 'bg-[var(--rfr-file-card-icon-bg-failed,hsl(var(--destructive-text,var(--destructive))/0.08))] text-[color:var(--rfr-file-card-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
      done: 'bg-[var(--rfr-file-card-icon-bg,hsl(var(--muted)))] text-[color:var(--rfr-file-card-icon-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    status: 'done',
  },
})

/** Name + metadata + status column; `min-w-0` lets the name shrink. */
export const fileCardBodyClass = 'flex min-w-0 flex-1 flex-col gap-0.5'

const name =
  'block min-w-0 max-w-full text-start text-[length:var(--rfr-file-card-name-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-file-card-name-font-weight,500)] text-[color:var(--rfr-file-card-name-fg,hsl(var(--card-foreground)))]'

/**
 * The element that opens the file (`<button>` or `<a>`). Its `::after`
 * stretches over the whole card so the card is one big click target, and the
 * focus ring is drawn on that overlay so it outlines the card, not the name.
 */
export const fileCardOpenControlClass = [
  name,
  'cursor-pointer outline-none',
  "after:absolute after:inset-[calc(-1*var(--rfr-file-card-border-width,max(1px,var(--border-width,1px))))] after:rounded-[var(--rfr-file-card-radius,var(--radius))] after:content-['']",
  'focus-visible:after:[outline:var(--rfr-file-card-ring-width,2px)_solid_var(--rfr-file-card-ring,hsl(var(--ring)))] focus-visible:after:[outline-offset:2px]',
].join(' ')

/** The name when the card can't be opened. */
export const fileCardNameClass = name

/**
 * The text of the name. It goes on to a second line, so that a narrow card
 * does not cut off the extension.
 */
export const fileCardNameTextClass = 'line-clamp-2 [overflow-wrap:anywhere]'

/** Holds the facts and, beside them while there is room, how far the upload is. */
export const fileCardDetailsClass =
  'flex min-w-0 flex-wrap justify-between gap-x-3 gap-y-0.5 text-[length:var(--rfr-file-card-meta-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-file-card-meta-fg,hsl(var(--muted-foreground)))]'

/** Kind · size · duration/pixel size. */
export const fileCardMetaClass = 'min-w-0 max-w-full tabular-nums'

/**
 * Uploading / failed text. Failure also has an icon, so it never relies on
 * colour, and shows all of its reason.
 */
export const fileCardStatusVariants = cva({
  base: 'flex min-w-0',
  variants: {
    status: {
      uploading: 'max-w-full tabular-nums',
      failed: 'w-full items-start gap-1.5 text-[color:var(--rfr-file-card-error-fg,hsl(var(--destructive-text,var(--destructive))))] [overflow-wrap:anywhere]',
      done: '',
    },
  },
  defaultVariants: {
    status: 'done',
  },
})

/** As tall as a line of the text it stands before. */
export const fileCardStatusIconClass = 'flex h-[1lh] shrink-0 items-center [&>svg]:size-3.5'

/** A line of its own across the card, below the name and the buttons. */
export const fileCardProgressTrackClass =
  'h-[var(--rfr-file-card-progress-height,0.25rem)] w-full overflow-hidden rounded-full bg-[var(--rfr-file-card-progress-bg,hsl(var(--muted-foreground)/0.2))]'

/**
 * Progress fill. Width changes glide. A bar without a figure is a soft light
 * across the whole track, which no one takes for a share of it. Both stand
 * still under `prefers-reduced-motion`.
 */
export const fileCardProgressFillVariants = cva({
  base: 'h-full rounded-full',
  variants: {
    indeterminate: {
      true: 'w-full [background-image:linear-gradient(90deg,transparent,var(--rfr-file-card-progress-fg,hsl(var(--primary))),transparent)] animate-pulse motion-reduce:animate-none',
      false:
        'bg-[var(--rfr-file-card-progress-fg,hsl(var(--primary)))] transition-[width] duration-[calc(var(--rfr-file-card-duration,var(--transition-duration,150ms))*2)] ease-out motion-reduce:transition-none',
    },
  },
  defaultVariants: {
    indeterminate: 'false',
  },
})

/**
 * Action buttons sit above the stretched overlay (`z-10`) as siblings of the
 * open control, so they're never nested inside it.
 */
export const fileCardActionsClass = 'relative z-10 -me-1 flex shrink-0 items-center gap-1'
