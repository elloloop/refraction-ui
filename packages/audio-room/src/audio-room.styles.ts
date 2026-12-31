import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the audio room reads. A brand sets any of them; each
 * falls back to the theme's tokens. An orb is an Avatar with states around it,
 * so its fill, initials, corners and hairline are the Avatar's.
 */
export const audioRoomTokens: TokenContract = {
  name: 'audio-room',
  tokens: {
    'padding-x': { variable: '--rfr-audio-room-padding-x', fallback: '1rem', description: 'Room left and right in the room' },
    'padding-y': { variable: '--rfr-audio-room-padding-y', fallback: '1.5rem', description: 'Room above and below in the room' },
    gap: { variable: '--rfr-audio-room-gap', fallback: '0.5rem', description: 'Room between two people' },
    'row-gap': { variable: '--rfr-audio-room-row-gap', fallback: '1.5rem', description: 'Room between two rows' },
    'item-width': { variable: '--rfr-audio-room-item-width', fallback: '6.5rem', description: 'Width a person takes, name included' },
    'orb-size': { variable: '--rfr-audio-room-orb-size', fallback: '5rem', description: 'Width and height of an orb' },
    'orb-font-size': { variable: '--rfr-audio-room-orb-font-size', fallback: 'calc(var(--rfr-audio-room-orb-size,5rem)*0.3)', description: 'Text size of the initials' },
    'speaking-border': { variable: '--rfr-audio-room-speaking-border', fallback: 'hsl(var(--primary))', description: 'Ring around whoever speaks' },
    'speaking-border-width': { variable: '--rfr-audio-room-speaking-border-width', fallback: '3px', description: 'Width of that ring' },
    'speaking-bg': { variable: '--rfr-audio-room-speaking-bg', fallback: 'hsl(var(--primary)/0.2)', description: 'Glow outside that ring' },
    'name-fg': { variable: '--rfr-audio-room-name-fg', fallback: 'hsl(var(--foreground))', description: 'Name below an orb' },
    'name-font-size': { variable: '--rfr-audio-room-name-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name' },
    'name-font-weight': { variable: '--rfr-audio-room-name-font-weight', fallback: '500', description: 'Weight of the name' },
    'badge-size': { variable: '--rfr-audio-room-badge-size', fallback: '1.5rem', description: 'Width and height of the badges' },
    'badge-radius': { variable: '--rfr-audio-room-badge-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the badges' },
    'badge-border': { variable: '--rfr-audio-room-badge-border', fallback: 'hsl(var(--background))', description: 'Gap around a badge. Set it to the colour of the surface the room is on' },
    'badge-muted-bg': { variable: '--rfr-audio-room-badge-muted-bg', fallback: 'hsl(var(--destructive))', description: 'Fill of the badge of a muted microphone' },
    'badge-muted-fg': { variable: '--rfr-audio-room-badge-muted-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Its icon' },
    'badge-hand-bg': { variable: '--rfr-audio-room-badge-hand-bg', fallback: 'hsl(var(--warning))', description: 'Fill of the badge of a raised hand' },
    'badge-hand-fg': { variable: '--rfr-audio-room-badge-hand-fg', fallback: 'hsl(var(--warning-foreground))', description: 'Its icon' },
    duration: { variable: '--rfr-audio-room-duration', fallback: 'calc(var(--transition-duration,150ms)*2)', description: 'Time the ring takes to appear' },
    'avatar-bg': { variable: '--rfr-avatar-bg', fallback: 'hsl(var(--muted))', description: 'Fill behind the initials' },
    'avatar-fg': { variable: '--rfr-avatar-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Initials' },
    'avatar-font-weight': { variable: '--rfr-avatar-font-weight', fallback: '500', description: 'Weight of the initials' },
    'avatar-radius': { variable: '--rfr-avatar-radius', fallback: 'var(--avatar-radius,9999px)', description: 'Corners of an orb' },
    'avatar-border': { variable: '--rfr-avatar-border', fallback: 'hsl(var(--foreground)/0.08)', description: 'Hairline inside its edge' },
    'avatar-border-width': { variable: '--rfr-avatar-border-width', fallback: 'var(--border-width,1px)', description: 'Width of that hairline' },
  },
}

/**
 * The room: people side by side in the middle, as many to a row as
 * `--audio-room-columns` says, which adapters set inline from `orbColumns`.
 * Where fewer fit, fewer stand in a row, and a short last row is centred too.
 */
export const audioRoomVariants = cva({
  base: 'mx-auto flex w-full max-w-[calc(var(--audio-room-columns,4)*(var(--rfr-audio-room-item-width,6.5rem)+var(--rfr-audio-room-gap,0.5rem))+2*var(--rfr-audio-room-padding-x,1rem))] flex-wrap items-start justify-center gap-x-[var(--rfr-audio-room-gap,0.5rem)] gap-y-[var(--rfr-audio-room-row-gap,1.5rem)] px-[var(--rfr-audio-room-padding-x,1rem)] py-[var(--rfr-audio-room-padding-y,1.5rem)]',
  variants: {},
  defaultVariants: {},
})

