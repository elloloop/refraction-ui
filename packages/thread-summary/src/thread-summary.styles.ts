import { cn } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { avatarGroupVariants } from '@refraction-ui/avatar-group'

/**
 * Every custom property the replies line reads. The faces in it are Avatar's
 * (`--rfr-avatar-*`), and they are stacked as AvatarGroup stacks its own
 * (`--rfr-avatar-group-border`, `--rfr-avatar-group-overlap-xs`, …), so a brand
 * sets those once for all three.
 */
export const threadSummaryTokens: TokenContract = {
  name: 'thread-summary',
  tokens: {
    bg: { variable: '--rfr-thread-summary-bg', fallback: 'transparent', description: 'Fill' },
    'bg-hover': { variable: '--rfr-thread-summary-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill under the pointer; also the gap between the faces while it shows' },
    'bg-active': { variable: '--rfr-thread-summary-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Fill while pressed' },
    radius: { variable: '--rfr-thread-summary-radius', fallback: 'var(--button-radius,calc(var(--radius) - 2px))', description: 'Corners' },
    height: { variable: '--rfr-thread-summary-height', fallback: '2rem', description: 'Least height' },
    'padding-x': { variable: '--rfr-thread-summary-padding-x', fallback: '0.375rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-thread-summary-padding-y', fallback: '0.25rem', description: 'Room above and below' },
    gap: { variable: '--rfr-thread-summary-gap', fallback: '0.5rem', description: 'Room between the faces, the count and the detail' },
    'font-size': { variable: '--rfr-thread-summary-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
    'label-fg': { variable: '--rfr-thread-summary-label-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'The count' },
    'label-font-weight': { variable: '--rfr-thread-summary-label-font-weight', fallback: '500', description: 'Weight of the count' },
    'detail-fg': { variable: '--rfr-thread-summary-detail-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The detail' },
    ring: { variable: '--rfr-thread-summary-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-thread-summary-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-thread-summary-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/**
 * The whole replies line, one button. `max-w-full` keeps it inside its parent,
 * so that its words wrap in a narrow one.
 */
export const threadSummaryClass = [
  'group inline-flex max-w-full min-h-[var(--rfr-thread-summary-height,2rem)] items-center gap-[var(--rfr-thread-summary-gap,0.5rem)]',
  'rounded-[var(--rfr-thread-summary-radius,var(--button-radius,calc(var(--radius)_-_2px)))] px-[var(--rfr-thread-summary-padding-x,0.375rem)] py-[var(--rfr-thread-summary-padding-y,0.25rem)]',
  'text-start text-[length:var(--rfr-thread-summary-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums',
  'bg-[var(--rfr-thread-summary-bg,transparent)] hover:bg-[var(--rfr-thread-summary-bg-hover,hsl(var(--muted)))] active:bg-[var(--rfr-thread-summary-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
  'transition-[background-color] duration-[var(--rfr-thread-summary-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  'focus-visible:[outline:2px_solid_var(--rfr-thread-summary-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  'disabled:pointer-events-none disabled:opacity-[var(--rfr-thread-summary-disabled-opacity,var(--disabled-opacity,0.5))]',
].join(' ')

/**
 * Stack of overlapping replier avatars (decorative). The overlap grows with
 * the avatars and stops short of the initials.
 */
export const threadSummaryAvatarsVariants = ({ size = 'xs' }: { size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl' } = {}): string =>
  cn(avatarGroupVariants({ size }), 'inline-flex shrink-0')

/** The stack at the default size. */
export const threadSummaryAvatarsClass = threadSummaryAvatarsVariants()

/** One avatar in the stack; the gap separates overlapping faces and takes the fill behind them. */
export const threadSummaryAvatarClass =
  '[box-shadow:0_0_0_var(--rfr-avatar-group-border-width,2px)_var(--rfr-avatar-group-border,hsl(var(--background)))] group-hover:[box-shadow:0_0_0_var(--rfr-avatar-group-border-width,2px)_var(--rfr-thread-summary-bg-hover,hsl(var(--muted)))] group-active:[box-shadow:0_0_0_var(--rfr-avatar-group-border-width,2px)_var(--rfr-thread-summary-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]'

/**
 * The words beside the faces. In a narrow row the detail goes to a second line,
 * under the count.
 */
export const threadSummaryTextClass =
  'flex min-w-0 flex-wrap items-center gap-x-[var(--rfr-thread-summary-gap,0.5rem)] gap-y-0.5'

/**
 * Reply count. Medium weight and an underline under the pointer, so the line
 * reads as a link to the thread by more than its colour.
 */
export const threadSummaryLabelClass =
  'min-w-0 break-words text-[color:var(--rfr-thread-summary-label-fg,hsl(var(--primary-text,var(--primary))))] [font-weight:var(--rfr-thread-summary-label-font-weight,500)] underline-offset-2 group-hover:underline'

/** Secondary "last reply" text. */
export const threadSummaryDetailClass =
  'min-w-0 break-words text-[color:var(--rfr-thread-summary-detail-fg,hsl(var(--muted-foreground)))]'
