import { badgeVariants } from '@refraction-ui/badge'
import { cn } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  STATUS_BADGE_DEFAULT_VARIANT,
  type StatusBadgeVariant,
} from './status-badge.js'
import { isLiveDotColor, type LiveDotColor } from '@refraction-ui/live-dot'

/**
 * What a status badge adds to a badge. Its fill, text, outline, corners and type
 * are Badge's (`--rfr-badge-*`), and its dot is LiveDot's (`--rfr-live-dot-*`).
 */
export const statusBadgeTokens: TokenContract = {
  name: 'status-badge',
  tokens: {
    gap: { variable: '--rfr-status-badge-gap', fallback: '0.375rem', description: 'Room between the dot or icon and the label' },
    'padding-start': { variable: '--rfr-status-badge-padding-start', fallback: '0.4375rem', description: 'Room before the dot or icon. A little less than after the label, so that the mark sits as deep in the round end as the text does' },
    'icon-size': { variable: '--rfr-status-badge-icon-size', fallback: '0.75rem', description: 'Width and height of the icon' },
  },
}

/**
 * Badge size every StatusBadge uses: the `xs` step of the type scale (0.75rem).
 */
const STATUS_BADGE_BADGE_SIZE = 'md'

/** Room around the leading mark, and one line that never outgrows its container. */
const statusBadgeLayoutClasses =
  'max-w-full gap-[var(--rfr-status-badge-gap,0.375rem)] whitespace-nowrap data-[leading=dot]:ps-[var(--rfr-status-badge-padding-start,0.4375rem)] data-[leading=icon]:ps-[var(--rfr-status-badge-padding-start,0.4375rem)]'

/**
 * On a coloured fill the dot of a status still being worked out has the colour
 * of the words: its usual orange would be lost there. A colour that was asked
 * for stays, orange too.
 */
const PLAIN_VARIANTS: readonly StatusBadgeVariant[] = ['outline', 'secondary']
const filledDotClass = '[--rfr-live-dot-pending-bg:currentColor]'

export interface StatusBadgeVariantProps {
  variant?: StatusBadgeVariant
  /** The colour asked for the dot, if one was. */
  dotColor?: LiveDotColor
  className?: string
}

/**
 * Root classes: Badge's own pill and variant colours (reused, not copied, so a
 * StatusBadge always matches a Badge of the same variant) plus room for the
 * leading mark.
 */
export function statusBadgeVariants(props: StatusBadgeVariantProps = {}): string {
  const variant = props.variant ?? STATUS_BADGE_DEFAULT_VARIANT
  return cn(
    badgeVariants({ variant, size: STATUS_BADGE_BADGE_SIZE }),
    statusBadgeLayoutClasses,
    !PLAIN_VARIANTS.includes(variant) && !isLiveDotColor(props.dotColor) && filledDotClass,
    props.className,
  )
}

/** Leading icon box: an svg child is sized to the label's cap height. */
export const statusBadgeIconClasses =
  'inline-flex shrink-0 items-center [&>svg]:size-[var(--rfr-status-badge-icon-size,0.75rem)]'

/** The label. Too long a one ends in an ellipsis. */
export const statusBadgeLabelClasses = 'min-w-0 truncate'
