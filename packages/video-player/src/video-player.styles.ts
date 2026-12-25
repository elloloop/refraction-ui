import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a video player reads. A brand sets any of them; each
 * falls back to the theme's tokens. The controls lie on a picture of unknown
 * brightness, so each has a fill of its own rather than relying on the shade.
 */
export const videoPlayerTokens: TokenContract = {
  name: 'video-player',
  tokens: {
    bg: { variable: '--rfr-video-player-bg', fallback: 'hsl(var(--neutral-foreground,var(--foreground)))', description: 'Behind the picture, where it leaves room' },
    radius: { variable: '--rfr-video-player-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    duration: { variable: '--rfr-video-player-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the controls take to come and go' },
    'shade-bg': { variable: '--rfr-video-player-shade-bg', fallback: 'hsl(var(--neutral-foreground,var(--foreground))/0.25)', description: 'Shade over the picture while it does not play' },
    'bar-bg': { variable: '--rfr-video-player-bar-bg', fallback: 'hsl(var(--neutral-foreground,var(--foreground))/0.5)', description: 'Shade at the lower edge, which fades out upwards' },
    'bar-padding-x': { variable: '--rfr-video-player-bar-padding-x', fallback: '0.75rem', description: 'Room between the sides and the controls in the lower row' },
    'bar-padding-y': { variable: '--rfr-video-player-bar-padding-y', fallback: '0.75rem', description: 'Room above and below the controls in the lower row' },
    'control-bg': { variable: '--rfr-video-player-control-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of a control' },
    'control-bg-hover': { variable: '--rfr-video-player-control-bg-hover', fallback: 'hsl(var(--background))', description: 'Fill of a control under the pointer' },
    'control-fg': { variable: '--rfr-video-player-control-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of a control' },
    'control-border': { variable: '--rfr-video-player-control-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Edge of a control, which sets it off from a picture of its own colour' },
    'control-border-width': { variable: '--rfr-video-player-control-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that edge' },
    'control-radius': { variable: '--rfr-video-player-control-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a control' },
    'control-shadow': { variable: '--rfr-video-player-control-shadow', fallback: 'var(--shadow-md)', description: 'Shadow of a control' },
    'control-size': { variable: '--rfr-video-player-control-size', fallback: '2.25rem', description: 'Width and height of a control in the lower row' },
    'play-size': { variable: '--rfr-video-player-play-size', fallback: '3.5rem', description: 'Width and height of the play button in the middle' },
    ring: { variable: '--rfr-video-player-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'ring-gap': { variable: '--rfr-video-player-ring-gap', fallback: 'hsl(var(--background))', description: 'Line between a control and its focus ring, which keeps the ring clear of the picture' },
    'empty-bg': { variable: '--rfr-video-player-empty-bg', fallback: 'hsl(var(--muted))', description: 'Fill while there is no video' },
    'empty-fg': { variable: '--rfr-video-player-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon and words while there is no video' },
    'empty-font-size': { variable: '--rfr-video-player-empty-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of those words' },
  },
}

export const playerVariants = cva({
  base: 'relative overflow-hidden rounded-[var(--rfr-video-player-radius,var(--card-radius,var(--radius)))]',
  variants: {
    size: {
      sm: 'max-w-sm',
      md: 'max-w-2xl',
      lg: 'max-w-4xl',
      full: 'w-full',
    },
    empty: {
      true: 'bg-[var(--rfr-video-player-empty-bg,hsl(var(--muted)))]',
      false: 'bg-[var(--rfr-video-player-bg,hsl(var(--neutral-foreground,var(--foreground))))]',
    },
  },
  defaultVariants: {
    size: 'full',
    empty: 'false',
  },
})

/** What stands where the video would be: an icon over a few words. */
export const videoPlayerEmptyClass =
  'flex flex-col items-center gap-2 px-4 text-center text-[length:var(--rfr-video-player-empty-font-size,var(--font-size-sm,0.875rem))] leading-5 font-medium text-[color:var(--rfr-video-player-empty-fg,hsl(var(--muted-foreground)))]'

/**
 * The row at the lower edge. Only its controls take the pointer, so a press
 * beside them still plays and pauses.
 */
export const controlsVariants = cva({
  base: 'absolute bottom-0 left-0 right-0 flex items-center gap-2 bg-gradient-to-t from-[var(--rfr-video-player-bar-bg,hsl(var(--neutral-foreground,var(--foreground))/0.5))] to-transparent px-[var(--rfr-video-player-bar-padding-x,0.75rem)] py-[var(--rfr-video-player-bar-padding-y,0.75rem)] pointer-events-none transition-opacity duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    // Hidden from the pointer, never from the keyboard.
    visibility: {
      visible: 'opacity-100 [&>button]:pointer-events-auto',
      hidden: 'opacity-0 has-[:focus-visible]:opacity-100',
    },
  },
  defaultVariants: {
    visibility: 'visible',
  },
})

/** The layer over the picture that holds the play button. */
export const overlayVariants = cva({
  base: 'absolute inset-0 transition-[opacity,background-color] duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    visibility: {
      visible: 'opacity-100',
      hidden: 'opacity-0 pointer-events-none has-[:focus-visible]:opacity-100',
    },
    // Only a still picture is shaded: one that plays is there to be watched.
    shaded: {
      true: 'bg-[var(--rfr-video-player-shade-bg,hsl(var(--neutral-foreground,var(--foreground))/0.25))]',
      false: 'bg-transparent',
    },
  },
  defaultVariants: {
    visibility: 'visible',
    shaded: 'true',
  },
})

