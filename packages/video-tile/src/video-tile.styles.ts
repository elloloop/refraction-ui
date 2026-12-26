import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a video tile reads. A brand sets any of them; each
 * falls back to the theme's tokens. What lies on the picture has a nearly solid
 * fill of its own, because the picture may be of any brightness.
 */
export const videoTileTokens: TokenContract = {
  name: 'video-tile',
  tokens: {
    bg: { variable: '--rfr-video-tile-bg', fallback: 'hsl(var(--muted))', description: 'Behind the picture or the avatar' },
    radius: { variable: '--rfr-video-tile-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'edge-width': { variable: '--rfr-video-tile-edge-width', fallback: '2px', description: 'Width of the line around a speaking or pinned tile' },
    'edge-speaking': { variable: '--rfr-video-tile-edge-speaking', fallback: 'hsl(var(--success))', description: 'That line while the person speaks' },
    'edge-pinned': { variable: '--rfr-video-tile-edge-pinned', fallback: 'hsl(var(--primary))', description: 'That line on a pinned tile' },
    'name-bg': { variable: '--rfr-video-tile-name-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of the name' },
    'name-fg': { variable: '--rfr-video-tile-name-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the name' },
    'name-radius': { variable: '--rfr-video-tile-name-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of the name' },
    'name-padding-x': { variable: '--rfr-video-tile-name-padding-x', fallback: '0.5rem', description: 'Room at both sides of the name' },
    'name-font-size': { variable: '--rfr-video-tile-name-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the name' },
    'name-font-weight': { variable: '--rfr-video-tile-name-font-weight', fallback: '500', description: 'Weight of the name' },
    'icon-size': { variable: '--rfr-video-tile-icon-size', fallback: '0.875rem', description: 'Width and height of the icons beside the name' },
    'muted-fg': { variable: '--rfr-video-tile-muted-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Icon of a muted microphone' },
    'speaking-fg': { variable: '--rfr-video-tile-speaking-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Icon of a person who speaks' },
    'avatar-bg': { variable: '--rfr-video-tile-avatar-bg', fallback: 'hsl(var(--card))', description: 'Fill behind the initials' },
    'avatar-fg': { variable: '--rfr-video-tile-avatar-fg', fallback: 'hsl(var(--card-foreground))', description: 'Initials' },
    'avatar-radius': { variable: '--rfr-video-tile-avatar-radius', fallback: 'var(--avatar-radius,9999px)', description: 'Corners of the avatar' },
    'avatar-size': { variable: '--rfr-video-tile-avatar-size', fallback: 'clamp(4rem,36cqh,7rem)', description: 'Most the avatar grows to; a short tile makes it smaller' },
    'badge-size': { variable: '--rfr-video-tile-badge-size', fallback: '1.75rem', description: 'Height of the badges at the top' },
    'badge-radius': { variable: '--rfr-video-tile-badge-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the badges at the top' },
    'badge-bg': { variable: '--rfr-video-tile-badge-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of the pin and of a reaction' },
    'badge-fg': { variable: '--rfr-video-tile-badge-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Icon of the pin' },
    'badge-hand-bg': { variable: '--rfr-video-tile-badge-hand-bg', fallback: 'hsl(var(--warning))', description: 'Fill of a raised hand' },
    'badge-hand-fg': { variable: '--rfr-video-tile-badge-hand-fg', fallback: 'hsl(var(--warning-foreground))', description: 'Icon of a raised hand' },
    'menu-bg': { variable: '--rfr-video-tile-menu-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of a ghost button in the menu' },
    'menu-bg-hover': { variable: '--rfr-video-tile-menu-bg-hover', fallback: 'hsl(var(--accent))', description: 'That fill under the pointer' },
    'menu-fg': { variable: '--rfr-video-tile-menu-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of a ghost button in the menu' },
    'menu-fg-hover': { variable: '--rfr-video-tile-menu-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'That icon under the pointer' },
    'menu-border': { variable: '--rfr-video-tile-menu-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Edge of a ghost button in the menu, which sets it off from a picture of its own colour' },
    'menu-radius': { variable: '--rfr-video-tile-menu-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of an icon button in the menu' },
    'menu-size': { variable: '--rfr-video-tile-menu-size', fallback: '1.75rem', description: 'Width and height of an icon button in the menu' },
    'menu-icon-size': { variable: '--rfr-video-tile-menu-icon-size', fallback: '1rem', description: 'Icon of an icon button in the menu' },
    shadow: { variable: '--rfr-video-tile-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of what lies on the picture' },
    duration: { variable: '--rfr-video-tile-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the line around the tile takes to come and go' },
  },
}

/**
 * Root tile container — rounded corners, clipped media.
 *
 * - `fill: 'false'` (default) — keeps a 16:9 aspect ratio, for grids that size
 *   tiles by width.
 * - `fill: 'true'` — fills its parent, for a spotlight or stage cell whose
 *   height is set by the layout; a 16:9 box there would overflow and clip the
 *   name chip.
 *
 * State highlights live on the inset edge overlay (`videoTileEdgeVariants`),
 * not on the root: an outer ring is cut off by any scrolling or clipping
 * parent (filmstrips, stages) and sits under full-bleed video.
 */
export const videoTileVariants = cva({
  base: 'relative overflow-hidden rounded-[var(--rfr-video-tile-radius,var(--card-radius,var(--radius)))] bg-[var(--rfr-video-tile-bg,hsl(var(--muted)))]',
  variants: {
    fill: {
      true: 'h-full w-full',
      false: 'aspect-video',
    },
  },
  defaultVariants: {
    fill: 'false',
  },
})

/**
 * Media layer. Direct children (a `<video>`, `<canvas>` or image) fill the
 * tile; camera video is cropped to cover, a shared screen is letterboxed so no
 * part of it is cut off.
 */
export const videoTileMediaVariants = cva({
  base: 'absolute inset-0 h-full w-full [&>*]:h-full [&>*]:w-full',
  variants: {
    fit: {
      cover: '[&>video]:object-cover [&>img]:object-cover',
      contain: '[&>video]:object-contain [&>img]:object-contain',
    },
  },
  defaultVariants: {
    fit: 'cover',
  },
})

/**
 * Inset edge drawn above the media, so the highlight stays visible over video
 * and inside clipping parents. Colour is never the only cue: speaking also
 * shows the sound-wave icon and pinned shows the pin badge.
 */
export const videoTileEdgeVariants = cva({
  base: 'pointer-events-none absolute inset-0 z-10 rounded-[inherit] border-solid border-[length:var(--rfr-video-tile-edge-width,2px)] transition-colors duration-[var(--rfr-video-tile-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    emphasis: {
      speaking: 'border-[color:var(--rfr-video-tile-edge-speaking,hsl(var(--success)))]',
      pinned: 'border-[color:var(--rfr-video-tile-edge-pinned,hsl(var(--primary)))]',
      none: 'border-transparent',
    },
  },
  defaultVariants: {
    emphasis: 'none',
  },
})

