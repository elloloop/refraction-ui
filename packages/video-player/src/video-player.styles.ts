import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a video player reads. A brand sets any of them; each
 * falls back to the theme's tokens. The controls lie on a picture of unknown
 * brightness, so the bar and the play button have a fill of their own rather
 * than relying on the shade.
 */
export const videoPlayerTokens: TokenContract = {
  name: 'video-player',
  tokens: {
    bg: { variable: '--rfr-video-player-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,var(--foreground))))', description: 'Behind the picture, where it leaves room' },
    radius: { variable: '--rfr-video-player-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    duration: { variable: '--rfr-video-player-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the controls take to come and go' },
    'shade-bg': { variable: '--rfr-video-player-shade-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/0.25)', description: 'Shade over the picture while it does not play' },
    'bar-bg': { variable: '--rfr-video-player-bar-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of the bar that holds the controls below' },
    'bar-border': { variable: '--rfr-video-player-bar-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Edge of the bar, which sets it off from a picture of its own colour' },
    'bar-border-width': { variable: '--rfr-video-player-bar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that edge' },
    'bar-radius': { variable: '--rfr-video-player-bar-radius', fallback: 'var(--radius)', description: 'Corners of the bar' },
    'bar-shadow': { variable: '--rfr-video-player-bar-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the bar' },
    'bar-height': { variable: '--rfr-video-player-bar-height', fallback: '2.5rem', description: 'Height of the bar' },
    'bar-padding-x': { variable: '--rfr-video-player-bar-padding-x', fallback: '0.5rem', description: 'Room between the bar and the sides of the picture' },
    'bar-padding-y': { variable: '--rfr-video-player-bar-padding-y', fallback: '0.5rem', description: 'Room between the bar and the lower edge of the picture' },
    'bar-button-bg': { variable: '--rfr-video-player-bar-button-bg', fallback: 'transparent', description: 'Fill of a button in the bar' },
    'bar-button-bg-hover': { variable: '--rfr-video-player-bar-button-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a button in the bar under the pointer' },
    'bar-button-fg': { variable: '--rfr-video-player-bar-button-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of a button in the bar' },
    'bar-button-fg-hover': { variable: '--rfr-video-player-bar-button-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Icon of a button in the bar under the pointer' },
    'bar-button-radius': { variable: '--rfr-video-player-bar-button-radius', fallback: 'var(--button-radius,calc(var(--radius) - 2px))', description: 'Corners of a button in the bar' },
    'bar-button-icon-size': { variable: '--rfr-video-player-bar-button-icon-size', fallback: '1.25rem', description: 'Icon of a button in the bar' },
    'control-size': { variable: '--rfr-video-player-control-size', fallback: '2rem', description: 'Width and height of a button in the bar' },
    'slider-track-height': { variable: '--rfr-video-player-slider-track-height', fallback: '0.25rem', description: 'Height of the track of the slider. Its colours are those of `--rfr-slider-*`' },
    'slider-thumb-size': { variable: '--rfr-video-player-slider-thumb-size', fallback: '0.875rem', description: 'Width and height of the thumb of the slider' },
    'time-fg': { variable: '--rfr-video-player-time-fg', fallback: 'hsl(var(--foreground))', description: 'The time beside the slider' },
    'time-font-size': { variable: '--rfr-video-player-time-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time' },
    'control-bg': { variable: '--rfr-video-player-control-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Fill of the play button in the middle' },
    'control-bg-hover': { variable: '--rfr-video-player-control-bg-hover', fallback: 'hsl(var(--background))', description: 'Fill of the play button under the pointer' },
    'control-fg': { variable: '--rfr-video-player-control-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of the play button' },
    'control-border': { variable: '--rfr-video-player-control-border', fallback: 'hsl(var(--foreground)/0.2)', description: 'Edge of the play button, which sets it off from a picture of its own colour' },
    'control-border-width': { variable: '--rfr-video-player-control-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that edge' },
    'control-radius': { variable: '--rfr-video-player-control-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the play button' },
    'control-shadow': { variable: '--rfr-video-player-control-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the play button' },
    'play-size': { variable: '--rfr-video-player-play-size', fallback: '3.5rem', description: 'Width and height of the play button in the middle. Its icon is half as large' },
    ring: { variable: '--rfr-video-player-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'ring-gap': { variable: '--rfr-video-player-ring-gap', fallback: 'hsl(var(--background))', description: 'Line between a control and its focus ring, which keeps the ring clear of the picture' },
    'empty-bg': { variable: '--rfr-video-player-empty-bg', fallback: 'hsl(var(--muted))', description: 'Fill where there is no video, or one that cannot be loaded' },
    'empty-fg': { variable: '--rfr-video-player-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon and words there' },
    'empty-font-size': { variable: '--rfr-video-player-empty-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of those words' },
  },
}

export const playerVariants = cva({
  base: 'relative overflow-hidden rounded-[var(--rfr-video-player-radius,var(--card-radius,var(--radius)))]',
  variants: {
    size: {
      sm: 'w-full max-w-sm',
      md: 'w-full max-w-2xl',
      lg: 'w-full max-w-4xl',
      full: 'w-full',
    },
    empty: {
      true: 'bg-[var(--rfr-video-player-empty-bg,hsl(var(--muted)))]',
      false: 'bg-[var(--rfr-video-player-bg,hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))))]',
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
 * The strip at the lower edge, which holds the bar. Only the bar takes the
 * pointer, so a press beside it still plays and pauses.
 */
export const controlsVariants = cva({
  base: 'absolute inset-x-0 bottom-0 [container-type:inline-size] px-[var(--rfr-video-player-bar-padding-x,0.5rem)] pb-[var(--rfr-video-player-bar-padding-y,0.5rem)] pointer-events-none transition-opacity duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    // Hidden from the pointer, never from the keyboard.
    visibility: {
      visible: 'opacity-100 [&>*]:pointer-events-auto',
      hidden: 'opacity-0 has-[:focus-visible]:opacity-100',
    },
  },
  defaultVariants: {
    visibility: 'visible',
  },
})

/** The bar: play, sound, the slider and the time. */
export const videoPlayerBarClass =
  'flex h-[var(--rfr-video-player-bar-height,2.5rem)] items-center rounded-[var(--rfr-video-player-bar-radius,var(--radius))] border-[length:var(--rfr-video-player-bar-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-video-player-bar-border,hsl(var(--foreground)/0.2))] bg-[var(--rfr-video-player-bar-bg,hsl(var(--background)/0.9))] [box-shadow:var(--rfr-video-player-bar-shadow,var(--shadow-sm))]'

/** Around the slider. It gives way where the bar has room for the buttons only. */
export const videoPlayerSliderClass =
  'me-4 hidden min-w-0 flex-1 [--rfr-slider-track-height:var(--rfr-video-player-slider-track-height,0.25rem)] [--rfr-slider-thumb-size:var(--rfr-video-player-slider-thumb-size,0.875rem)] [@container(min-width:9rem)]:block'

/** The time beside the slider. It is the first to go where the bar is short. */
export const videoPlayerTimeVariants = cva({
  base: 'hidden shrink-0 pe-4 text-[length:var(--rfr-video-player-time-font-size,var(--font-size-xs,0.75rem))] leading-none whitespace-nowrap tabular-nums text-[color:var(--rfr-video-player-time-fg,hsl(var(--foreground)))]',
  variants: {
    // From one hour the time is longer.
    hours: {
      true: '[@container(min-width:19rem)]:block',
      false: '[@container(min-width:17rem)]:block',
    },
  },
  defaultVariants: {
    hours: 'false',
  },
})

/** The layer over the picture that holds the play button. */
export const overlayVariants = cva({
  base: 'absolute inset-0 transition-[opacity,background-color] duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    visibility: {
      visible: 'opacity-100',
      hidden: 'opacity-0 pointer-events-none',
    },
    // Only a still picture is shaded: one that plays is there to be watched.
    shaded: {
      true: 'bg-[var(--rfr-video-player-shade-bg,hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/0.25))]',
      false: 'bg-transparent',
    },
  },
  defaultVariants: {
    visibility: 'visible',
    shaded: 'true',
  },
})

/**
 * The whole picture plays and pauses; the round mark in its middle shows it.
 * This is for the pointer. The bar has the same button for everybody else.
 */
export const videoPlayerPlayButtonClass = 'group/play absolute inset-0 cursor-pointer'

/** What holds the mark: the middle of the picture, clear of the bar. */
export const videoPlayerMiddleClass =
  'pointer-events-none absolute inset-x-0 inset-y-[calc(var(--rfr-video-player-bar-height,2.5rem)+var(--rfr-video-player-bar-padding-y,0.5rem))] flex items-center justify-center [container-type:size]'

/**
 * The round mark in the middle: the play button, or a spinner while the video
 * loads. It gets smaller where the bar is close, and the play button goes where
 * only a dot of it would be left.
 */
export const videoPlayerPlayMarkClass =
  'inline-flex size-[min(var(--rfr-video-player-play-size,3.5rem),100cqh)] shrink-0 items-center justify-center rounded-[var(--rfr-video-player-control-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-video-player-control-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-video-player-control-border,hsl(var(--foreground)/0.2))] bg-[var(--rfr-video-player-control-bg,hsl(var(--background)/0.9))] text-[color:var(--rfr-video-player-control-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-video-player-control-shadow,var(--shadow-sm))] transition-[background-color,scale] duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none group-hover/play:bg-[var(--rfr-video-player-control-bg-hover,hsl(var(--background)))] motion-safe:group-hover/play:scale-105 motion-safe:group-active/play:scale-100 [&>svg]:size-1/2 [@container(max-height:1.74rem)]:has-[>svg]:hidden'

/** A button in the bar. A finger may land beside it: it answers to a square of 40 pixels. */
export const videoPlayerControlClass =
  "relative mx-1 inline-flex size-[var(--rfr-video-player-control-size,2rem)] shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-video-player-bar-button-radius,var(--button-radius,calc(var(--radius)-2px)))] bg-[var(--rfr-video-player-bar-button-bg,transparent)] text-[color:var(--rfr-video-player-bar-button-fg,hsl(var(--foreground)))] outline-none transition-[background-color,color] duration-[var(--rfr-video-player-duration,var(--transition-duration,150ms))] motion-reduce:transition-none hover:bg-[var(--rfr-video-player-bar-button-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-video-player-bar-button-fg-hover,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-video-player-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] focus-visible:[box-shadow:0_0_0_2px_var(--rfr-video-player-ring-gap,hsl(var(--background)))] [&_svg]:pointer-events-none [&_svg]:size-[var(--rfr-video-player-bar-button-icon-size,1.25rem)] [&_svg]:shrink-0 after:absolute after:left-1/2 after:top-1/2 after:size-10 after:-translate-x-1/2 after:-translate-y-1/2 after:content-['']"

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
  replay: { fill: [], stroke: ['M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8', 'M3 3v5h5'] },
  empty: {
    fill: [],
    stroke: ['m16 13 5.22 3.48a.5.5 0 0 0 .78-.41V7.87a.5.5 0 0 0-.75-.43L16 10.5', 'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2Z'],
  },
  error: {
    fill: [],
    stroke: [
      'M10.66 6H14a2 2 0 0 1 2 2v2.5l5.248-3.062A.5.5 0 0 1 22 7.87v8.196',
      'M16 16a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h2',
      'm2 2 20 20',
    ],
  },
} as const satisfies Record<string, { fill: readonly string[]; stroke: readonly string[] }>

export type VideoPlayerIcon = keyof typeof videoPlayerIcons