/** The play button is the whole picture; the round mark in its middle shows it. */
export const videoPlayerPlayButtonClass =
  'group/play absolute inset-0 flex h-full w-full cursor-pointer items-center justify-center outline-none'

const control =
  'inline-flex shrink-0 items-center justify-center rounded-[var(--rfr-video-player-control-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-video-player-control-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-video-player-control-border,hsl(var(--foreground)/0.2))] bg-[var(--rfr-video-player-control-bg,hsl(var(--background)/0.9))] text-[color:var(--rfr-video-player-control-fg,hsl(var(--foreground)))] transition-[background-color,scale] duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none [&_svg]:pointer-events-none [&_svg]:shrink-0'

/** The round mark in the middle. */
export const videoPlayerPlayMarkClass = `${control} size-[var(--rfr-video-player-play-size,3.5rem)] [box-shadow:var(--rfr-video-player-control-shadow,var(--shadow-md))] group-hover/play:bg-[var(--rfr-video-player-control-bg-hover,hsl(var(--background)))] motion-safe:group-hover/play:scale-105 motion-safe:group-active/play:scale-100 group-focus-visible/play:[outline:2px_solid_var(--rfr-video-player-ring,hsl(var(--ring)))] group-focus-visible/play:[outline-offset:2px] group-focus-visible/play:[box-shadow:0_0_0_2px_var(--rfr-video-player-ring-gap,hsl(var(--background)))] [&_svg]:size-[calc(var(--rfr-video-player-play-size,3.5rem)*0.5)]`

/** A control in the lower row. */
export const videoPlayerControlClass = `${control} relative size-[var(--rfr-video-player-control-size,2.25rem)] cursor-pointer outline-none [box-shadow:var(--rfr-video-player-control-shadow,var(--shadow-md))] hover:bg-[var(--rfr-video-player-control-bg-hover,hsl(var(--background)))] focus-visible:[outline:2px_solid_var(--rfr-video-player-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] focus-visible:[box-shadow:0_0_0_2px_var(--rfr-video-player-ring-gap,hsl(var(--background)))] [&_svg]:size-[calc(var(--rfr-video-player-control-size,2.25rem)*0.5)] after:absolute after:left-1/2 after:top-1/2 after:size-11 after:-translate-x-1/2 after:-translate-y-1/2 after:content-['']`

/**
 * The icons, on a 24-unit square. `fill` is drawn solid, `stroke` as lines. The
 * play triangle sits by its centre of mass, not its box, so that it looks centred.
 */
export const videoPlayerIcons = {
  play: { fill: ['M8 5.1v13.8a1 1 0 0 0 1.54.84l10.7-6.9a1 1 0 0 0 0-1.68l-10.7-6.9A1 1 0 0 0 8 5.1Z'], stroke: [] },
  pause: {
    fill: [
      'M8.25 5A1.75 1.75 0 0 0 6.5 6.75v10.5a1.75 1.75 0 1 0 3.5 0V6.75A1.75 1.75 0 0 0 8.25 5Z',
      'M15.75 5A1.75 1.75 0 0 0 14 6.75v10.5a1.75 1.75 0 1 0 3.5 0V6.75A1.75 1.75 0 0 0 15.75 5Z',
    ],
    stroke: [],
  },
  sound: {
    fill: [],
    stroke: [
      'M11 4.7a.7.7 0 0 0-1.2-.5L6.41 7.59A1.4 1.4 0 0 1 5.42 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.42a1.4 1.4 0 0 1 .99.41l3.39 3.39a.7.7 0 0 0 1.2-.5Z',
      'M16 9a5 5 0 0 1 0 6',
      'M19.36 18.36a9 9 0 0 0 0-12.72',
    ],
  },
  muted: {
    fill: [],
    stroke: [
      'M11 4.7a.7.7 0 0 0-1.2-.5L6.41 7.59A1.4 1.4 0 0 1 5.42 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.42a1.4 1.4 0 0 1 .99.41l3.39 3.39a.7.7 0 0 0 1.2-.5Z',
      'm22 9-6 6',
      'm16 9 6 6',
    ],
  },
  empty: {
    fill: [],
    stroke: ['m16 13 5.22 3.48a.5.5 0 0 0 .78-.41V7.87a.5.5 0 0 0-.75-.43L16 10.5', 'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2Z'],
  },
} as const satisfies Record<string, { fill: readonly string[]; stroke: readonly string[] }>

export type VideoPlayerIcon = keyof typeof videoPlayerIcons