/** Name chip anchored to the bottom start corner of the tile. */
export const videoTileNameChipClass =
  'absolute bottom-2 start-2 z-20 flex h-6 max-w-[calc(100%-1rem)] items-center gap-1.5 rounded-[var(--rfr-video-tile-name-radius,calc(var(--radius)-2px))] bg-[var(--rfr-video-tile-name-bg,hsl(var(--background)/0.9))] px-[var(--rfr-video-tile-name-padding-x,0.5rem)] text-[length:var(--rfr-video-tile-name-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-video-tile-name-font-weight,500)] text-[color:var(--rfr-video-tile-name-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-video-tile-shadow,var(--shadow-sm))] backdrop-blur-sm [&_svg]:size-[var(--rfr-video-tile-icon-size,0.875rem)]'

/**
 * Participant name inside the chip — truncates instead of overflowing the
 * tile. On a shared screen it carries the qualifier too ("Ada (Presenting)"),
 * so a narrow tile cuts the qualifier before the name.
 */
export const videoTileNameClass = 'min-w-0 truncate'

/** Shared-screen icon before the name on a shared-screen tile. */
export const videoTileScreenShareLabelClass = 'shrink-0 opacity-80'

/**
 * Mic-muted icon container — sits inside the name chip at the trailing edge.
 */
