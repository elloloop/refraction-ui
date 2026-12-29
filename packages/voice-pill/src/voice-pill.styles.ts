import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a voice pill reads. A brand sets any of them; each
 * falls back to the theme's tokens. The avatar has Avatar's size, corners and
 * text (`--rfr-avatar-size`, …) and the mute control a small Button's height.
 */
export const voicePillTokens: TokenContract = {
  name: 'voice-pill',
  tokens: {
    bg: { variable: '--rfr-voice-pill-bg', fallback: 'hsl(var(--background))', description: 'Surface' },
    fg: { variable: '--rfr-voice-pill-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'sub-fg': { variable: '--rfr-voice-pill-sub-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Line under the label' },
    border: { variable: '--rfr-voice-pill-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-voice-pill-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-voice-pill-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners' },
    shadow: { variable: '--rfr-voice-pill-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow' },
    padding: { variable: '--rfr-voice-pill-padding', fallback: '0.5rem', description: 'Room around the avatar and the mute control' },
    gap: { variable: '--rfr-voice-pill-gap', fallback: '0.75rem', description: 'Room between avatar and text' },
    'max-width': { variable: '--rfr-voice-pill-max-width', fallback: '22rem', description: 'Width at which it stops growing' },
    'font-size': { variable: '--rfr-voice-pill-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'font-weight': { variable: '--rfr-voice-pill-font-weight', fallback: '500', description: 'Weight of the label' },
    'sub-font-size': { variable: '--rfr-voice-pill-sub-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the line under it' },
    accent: { variable: '--rfr-voice-pill-accent', fallback: 'hsl(var(--primary))', description: 'Avatar and its pulse' },
    accentFg: { variable: '--rfr-voice-pill-accent-foreground', fallback: 'hsl(var(--primary-foreground))', description: 'Initials on it' },
    'user-accent': { variable: '--rfr-voice-pill-user-accent', fallback: 'hsl(var(--accent-foreground))', description: 'Avatar and its pulse while the user speaks' },
    'user-accent-fg': { variable: '--rfr-voice-pill-user-accent-foreground', fallback: 'hsl(var(--accent))', description: 'Initials on it' },
    'muted-accent': { variable: '--rfr-voice-pill-muted-accent', fallback: 'hsl(var(--muted))', description: 'Avatar while muted' },
    'muted-accent-fg': { variable: '--rfr-voice-pill-muted-accent-foreground', fallback: 'hsl(var(--muted-foreground))', description: 'Initials on it' },
    'button-fg': { variable: '--rfr-voice-pill-button-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Mute control' },
    'button-bg-hover': { variable: '--rfr-voice-pill-button-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the mute control under the pointer' },
    'button-fg-hover': { variable: '--rfr-voice-pill-button-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Mute control under the pointer' },
    'button-bg-pressed': { variable: '--rfr-voice-pill-button-bg-pressed', fallback: 'hsl(var(--muted))', description: 'Fill of the mute control while muted' },
    'button-fg-pressed': { variable: '--rfr-voice-pill-button-fg-pressed', fallback: 'hsl(var(--foreground))', description: 'Mute control while muted' },
    ring: { variable: '--rfr-voice-pill-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the mute control' },
    'ring-opacity': { variable: '--rfr-voice-pill-ring-opacity', fallback: '0', description: 'Strength of the pulse. The pill sets it from `intensity`; its own `style` can set another' },
    'ring-scale': { variable: '--rfr-voice-pill-ring-scale', fallback: '1', description: 'Size the pulse starts at, set the same way' },
    'pulse-duration': { variable: '--rfr-voice-pill-pulse-duration', fallback: '1400ms', description: 'Length of one pulse. The pill sets it; its own `style` can set another' },
    'pulse-delay': { variable: '--rfr-voice-pill-pulse-delay', fallback: '-700ms', description: 'How far the second pulse is behind the first, set the same way' },
  },
}

export const voicePillRootStyles = [
  'inline-flex min-w-0 max-w-[min(100%,calc(100vw-2rem),var(--rfr-voice-pill-max-width,22rem))] items-center gap-[var(--rfr-voice-pill-gap,0.75rem)] p-[var(--rfr-voice-pill-padding,0.5rem)]',
  'rounded-[var(--rfr-voice-pill-radius,var(--radius-pill,9999px))]',
  'border-[length:var(--rfr-voice-pill-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-voice-pill-border,hsl(var(--border)))]',
  'bg-[var(--rfr-voice-pill-bg,hsl(var(--background)))] text-[color:var(--rfr-voice-pill-fg,hsl(var(--foreground)))]',
  '[box-shadow:var(--rfr-voice-pill-shadow,var(--shadow-lg))]',
].join(' ')

/** Who is speaking picks the accent, which the avatar and its pulse share. */
export const voicePillSpeakerStyles = [
  '[--voice-pill-accent:var(--rfr-voice-pill-accent,hsl(var(--primary)))]',
  '[--voice-pill-accent-fg:var(--rfr-voice-pill-accent-foreground,hsl(var(--primary-foreground)))]',
  'data-[muted=false]:data-[speaker=user]:[--voice-pill-accent:var(--rfr-voice-pill-user-accent,hsl(var(--accent-foreground)))]',
  'data-[muted=false]:data-[speaker=user]:[--voice-pill-accent-fg:var(--rfr-voice-pill-user-accent-foreground,hsl(var(--accent)))]',
  'data-[muted=true]:[--voice-pill-accent:var(--rfr-voice-pill-muted-accent,hsl(var(--muted)))]',
  'data-[muted=true]:[--voice-pill-accent-fg:var(--rfr-voice-pill-muted-accent-foreground,hsl(var(--muted-foreground)))]',
].join(' ')

/**
 * Where it floats. The start and the end of the top and the bottom follow the
 * reading direction; the sides are the window's own left and right.
 */
export const voicePillPositionVariants = cva({
  base: 'z-50',
  variants: {
    position: {
      inline: 'relative',
      'top-start':
        'fixed top-[calc(env(safe-area-inset-top)+1rem)] left-[calc(env(safe-area-inset-left)+1rem)] rtl:left-auto rtl:right-[calc(env(safe-area-inset-right)+1rem)]',
      // Centred by margins: `left: 50%` would leave the pill half the screen.
      'top-center':
        'fixed top-[calc(env(safe-area-inset-top)+1rem)] inset-x-0 mx-auto w-fit',
      'top-end':
        'fixed top-[calc(env(safe-area-inset-top)+1rem)] right-[calc(env(safe-area-inset-right)+1rem)] rtl:right-auto rtl:left-[calc(env(safe-area-inset-left)+1rem)]',
      'bottom-start':
        'fixed bottom-[calc(env(safe-area-inset-bottom)+1rem)] left-[calc(env(safe-area-inset-left)+1rem)] rtl:left-auto rtl:right-[calc(env(safe-area-inset-right)+1rem)]',
      'bottom-center':
        'fixed bottom-[calc(env(safe-area-inset-bottom)+1rem)] inset-x-0 mx-auto w-fit',
      'bottom-end':
        'fixed bottom-[calc(env(safe-area-inset-bottom)+1rem)] right-[calc(env(safe-area-inset-right)+1rem)] rtl:right-auto rtl:left-[calc(env(safe-area-inset-left)+1rem)]',
      'left-start':
        'fixed left-[calc(env(safe-area-inset-left)+1rem)] top-[calc(env(safe-area-inset-top)+1rem)]',
      'left-center':
        'fixed left-[calc(env(safe-area-inset-left)+1rem)] top-1/2 -translate-y-1/2',
      'left-end':
        'fixed left-[calc(env(safe-area-inset-left)+1rem)] bottom-[calc(env(safe-area-inset-bottom)+1rem)]',
      'right-start':
        'fixed right-[calc(env(safe-area-inset-right)+1rem)] top-[calc(env(safe-area-inset-top)+1rem)]',
      'right-center':
        'fixed right-[calc(env(safe-area-inset-right)+1rem)] top-1/2 -translate-y-1/2',
      'right-end':
        'fixed right-[calc(env(safe-area-inset-right)+1rem)] bottom-[calc(env(safe-area-inset-bottom)+1rem)]',
    },
  },
  defaultVariants: {
    position: 'bottom-center',
  },
})

export const voicePillAvatarWrapStyles =
  'relative flex size-[var(--rfr-avatar-size,2.5rem)] shrink-0 items-center justify-center rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))]'

/**
 * A pulse starts behind the avatar and fades out at the edge of the pill, short
 * of the text. Where motion is reduced it stands still around the avatar.
 */
export const voicePillPulseRingStyles =
  'pointer-events-none absolute inset-[15%] rounded-[inherit] border-2 border-[color:var(--voice-pill-accent)] opacity-[var(--rfr-voice-pill-ring-opacity,0)] motion-safe:animate-ping motion-reduce:inset-0 motion-reduce:animate-none'

/** The second pulse, half a length behind. Where nothing moves one is enough. */
export const voicePillDelayedPulseRingStyles = `${voicePillPulseRingStyles} motion-reduce:hidden`

export const voicePillAvatarStyles =
  'relative z-10 flex size-full items-center justify-center overflow-hidden rounded-[inherit] bg-[var(--voice-pill-accent)] text-[length:var(--rfr-avatar-font-size,var(--font-size-sm,0.875rem))] leading-none uppercase text-[color:var(--voice-pill-accent-fg)] [font-weight:var(--rfr-avatar-font-weight,500)]'

/** The text keeps clear of the round end when nothing follows it. */
export const voicePillTextStyles = 'min-w-0 flex-1 last:pe-2'

export const voicePillLabelStyles =
  'block truncate text-[length:var(--rfr-voice-pill-font-size,var(--font-size-sm,0.875rem))] leading-tight [font-weight:var(--rfr-voice-pill-font-weight,500)]'

export const voicePillSubStyles =
  'mt-0.5 block truncate text-[length:var(--rfr-voice-pill-sub-font-size,var(--font-size-xs,0.75rem))] leading-tight text-[color:var(--rfr-voice-pill-sub-fg,hsl(var(--muted-foreground)))]'

/** A small ghost Button, round like the end of the pill it sits in, with a 44 px hit area. */
export const voicePillMuteButtonStyles = [
  'relative inline-flex size-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))] shrink-0 items-center justify-center rounded-[var(--rfr-voice-pill-radius,var(--radius-pill,9999px))]',
  "after:absolute after:left-1/2 after:top-1/2 after:h-full after:w-full after:min-h-[max(44px,2.75rem)] after:min-w-[max(44px,2.75rem)] after:-translate-x-1/2 after:-translate-y-1/2 after:content-['']",
  'text-[color:var(--rfr-voice-pill-button-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none',
  'aria-pressed:bg-[var(--rfr-voice-pill-button-bg-pressed,hsl(var(--muted)))] aria-pressed:text-[color:var(--rfr-voice-pill-button-fg-pressed,hsl(var(--foreground)))]',
  'aria-[pressed=false]:hover:bg-[var(--rfr-voice-pill-button-bg-hover,hsl(var(--accent)))] aria-[pressed=false]:hover:text-[color:var(--rfr-voice-pill-button-fg-hover,hsl(var(--accent-foreground)))]',
  'focus-visible:[outline:2px_solid_var(--rfr-voice-pill-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
].join(' ')
