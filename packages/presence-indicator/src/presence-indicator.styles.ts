import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { PresenceStatus } from './presence-indicator.js'

/** Every custom property a presence indicator reads. A brand sets any of them; each falls back to the theme's tokens. */
export const presenceIndicatorTokens: TokenContract = {
  name: 'presence-indicator',
  tokens: {
    'online-bg': { variable: '--rfr-presence-indicator-online-bg', fallback: 'hsl(var(--success))', description: 'Dot, online. An avatar shows it too, as the others' },
    'offline-bg': { variable: '--rfr-presence-indicator-offline-bg', fallback: 'hsl(var(--neutral))', description: 'Dot, offline' },
    'away-bg': { variable: '--rfr-presence-indicator-away-bg', fallback: 'hsl(var(--warning))', description: 'Dot, away' },
    'busy-bg': { variable: '--rfr-presence-indicator-busy-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Dot, busy' },
    'dnd-bg': { variable: '--rfr-presence-indicator-dnd-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Dot, do not disturb' },
    'size-sm': { variable: '--rfr-presence-indicator-size-sm', fallback: '0.5rem', description: 'Width and height of the dot, sm' },
    size: { variable: '--rfr-presence-indicator-size', fallback: '0.625rem', description: 'Width and height of the dot, default' },
    'size-lg': { variable: '--rfr-presence-indicator-size-lg', fallback: '0.75rem', description: 'Width and height of the dot, lg' },
    radius: { variable: '--rfr-presence-indicator-radius', fallback: '9999px', description: 'Corners of the dot' },
    gap: { variable: '--rfr-presence-indicator-gap', fallback: '0.375rem', description: 'Room between dot and label' },
    fg: { variable: '--rfr-presence-indicator-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label' },
    'font-size': { variable: '--rfr-presence-indicator-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'font-weight': { variable: '--rfr-presence-indicator-font-weight', fallback: '400', description: 'Weight of the label' },
  },
}

/**
 * The fill for each status. Shared by every dot that shows presence (this
 * indicator and the avatar's), so a status reads the same everywhere.
 *
 * `busy` and `dnd` use the text colour of `destructive`: in a dark theme its
 * fill is a maroon made to lie under white words, and as a dot it sinks into
 * the surface.
 */
export const presenceDotColorClasses: Record<PresenceStatus, string> = {
  online: 'bg-[var(--rfr-presence-indicator-online-bg,hsl(var(--success)))]',
  offline: 'bg-[var(--rfr-presence-indicator-offline-bg,hsl(var(--neutral)))]',
  away: 'bg-[var(--rfr-presence-indicator-away-bg,hsl(var(--warning)))]',
  busy: 'bg-[var(--rfr-presence-indicator-busy-bg,hsl(var(--destructive-text,var(--destructive))))]',
  dnd: 'bg-[var(--rfr-presence-indicator-dnd-bg,hsl(var(--destructive-text,var(--destructive))))]',
}

export const presenceDotVariants = cva({
  base: 'inline-block shrink-0 rounded-[var(--rfr-presence-indicator-radius,9999px)]',
  variants: {
    status: presenceDotColorClasses,
    size: {
      sm: 'size-[var(--rfr-presence-indicator-size-sm,0.5rem)]',
      md: 'size-[var(--rfr-presence-indicator-size,0.625rem)]',
      lg: 'size-[var(--rfr-presence-indicator-size-lg,0.75rem)]',
    },
  },
  defaultVariants: {
    status: 'offline',
    size: 'md',
  },
})

export const presenceContainerStyles =
  'inline-flex items-center gap-[var(--rfr-presence-indicator-gap,0.375rem)]'

export const presenceLabelStyles =
  'min-w-0 leading-5 text-[length:var(--rfr-presence-indicator-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-presence-indicator-font-weight,400)] text-[color:var(--rfr-presence-indicator-fg,hsl(var(--muted-foreground)))]'