/**
 * Wrapper cell for a single orb + name label combination.
 * Keeps the avatar and label centred as a column.
 */
export const audioRoomOrbCellVariants = cva({
  base: 'flex w-[var(--rfr-audio-room-item-width,6.5rem)] min-w-0 flex-col items-center gap-4',
  variants: {},
  defaultVariants: {},
})

/**
 * The circular avatar / speaking indicator. It does not clip: the badges sit
 * over its edge.
 *
 * - `speaking` grows a ring around it, a gap away from the picture, and a
 *   glow around that.
 * - `muted` changes nothing here: the badge says it, and the person stays as
 *   readable as the others.
 */
export const speakingOrbVariants = cva({
  base: "relative isolate inline-flex size-[var(--rfr-audio-room-orb-size,5rem)] shrink-0 select-none items-center justify-center rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))] bg-[var(--rfr-avatar-bg,hsl(var(--muted)))] text-[length:var(--rfr-audio-room-orb-font-size,calc(var(--rfr-audio-room-orb-size,5rem)*0.3))] leading-none text-[color:var(--rfr-avatar-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-avatar-font-weight,500)] after:pointer-events-none after:absolute after:inset-[calc(-2px-var(--rfr-audio-room-speaking-border-width,3px))] after:rounded-[calc(var(--rfr-avatar-radius,var(--avatar-radius,9999px))+2px+var(--rfr-audio-room-speaking-border-width,3px))] after:border-solid after:border-[length:var(--rfr-audio-room-speaking-border-width,3px)] after:border-[color:var(--rfr-audio-room-speaking-border,hsl(var(--primary)))] after:[box-shadow:0_0_0_4px_var(--rfr-audio-room-speaking-bg,hsl(var(--primary)/0.2))] after:transition-[opacity,scale] after:duration-[var(--rfr-audio-room-duration,calc(var(--transition-duration,150ms)*2))] after:ease-out after:content-[''] motion-reduce:after:transition-none",
  variants: {
    speaking: {
      true: 'after:scale-100 after:opacity-100',
      false: 'after:scale-90 after:opacity-0',
    },
    muted: {
      true: '',
      false: '',
    },
  },
  defaultVariants: {
    speaking: 'false',
    muted: 'false',
  },
})

/**
 * The picture, over the initials, which show while it loads. The hairline is
 * an outline, because a shadow inside an image is painted under its pixels.
 */
export const speakingOrbImageClass =
  'absolute inset-0 size-full rounded-[inherit] object-cover [outline:var(--rfr-avatar-border-width,var(--border-width,1px))_solid_var(--rfr-avatar-border,hsl(var(--foreground)/0.08))] [outline-offset:calc(var(--rfr-avatar-border-width,var(--border-width,1px))*-1)]'

/** The initials, with the same hairline. */
export const speakingOrbInitialsClass =
  'absolute inset-0 flex items-center justify-center overflow-hidden rounded-[inherit] [outline:var(--rfr-avatar-border-width,var(--border-width,1px))_solid_var(--rfr-avatar-border,hsl(var(--foreground)/0.08))] [outline-offset:calc(var(--rfr-avatar-border-width,var(--border-width,1px))*-1)]'

/** Name label rendered below each orb. A long name takes a second line. */
export const audioRoomNameLabelClass =
  'line-clamp-2 max-w-full break-words text-balance text-center text-[length:var(--rfr-audio-room-name-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-audio-room-name-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-audio-room-name-font-weight,500)]'

const badge =
  'absolute z-10 inline-flex size-[var(--rfr-audio-room-badge-size,1.5rem)] items-center justify-center rounded-[var(--rfr-audio-room-badge-radius,var(--radius-pill,9999px))] [box-shadow:0_0_0_2px_var(--rfr-audio-room-badge-border,hsl(var(--background)))]'

/**
 * Muted badge — a small indicator on the edge of the orb, at the bottom end,
 * to show the microphone is off.
 */
export const audioRoomMutedBadgeClass = `${badge} bottom-0 end-0 bg-[var(--rfr-audio-room-badge-muted-bg,hsl(var(--destructive)))] text-[color:var(--rfr-audio-room-badge-muted-fg,hsl(var(--destructive-foreground)))]`

/**
 * Hand-raise badge — shown on the edge of the orb, at the top end.
 */
export const audioRoomHandBadgeClass = `${badge} end-0 top-0 bg-[var(--rfr-audio-room-badge-hand-bg,hsl(var(--warning)))] text-[color:var(--rfr-audio-room-badge-hand-fg,hsl(var(--warning-foreground)))]`

/** Icon of a badge. */
export const audioRoomBadgeIconClass = 'size-[60%] shrink-0'