export const videoTileMicIconClass =
  'shrink-0 text-[color:var(--rfr-video-tile-muted-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** Active-speaker sound-wave icon inside the name chip. */
export const videoTileSpeakingIconClass =
  'shrink-0 text-[color:var(--rfr-video-tile-speaking-fg,hsl(var(--success-text,var(--success))))]'

/**
 * Avatar fallback area, shown when no media stream is available. It stops
 * above the name chip's band (bottom 2rem), so the circle centred in it never
 * runs under the chip, however short the tile.
 */
export const videoTileAvatarFallbackClass =
  'absolute inset-x-0 top-0 bottom-8 flex items-center justify-center p-1 [container-type:size]'

/**
 * Avatar circle (initials or image) — fills the fallback area's height up to
 * its own size, so it shrinks with a small filmstrip tile. The area ends above
 * the chip, so its middle is 1rem above the tile's: the circle moves down by
 * that much, or by as much as there is room. Where the letters could no longer be
 * read it goes, and the name alone says who it is.
 */
export const videoTileAvatarCircleClass =
  'flex aspect-square h-full max-h-[var(--rfr-video-tile-avatar-size,clamp(4rem,36cqh,7rem))] items-center justify-center rounded-[var(--rfr-video-tile-avatar-radius,var(--avatar-radius,9999px))] bg-[var(--rfr-video-tile-avatar-bg,hsl(var(--card)))] text-[color:var(--rfr-video-tile-avatar-fg,hsl(var(--card-foreground)))] font-medium select-none object-cover [translate:0_clamp(0px,calc((100cqh_-_var(--rfr-video-tile-avatar-size,clamp(4rem,36cqh,7rem)))/2),1rem)] [@container_(max-height:1.5rem)]:hidden'

/**
 * Initials inside the avatar circle — an SVG drawn to the circle's size, so the
 * letters scale with it instead of overflowing a small tile.
 */
export const videoTileInitialsClass = 'h-full w-full'

/**
 * Geometry of the initials SVG: a 40-unit square with the letters centred, at
 * the share of its height that Avatar gives them (23px in a 4rem circle).
 */
export const videoTileInitialsSvg = {
  viewBox: '0 0 40 40',
  x: 20,
  y: 20,
  fontSize: 14.4,
} as const

/** Cluster at the top start corner — the raised-hand badge. */
export const videoTileTopStartClass = 'absolute start-2 top-2 z-20 flex items-center gap-1'

/** Cluster at the top end corner — reaction, pin badge and the tile menu, in that order. */
export const videoTileTopEndClass = 'absolute end-2 top-2 z-20 flex items-center gap-1'

/**
 * Around the tile menu. A ghost Button or IconButton has no fill of its own and
 * would be lost on a picture, so it gets one here, with an edge and the size of
 * the badges. The other variants have a fill and keep it.
 */
