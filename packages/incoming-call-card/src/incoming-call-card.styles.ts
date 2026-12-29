import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the card reads. A brand sets any of them; each falls
 * back to the theme's tokens. The halo follows the corners of the Avatar it
 * surrounds, so it reads that property too.
 */
export const incomingCallCardTokens: TokenContract = {
  name: 'incoming-call-card',
  tokens: {
    bg: { variable: '--rfr-incoming-call-card-bg', fallback: 'hsl(var(--card))', description: 'Surface' },
    fg: { variable: '--rfr-incoming-call-card-fg', fallback: 'hsl(var(--card-foreground))', description: "The caller's name" },
    border: { variable: '--rfr-incoming-call-card-border', fallback: 'hsl(var(--border))', description: 'Edge of the card' },
    'border-width': { variable: '--rfr-incoming-call-card-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    radius: { variable: '--rfr-incoming-call-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the card' },
    shadow: { variable: '--rfr-incoming-call-card-shadow', fallback: 'var(--dialog-shadow,var(--shadow-lg))', description: 'Shadow of the card over the app' },
    width: { variable: '--rfr-incoming-call-card-width', fallback: '22rem', description: 'Widest the card over the app gets' },
    'padding-x': { variable: '--rfr-incoming-call-card-padding-x', fallback: 'var(--card-padding,1.5rem)', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-incoming-call-card-padding-y', fallback: 'var(--card-padding,1.5rem)', description: 'Room above and below' },
    gap: { variable: '--rfr-incoming-call-card-gap', fallback: '1.25rem', description: 'Room between caller, countdown and buttons' },
    'title-font-size': { variable: '--rfr-incoming-call-card-title-font-size', fallback: '1.125rem', description: "Text size of the caller's name" },
    'title-font-size-window': { variable: '--rfr-incoming-call-card-title-font-size-window', fallback: '1.5rem', description: "Text size of the caller's name, window" },
    'title-font-weight': { variable: '--rfr-incoming-call-card-title-font-weight', fallback: '600', description: "Weight of the caller's name" },
    'description-fg': { variable: '--rfr-incoming-call-card-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Kind of call, where it comes from, and the seconds left' },
    'description-font-size': { variable: '--rfr-incoming-call-card-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the kind and of where the call comes from' },
    'avatar-size': { variable: '--rfr-incoming-call-card-avatar-size', fallback: 'var(--rfr-avatar-size-xl,4rem)', description: 'Width and height of the avatar' },
    'halo-border': { variable: '--rfr-incoming-call-card-halo-border', fallback: 'hsl(var(--primary)/0.3)', description: 'Ring around the avatar while it rings' },
    'halo-border-idle': { variable: '--rfr-incoming-call-card-halo-border-idle', fallback: 'hsl(var(--border))', description: 'Ring around the avatar once it has stopped' },
    'halo-border-width': { variable: '--rfr-incoming-call-card-halo-border-width', fallback: '4px', description: 'Width of that ring while it rings' },
    'pulse-bg': { variable: '--rfr-incoming-call-card-pulse-bg', fallback: 'hsl(var(--primary)/0.4)', description: 'Disc that grows from behind the avatar' },
    'pulse-duration': { variable: '--rfr-incoming-call-card-pulse-duration', fallback: '1.5s', description: 'Time it takes to grow' },
    'avatar-radius': { variable: '--rfr-avatar-radius', fallback: 'var(--avatar-radius,9999px)', description: 'Corners of the avatar, and of what surrounds it' },
    'bar-bg': { variable: '--rfr-incoming-call-card-bar-bg', fallback: 'hsl(var(--muted))', description: 'Track of the countdown' },
    'bar-fg': { variable: '--rfr-incoming-call-card-bar-fg', fallback: 'hsl(var(--primary))', description: 'Time left on that track' },
    'bar-height': { variable: '--rfr-incoming-call-card-bar-height', fallback: '0.25rem', description: 'Height of the track' },
    'button-height': { variable: '--rfr-incoming-call-card-button-height', fallback: '2.75rem', description: 'Least height of Accept and Decline' },
    'button-radius': { variable: '--rfr-incoming-call-card-button-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of Accept and Decline' },
    'button-font-size': { variable: '--rfr-incoming-call-card-button-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of Accept and Decline' },
    'button-font-weight': { variable: '--rfr-incoming-call-card-button-font-weight', fallback: '500', description: 'Weight of Accept and Decline' },
    'button-accept-bg': { variable: '--rfr-incoming-call-card-button-accept-bg', fallback: 'hsl(var(--success))', description: 'Fill of Accept' },
    'button-accept-bg-hover': { variable: '--rfr-incoming-call-card-button-accept-bg-hover', fallback: 'hsl(var(--success)/0.9)', description: 'Fill of Accept under the pointer' },
    'button-accept-fg': { variable: '--rfr-incoming-call-card-button-accept-fg', fallback: 'hsl(var(--success-foreground))', description: 'Text of Accept' },
    'button-decline-bg': { variable: '--rfr-incoming-call-card-button-decline-bg', fallback: 'hsl(var(--destructive))', description: 'Fill of Decline' },
    'button-decline-bg-hover': { variable: '--rfr-incoming-call-card-button-decline-bg-hover', fallback: 'hsl(var(--destructive)/0.9)', description: 'Fill of Decline under the pointer' },
    'button-decline-fg': { variable: '--rfr-incoming-call-card-button-decline-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Text of Decline' },
    ring: { variable: '--rfr-incoming-call-card-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-incoming-call-card-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the card takes to appear, and a button to change colour' },
  },
}

/**
 * The card container (the `alertdialog`). It receives programmatic focus on
 * mount, so it carries the same visible focus ring as the buttons.
 *
 * - `overlay` floats over the app: full width minus a gutter on phones,
 *   pinned to the top corner at the end of the line from `sm` up.
 * - `window` fills its whole (small, separate) window, and scrolls when the
 *   window is smaller than the call. Its ring is inside, where the window
 *   cannot cut it off.
 */
export const incomingCallCardVariants = cva({
  base: 'isolate flex flex-col items-center gap-[var(--rfr-incoming-call-card-gap,1.25rem)] bg-[var(--rfr-incoming-call-card-bg,hsl(var(--card)))] px-[var(--rfr-incoming-call-card-padding-x,var(--card-padding,1.5rem))] py-[var(--rfr-incoming-call-card-padding-y,var(--card-padding,1.5rem))] text-center text-[color:var(--rfr-incoming-call-card-fg,hsl(var(--card-foreground)))] outline-none focus-visible:[outline:2px_solid_var(--rfr-incoming-call-card-ring,hsl(var(--ring)))]',
  variants: {
    layout: {
      overlay:
        'fixed inset-x-4 top-4 z-50 mx-auto max-h-[calc(100dvh-2rem)] max-w-[var(--rfr-incoming-call-card-width,22rem)] overflow-y-auto overscroll-contain sm:start-auto sm:end-4 sm:mx-0 sm:w-full rounded-[var(--rfr-incoming-call-card-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-incoming-call-card-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-incoming-call-card-border,hsl(var(--border)))] [box-shadow:var(--rfr-incoming-call-card-shadow,var(--dialog-shadow,var(--shadow-lg)))] transition-[opacity,translate] duration-[var(--rfr-incoming-call-card-duration,var(--transition-duration,150ms))] ease-out starting:-translate-y-2 starting:opacity-0 motion-reduce:transition-none focus-visible:[outline-offset:2px]',
      window:
        'h-full min-h-full w-full overflow-y-auto [justify-content:safe_center] focus-visible:[outline-offset:-2px]',
    },
  },
  defaultVariants: {
    layout: 'overlay',
  },
})

/**
 * Wrapper around the avatar: a static halo that always marks "ringing". Its
 * margin is the room the halo takes, so the halo does not eat into the gap.
 */
export const incomingCallCardAvatarRingVariants = cva({
  base: 'relative m-1.5 inline-flex shrink-0 rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))] [&>*:last-child]:size-[var(--rfr-incoming-call-card-avatar-size,var(--rfr-avatar-size-xl,4rem))]',
  variants: {
    ringing: {
      true: '[box-shadow:0_0_0_2px_var(--rfr-incoming-call-card-bg,hsl(var(--card))),0_0_0_calc(2px+var(--rfr-incoming-call-card-halo-border-width,4px))_var(--rfr-incoming-call-card-halo-border,hsl(var(--primary)/0.3))]',
      false:
        '[box-shadow:0_0_0_2px_var(--rfr-incoming-call-card-bg,hsl(var(--card))),0_0_0_4px_var(--rfr-incoming-call-card-halo-border-idle,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    ringing: 'true',
  },
})

/**
 * The disc that grows from behind the avatar. It starts smaller than the
 * avatar, so it has faded before it reaches the edge of the card, and it lies
 * under the text. It is purely decorative and is removed entirely under
 * `prefers-reduced-motion`, leaving the static halo.
 */
export const incomingCallCardRingPulseClass =
  'pointer-events-none absolute inset-[10%] -z-1 rounded-[inherit] bg-[var(--rfr-incoming-call-card-pulse-bg,hsl(var(--primary)/0.4))] animate-[ping_var(--rfr-incoming-call-card-pulse-duration,1.5s)_cubic-bezier(0,0,0.2,1)_infinite] motion-reduce:animate-none motion-reduce:hidden'

/** Name and description, which belong together. */
export const incomingCallCardCallerClass = 'flex w-full min-w-0 flex-col items-center gap-1.5'

/** Caller's name (the dialog's accessible name). */
export const incomingCallCardTitleVariants = cva({
  base: 'max-w-full text-balance break-words leading-tight tracking-tight [font-weight:var(--rfr-incoming-call-card-title-font-weight,600)]',
  variants: {
    layout: {
      overlay: 'text-[length:var(--rfr-incoming-call-card-title-font-size,1.125rem)]',
      window: 'text-[length:var(--rfr-incoming-call-card-title-font-size-window,1.5rem)]',
    },
  },
  defaultVariants: {
    layout: 'overlay',
  },
})

/** Kind + context block (the dialog's accessible description). */
export const incomingCallCardDescriptionClass =
  'flex max-w-full flex-col items-center gap-1 text-[length:var(--rfr-incoming-call-card-description-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-incoming-call-card-description-fg,hsl(var(--muted-foreground)))]'

/** "Incoming video call" line with its icon. */
export const incomingCallCardKindClass = 'inline-flex max-w-full items-center gap-1.5'

/** Optional context line, e.g. the meeting or team name. */
export const incomingCallCardContextClass = 'max-w-full text-balance break-words'

/** Countdown block (text + decorative progress track). */
export const incomingCallCardCountdownClass = 'flex w-full flex-col items-center gap-2'

/** Countdown text. */
export const incomingCallCardCountdownTextClass =
  'text-[length:var(--font-size-xs,0.75rem)] leading-4 tabular-nums text-[color:var(--rfr-incoming-call-card-description-fg,hsl(var(--muted-foreground)))]'

/** Countdown progress track. */
export const incomingCallCardCountdownTrackClass =
  'h-[var(--rfr-incoming-call-card-bar-height,0.25rem)] w-full overflow-hidden rounded-[var(--radius-pill,9999px)] bg-[var(--rfr-incoming-call-card-bar-bg,hsl(var(--muted)))]'

/** Countdown progress bar; its width is set inline from the countdown fraction. */
export const incomingCallCardCountdownBarClass =
  'h-full rounded-[inherit] bg-[var(--rfr-incoming-call-card-bar-fg,hsl(var(--primary)))] transition-[width] duration-1000 ease-linear motion-reduce:transition-none'

/** Row holding Decline and Accept. Labels too long for one row stack. */
export const incomingCallCardActionsClass = 'flex w-full flex-wrap gap-3'

/**
 * Accept / Decline buttons. Colour is a secondary cue only: each button also
 * has its own icon and visible text, and both are at least 44 px tall.
 */
export const incomingCallCardActionVariants = cva({
  base: 'inline-flex min-h-[var(--rfr-incoming-call-card-button-height,2.75rem)] min-w-min flex-1 basis-0 cursor-pointer items-center justify-center gap-2 whitespace-nowrap rounded-[var(--rfr-incoming-call-card-button-radius,var(--radius-pill,9999px))] px-4 text-[length:var(--rfr-incoming-call-card-button-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-incoming-call-card-button-font-weight,500)] transition-colors duration-[var(--rfr-incoming-call-card-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-incoming-call-card-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:pointer-events-none disabled:opacity-[var(--disabled-opacity,0.5)]',
  variants: {
    action: {
      accept:
        'bg-[var(--rfr-incoming-call-card-button-accept-bg,hsl(var(--success)))] text-[color:var(--rfr-incoming-call-card-button-accept-fg,hsl(var(--success-foreground)))] hover:bg-[var(--rfr-incoming-call-card-button-accept-bg-hover,hsl(var(--success)/0.9))]',
      decline:
        'bg-[var(--rfr-incoming-call-card-button-decline-bg,hsl(var(--destructive)))] text-[color:var(--rfr-incoming-call-card-button-decline-fg,hsl(var(--destructive-foreground)))] hover:bg-[var(--rfr-incoming-call-card-button-decline-bg-hover,hsl(var(--destructive)/0.9))]',
    },
  },
  defaultVariants: {
    action: 'accept',
  },
})

/** Icon inside an action button or the kind line. */
export const incomingCallCardIconClass = 'size-4 shrink-0'
