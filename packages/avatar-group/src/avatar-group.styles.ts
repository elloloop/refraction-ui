import {
  avatarIconClass,
  avatarImageVariants,
  avatarPresenceVariants,
  avatarShapeClasses,
  avatarSizeClasses,
  avatarTextSizeClasses,
} from '@refraction-ui/avatar'
import { cn, cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property that belongs to the stack itself. Its avatars read
 * Avatar's (`--rfr-avatar-*`: fill, text, corners, sizes, presence dot) and
 * PresenceIndicator's colours, so a brand sets those once for both. Set on the
 * group, they change the avatars in it alone.
 */
export const avatarGroupTokens: TokenContract = {
  name: 'avatar-group',
  tokens: {
    border: { variable: '--rfr-avatar-group-border', fallback: 'hsl(var(--background))', description: 'Gap between avatars. Set it to the colour of the surface the group is on' },
    'border-width': { variable: '--rfr-avatar-group-border-width', fallback: '2px', description: 'Width of that gap' },
    'overlap-xs': { variable: '--rfr-avatar-group-overlap-xs', fallback: '0.125rem', description: 'How far an avatar lies over the one before, xs' },
    'overlap-sm': { variable: '--rfr-avatar-group-overlap-sm', fallback: '0.25rem', description: 'How far an avatar lies over the one before, sm' },
    overlap: { variable: '--rfr-avatar-group-overlap', fallback: '0.375rem', description: 'How far an avatar lies over the one before, default' },
    'overlap-lg': { variable: '--rfr-avatar-group-overlap-lg', fallback: '0.5rem', description: 'How far an avatar lies over the one before, lg' },
    'overlap-xl': { variable: '--rfr-avatar-group-overlap-xl', fallback: '0.75rem', description: 'How far an avatar lies over the one before, xl' },
    'overflow-bg': { variable: '--rfr-avatar-group-overflow-bg', fallback: 'var(--rfr-avatar-bg,hsl(var(--muted)))', description: 'Fill of the "+N" badge' },
    'overflow-fg': { variable: '--rfr-avatar-group-overflow-fg', fallback: 'var(--rfr-avatar-fg,hsl(var(--muted-foreground)))', description: 'Text of the "+N" badge' },
    'overflow-bg-hover': { variable: '--rfr-avatar-group-overflow-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the "+N" button under the pointer' },
    'overflow-fg-hover': { variable: '--rfr-avatar-group-overflow-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the "+N" button under the pointer' },
    ring: { variable: '--rfr-avatar-group-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the "+N" button' },
  },
}

/**
 * `isolate` keeps the presence dots' stacking inside the group: a dot is
 * raised over the next avatar in the stack, never over the rest of the page.
 * The overlap grows with the avatars and stops short of the initials.
 */
export const avatarGroupVariants = cva({
  base: 'isolate flex items-center',
  variants: {
    size: {
      xs: '[&>*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap-xs,0.125rem)*-1)]',
      sm: '[&>*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap-sm,0.25rem)*-1)]',
      md: '[&>*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap,0.375rem)*-1)]',
      lg: '[&>*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap-lg,0.5rem)*-1)]',
      xl: '[&>*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap-xl,0.75rem)*-1)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** The group's classes at the default size. */
export const avatarGroupStyles = avatarGroupVariants()

// The gap to the avatar before, and a hairline inside the edge that keeps a
// pale fill from melting into the page.
const circle =
  'relative flex shrink-0 select-none items-center justify-center leading-none [font-weight:var(--rfr-avatar-font-weight,500)] [box-shadow:0_0_0_var(--rfr-avatar-group-border-width,2px)_var(--rfr-avatar-group-border,hsl(var(--background))),inset_0_0_0_var(--rfr-avatar-border-width,var(--border-width,1px))_var(--rfr-avatar-border,hsl(var(--foreground)/0.08))]'

const sizes = {
  xs: `${avatarSizeClasses.xs} ${avatarTextSizeClasses.xs}`,
  sm: `${avatarSizeClasses.sm} ${avatarTextSizeClasses.sm}`,
  md: `${avatarSizeClasses.md} ${avatarTextSizeClasses.md}`,
  lg: `${avatarSizeClasses.lg} ${avatarTextSizeClasses.lg}`,
  xl: `${avatarSizeClasses.xl} ${avatarTextSizeClasses.xl}`,
}

/**
 * One avatar in the stack. It does not clip its content, so a presence dot
 * can sit over its edge; the image and the initials round themselves.
 */
export const avatarVariants = cva({
  base: `${circle} bg-[var(--rfr-avatar-bg,hsl(var(--muted)))] text-[color:var(--rfr-avatar-fg,hsl(var(--muted-foreground)))]`,
  variants: {
    shape: avatarShapeClasses,
    size: sizes,
  },
  defaultVariants: {
    shape: 'circle',
    size: 'md',
  },
})

/** The "+N" badge that ends the stack. */
export const avatarOverflowBadgeVariants = cva({
  base: `${circle} ${avatarShapeClasses.circle} tabular-nums bg-[var(--rfr-avatar-group-overflow-bg,var(--rfr-avatar-bg,hsl(var(--muted))))] text-[color:var(--rfr-avatar-group-overflow-fg,var(--rfr-avatar-fg,hsl(var(--muted-foreground))))]`,
  variants: {
    size: sizes,
  },
  defaultVariants: {
    size: 'md',
  },
})

/**
 * Added to the "+N" badge when it is a button: a pointer, a hover tint and a
 * keyboard focus ring outside its gap.
 */
export const avatarOverflowButtonStyles =
  'cursor-pointer p-0 transition-colors hover:bg-[var(--rfr-avatar-group-overflow-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-avatar-group-overflow-fg-hover,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-avatar-group-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] motion-reduce:transition-none'

/** The photo, laid over the initials so they show until it loads. */
export const avatarImageStyles = avatarImageVariants()

/** The initials, shown while the photo loads and when it fails. */
export const avatarInitialsStyles =
  `flex h-full w-full items-center justify-center overflow-hidden rounded-[inherit] ${avatarIconClass}`

/**
 * Avatar's presence dot, raised above the next avatar in the stack. The gap
 * around it is the one between the avatars.
 */
export function avatarPresenceDotVariants(props?: Parameters<typeof avatarPresenceVariants>[0]): string {
  return cn(
    avatarPresenceVariants(props),
    'z-10 [&]:[box-shadow:0_0_0_var(--rfr-avatar-presence-border-width,2px)_var(--rfr-avatar-presence-border,var(--rfr-avatar-group-border,hsl(var(--background))))]',
  )
}