export const videoTileMenuClass =
  'flex min-w-0 items-center gap-1 [--rfr-button-ghost-bg:var(--rfr-video-tile-menu-bg,hsl(var(--background)/0.9))] [--rfr-button-ghost-bg-hover:var(--rfr-video-tile-menu-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg:var(--rfr-video-tile-menu-fg,hsl(var(--foreground)))] [--rfr-button-ghost-fg-hover:var(--rfr-video-tile-menu-fg-hover,hsl(var(--accent-foreground)))] [--rfr-icon-button-radius:var(--rfr-video-tile-menu-radius,var(--radius-pill,9999px))] [--rfr-icon-button-height:var(--rfr-video-tile-menu-size,1.75rem)] [--rfr-icon-button-height-sm:var(--rfr-video-tile-menu-size,1.75rem)] [--rfr-icon-button-height-xs:var(--rfr-video-tile-menu-size,1.75rem)] [--rfr-icon-button-icon-size:var(--rfr-video-tile-menu-icon-size,1rem)] [--rfr-icon-button-icon-size-sm:var(--rfr-video-tile-menu-icon-size,1rem)] [--rfr-icon-button-icon-size-xs:var(--rfr-video-tile-menu-icon-size,1rem)] [:where(&_[class*=rfr-button-ghost])]:[box-shadow:inset_0_0_0_1px_var(--rfr-video-tile-menu-border,hsl(var(--foreground)/0.2)),var(--rfr-video-tile-shadow,var(--shadow-sm))]'

/** Round status badge (raised hand, pinned). */
export const videoTileBadgeVariants = cva({
  base: 'flex size-[var(--rfr-video-tile-badge-size,1.75rem)] items-center justify-center rounded-[var(--rfr-video-tile-badge-radius,var(--radius-pill,9999px))] [box-shadow:var(--rfr-video-tile-shadow,var(--shadow-sm))] backdrop-blur-sm [&_svg]:size-[calc(var(--rfr-video-tile-badge-size,1.75rem)*4/7)]',
  variants: {
    tone: {
      hand: 'bg-[var(--rfr-video-tile-badge-hand-bg,hsl(var(--warning)))] text-[color:var(--rfr-video-tile-badge-hand-fg,hsl(var(--warning-foreground)))]',
      pinned:
        'bg-[var(--rfr-video-tile-badge-bg,hsl(var(--background)/0.9))] text-[color:var(--rfr-video-tile-badge-fg,hsl(var(--primary-text,var(--primary))))]',
    },
  },
  defaultVariants: {
    tone: 'pinned',
  },
})

/**
 * Reaction badge — first item of the cluster at the top end corner.
 */
export const videoTileReactionBadgeClass =
  'flex h-[var(--rfr-video-tile-badge-size,1.75rem)] min-w-[var(--rfr-video-tile-badge-size,1.75rem)] items-center justify-center rounded-[var(--rfr-video-tile-badge-radius,var(--radius-pill,9999px))] bg-[var(--rfr-video-tile-badge-bg,hsl(var(--background)/0.9))] px-1.5 text-[length:calc(var(--rfr-video-tile-badge-size,1.75rem)*4/7)] leading-none [box-shadow:var(--rfr-video-tile-shadow,var(--shadow-sm))] backdrop-blur-sm'

/** The icons of a tile, drawn as lines on a 24-unit square. */
export const videoTileIcons = {
  speaking: { strokeWidth: 2.5, paths: ['M4 10v4', 'M9 6v12', 'M14 3v18', 'M19 8v8'] },
  screen: { strokeWidth: 2, paths: ['M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z', 'M8 21h8', 'M12 17v4'] },
  muted: {
    strokeWidth: 2,
    paths: [
      'M2 2l20 20',
      'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
      'M5 10v2a7 7 0 0 0 12 5',
      'M15 9.34V5a3 3 0 0 0-5.68-1.33',
      'M9 9v3a3 3 0 0 0 5.12 2.12',
      'M12 19v3',
    ],
  },
  hand: {
    strokeWidth: 2,
    paths: [
      'M18 11V6a2 2 0 0 0-4 0v5',
      'M14 10V4a2 2 0 0 0-4 0v2',
      'M10 10.5V6a2 2 0 0 0-4 0v8',
      'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15',
    ],
  },
  pin: {
    strokeWidth: 2,
    paths: [
      'M12 17v5',
      'M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z',
    ],
  },
} as const satisfies Record<string, { strokeWidth: number; paths: readonly string[] }>

export type VideoTileIcon = keyof typeof videoTileIcons
