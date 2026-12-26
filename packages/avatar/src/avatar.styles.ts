import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { presenceDotColorClasses } from '@refraction-ui/presence-indicator'
import type { AvatarShape, AvatarSize } from './avatar.js'

/**
 * Every custom property an avatar reads. A brand sets any of them; each falls
 * back to the theme's tokens. An avatar group reads the same ones, and the
 * colours of the presence dot are PresenceIndicator's
 * (`--rfr-presence-indicator-online-bg`, …).
 */
export const avatarTokens: TokenContract = {
  name: 'avatar',
  tokens: {
    bg: { variable: '--rfr-avatar-bg', fallback: 'hsl(var(--muted))', description: 'Fill behind the initials' },
    fg: { variable: '--rfr-avatar-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Initials' },
    'font-weight': { variable: '--rfr-avatar-font-weight', fallback: '500', description: 'Weight of the initials' },
    border: { variable: '--rfr-avatar-border', fallback: 'hsl(var(--foreground)/0.08)', description: 'Hairline inside the edge, which keeps a pale photo from melting into the page' },
    'border-width': { variable: '--rfr-avatar-border-width', fallback: 'var(--border-width,1px)', description: 'Width of that hairline' },
    radius: { variable: '--rfr-avatar-radius', fallback: 'var(--avatar-radius,9999px)', description: 'Corners, circle' },
    'square-radius': { variable: '--rfr-avatar-square-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners, square' },
    'size-xs': { variable: '--rfr-avatar-size-xs', fallback: '1.5rem', description: 'Width and height, xs' },
    'size-sm': { variable: '--rfr-avatar-size-sm', fallback: '2rem', description: 'Width and height, sm' },
    size: { variable: '--rfr-avatar-size', fallback: '2.5rem', description: 'Width and height, default' },
    'size-lg': { variable: '--rfr-avatar-size-lg', fallback: '3rem', description: 'Width and height, lg' },
    'size-xl': { variable: '--rfr-avatar-size-xl', fallback: '4rem', description: 'Width and height, xl' },
    'font-size-xs': { variable: '--rfr-avatar-font-size-xs', fallback: '0.625rem', description: 'Text size of the initials, xs' },
    'font-size-sm': { variable: '--rfr-avatar-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the initials, sm' },
    'font-size': { variable: '--rfr-avatar-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the initials, default' },
    'font-size-lg': { variable: '--rfr-avatar-font-size-lg', fallback: '1rem', description: 'Text size of the initials, lg' },
    'font-size-xl': { variable: '--rfr-avatar-font-size-xl', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the initials, xl' },
    'presence-radius': { variable: '--rfr-avatar-presence-radius', fallback: '9999px', description: 'Corners of the presence dot' },
    'presence-border': { variable: '--rfr-avatar-presence-border', fallback: 'hsl(var(--background))', description: 'Gap around the presence dot. Set it to the colour of the surface the avatar is on' },
    'presence-border-width': { variable: '--rfr-avatar-presence-border-width', fallback: '2px', description: 'Width of that gap' },
    'presence-size-xs': { variable: '--rfr-avatar-presence-size-xs', fallback: '0.4375rem', description: 'Width and height of the presence dot, xs' },
    'presence-size-sm': { variable: '--rfr-avatar-presence-size-sm', fallback: '0.5rem', description: 'Width and height of the presence dot, sm' },
    'presence-size': { variable: '--rfr-avatar-presence-size', fallback: '0.625rem', description: 'Width and height of the presence dot, default' },
    'presence-size-lg': { variable: '--rfr-avatar-presence-size-lg', fallback: '0.75rem', description: 'Width and height of the presence dot, lg' },
    'presence-size-xl': { variable: '--rfr-avatar-presence-size-xl', fallback: '1rem', description: 'Width and height of the presence dot, xl' },
  },
}

/** The corners of an avatar of each shape. Shared with the avatars of a stack. */
export const avatarShapeClasses: Record<AvatarShape, string> = {
  circle: 'rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))]',
  square: 'rounded-[var(--rfr-avatar-square-radius,calc(var(--radius)-2px))]',
}

/** The width and height of an avatar of each size. Shared with the avatars of a stack. */
export const avatarSizeClasses: Record<AvatarSize, string> = {
  xs: 'size-[var(--rfr-avatar-size-xs,1.5rem)]',
  sm: 'size-[var(--rfr-avatar-size-sm,2rem)]',
  md: 'size-[var(--rfr-avatar-size,2.5rem)]',
  lg: 'size-[var(--rfr-avatar-size-lg,3rem)]',
  xl: 'size-[var(--rfr-avatar-size-xl,4rem)]',
}

/** An icon in place of the initials is half as large as its avatar, unless it has a width of its own. */
export const avatarIconClass = '[:where(&>svg:not([width]))]:size-1/2'

// The root does not clip: the presence dot sits over its edge. The image and
// the fallback round and clip themselves instead, and the image is layered
// over the fallback, so the initials show while it loads.
export const avatarVariants = cva({
  base: 'relative flex shrink-0',
  variants: {
    shape: avatarShapeClasses,
    size: avatarSizeClasses,
  },
  defaultVariants: {
    shape: 'circle',
    size: 'md',
  },
})

// An outline, because a shadow inside an image is painted under its pixels.
const avatarHairline =
  '[outline:var(--rfr-avatar-border-width,var(--border-width,1px))_solid_var(--rfr-avatar-border,hsl(var(--foreground)/0.08))] [outline-offset:calc(var(--rfr-avatar-border-width,var(--border-width,1px))*-1)]'

export const avatarImageVariants = cva({
  base: `absolute inset-0 aspect-square h-full w-full rounded-[inherit] object-cover ${avatarHairline}`,
})

/** Text size of the initials in an avatar of each size. Shared with the avatars of a stack. */
export const avatarTextSizeClasses: Record<AvatarSize, string> = {
  xs: 'text-[length:var(--rfr-avatar-font-size-xs,0.625rem)]',
  sm: 'text-[length:var(--rfr-avatar-font-size-sm,var(--font-size-xs,0.75rem))]',
  md: 'text-[length:var(--rfr-avatar-font-size,var(--font-size-sm,0.875rem))]',
  lg: 'text-[length:var(--rfr-avatar-font-size-lg,1rem)]',
  xl: 'text-[length:var(--rfr-avatar-font-size-xl,var(--font-size-xl,1.25rem))]',
}

export const avatarFallbackVariants = cva({
  base: `flex h-full w-full select-none items-center justify-center overflow-hidden rounded-[inherit] bg-[var(--rfr-avatar-bg,hsl(var(--muted)))] leading-none text-[color:var(--rfr-avatar-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-avatar-font-weight,500)] ${avatarIconClass} ${avatarHairline}`,
  variants: {
    size: avatarTextSizeClasses,
  },
  defaultVariants: {
    size: 'md',
  },
})

/**
 * The presence dot at the avatar's bottom end corner, a quarter of its size. The
 * gap around it, in the page background, separates it from the photo.
 */
export const avatarPresenceVariants = cva({
  base: 'absolute block rounded-[var(--rfr-avatar-presence-radius,9999px)] [box-shadow:0_0_0_var(--rfr-avatar-presence-border-width,2px)_var(--rfr-avatar-presence-border,hsl(var(--background)))]',
  variants: {
    status: presenceDotColorClasses,
    shape: {
      circle: 'bottom-0 end-0',
      square: '-bottom-0.5 -end-0.5',
    },
    size: {
      xs: 'size-[var(--rfr-avatar-presence-size-xs,0.4375rem)]',
      sm: 'size-[var(--rfr-avatar-presence-size-sm,0.5rem)]',
      md: 'size-[var(--rfr-avatar-presence-size,0.625rem)]',
      lg: 'size-[var(--rfr-avatar-presence-size-lg,0.75rem)]',
      xl: 'size-[var(--rfr-avatar-presence-size-xl,1rem)]',
    },
  },
  defaultVariants: {
    status: 'offline',
    shape: 'circle',
    size: 'md',
  },
})
