import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonVariants } from '@refraction-ui/button'
import { callControlButtonVariants } from '@refraction-ui/call-controls'
import { selectIconClass, selectTriggerVariants } from '@refraction-ui/select'

/**
 * Every custom property the lobby reads for itself. A brand sets any of them;
 * each falls back to the theme's tokens. Its toggles, lists of devices and Join
 * button are the ones of the call bar, Select and Button, and read those
 * properties (`--rfr-call-controls-*`, `--rfr-select-*`, `--rfr-button-*`): set
 * there, they change here too.
 */
export const preCallLobbyTokens: TokenContract = {
  name: 'pre-call-lobby',
  tokens: {
    bg: { variable: '--rfr-pre-call-lobby-bg', fallback: 'hsl(var(--card))', description: 'Surface' },
    fg: { variable: '--rfr-pre-call-lobby-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text on it' },
    border: { variable: '--rfr-pre-call-lobby-border', fallback: 'hsl(var(--border))', description: 'Edge' },
    'border-width': { variable: '--rfr-pre-call-lobby-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    radius: { variable: '--rfr-pre-call-lobby-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-pre-call-lobby-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    width: { variable: '--rfr-pre-call-lobby-width', fallback: '32rem', description: 'Widest it gets' },
    'padding-x': { variable: '--rfr-pre-call-lobby-padding-x', fallback: 'var(--card-padding,1.5rem)', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-pre-call-lobby-padding-y', fallback: 'var(--card-padding,1.5rem)', description: 'Room above and below' },
    gap: { variable: '--rfr-pre-call-lobby-gap', fallback: '1.25rem', description: 'Room between its parts' },
    'preview-bg': { variable: '--rfr-pre-call-lobby-preview-bg', fallback: 'hsl(var(--muted))', description: 'Behind the camera picture' },
    'preview-fg': { variable: '--rfr-pre-call-lobby-preview-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon and text while there is no picture' },
    'preview-radius': { variable: '--rfr-pre-call-lobby-preview-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of the camera picture' },
    'label-fg': { variable: '--rfr-pre-call-lobby-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Names of the devices and of the level' },
    'label-font-size': { variable: '--rfr-pre-call-lobby-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of those names' },
    'level-bg': { variable: '--rfr-pre-call-lobby-level-bg', fallback: 'hsl(var(--muted-foreground)/0.3)', description: 'Bars of the microphone level that are not lit' },
    'level-fg': { variable: '--rfr-pre-call-lobby-level-fg', fallback: 'hsl(var(--primary))', description: 'Bars that are lit' },
    'toggle-icon-size': { variable: '--rfr-call-controls-icon-size', fallback: '1.25rem', description: 'Width and height of its icon' },
    'select-padding-x': { variable: '--rfr-select-padding-x', fallback: '0.75rem', description: 'Room left and right in it' },
    'select-placeholder': { variable: '--rfr-select-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text in it while no device is selected' },
    'button-height': { variable: '--rfr-button-height-lg', fallback: 'calc(var(--input-height,2.5rem) + 0.25rem)', description: 'Least height of Join' },
  },
}

/**
 * Outer lobby card — a centered panel that holds all preflight controls.
 */
export const preCallLobbyVariants = cva({
  base: 'mx-auto flex w-full max-w-[var(--rfr-pre-call-lobby-width,32rem)] flex-col gap-[var(--rfr-pre-call-lobby-gap,1.25rem)] rounded-[var(--rfr-pre-call-lobby-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-pre-call-lobby-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-pre-call-lobby-border,hsl(var(--border)))] bg-[var(--rfr-pre-call-lobby-bg,hsl(var(--card)))] px-[var(--rfr-pre-call-lobby-padding-x,var(--card-padding,1.5rem))] py-[var(--rfr-pre-call-lobby-padding-y,var(--card-padding,1.5rem))] text-[color:var(--rfr-pre-call-lobby-fg,hsl(var(--card-foreground)))] [box-shadow:var(--rfr-pre-call-lobby-shadow,var(--card-shadow,var(--shadow-sm)))]',
  variants: {},
  defaultVariants: {},
})

/**
 * Camera preview area. The `camera` variant switches between the live preview
 * slot and a placeholder shown when the camera is off. A `<video>` or a picture
 * in the slot fills it.
 */
export const preCallCameraVariants = cva({
  base: 'relative flex aspect-video w-full items-center justify-center overflow-hidden rounded-[var(--rfr-pre-call-lobby-preview-radius,calc(var(--radius)-2px))] bg-[var(--rfr-pre-call-lobby-preview-bg,hsl(var(--muted)))] [&>:is(video,img,svg)]:size-full [&>:is(video,img)]:object-cover',
  variants: {
    camera: {
      on: '',
      off: '',
    },
  },
  defaultVariants: {
    camera: 'on',
  },
})

/** Placeholder shown inside the camera area while there is no picture. */
export const preCallCameraPlaceholderClass =
  'flex select-none flex-col items-center justify-center gap-2 px-4 text-center text-[length:var(--font-size-sm,0.875rem)] leading-5 text-[color:var(--rfr-pre-call-lobby-preview-fg,hsl(var(--muted-foreground)))]'

/** Icon of that placeholder. */
export const preCallCameraPlaceholderIconClass = 'size-8 shrink-0'

/** A device picker: the `<label>` around its name and its list. */
export const preCallDeviceRowClass = 'flex min-w-0 flex-col gap-1.5'

/** Name above a device picker, and in front of the level. */
export const preCallDeviceLabelClass =
  'text-[length:var(--rfr-pre-call-lobby-label-font-size,var(--font-size-xs,0.75rem))] leading-4 font-medium text-[color:var(--rfr-pre-call-lobby-label-fg,hsl(var(--muted-foreground)))]'

/** Holds the `<select>` and the chevron that lies over its end. */
export const preCallDeviceFieldClass = 'relative flex w-full min-w-0'

/** The <select> element used for device selection. */
export const preCallDeviceSelectClass = `${selectTriggerVariants()} cursor-pointer appearance-none text-ellipsis text-start pe-[calc(var(--rfr-select-padding-x,0.75rem)+1.5rem)] has-[option[value='']:checked]:text-[color:var(--rfr-select-placeholder,hsl(var(--placeholder,var(--muted-foreground))))]`

/** Chevron of a device picker. */
export const preCallDeviceIconClass = `${selectIconClass} absolute end-[var(--rfr-select-padding-x,0.75rem)] top-1/2 -translate-y-1/2`

/** The level and its name. */
export const preCallMicRowClass = 'flex items-center gap-2'

/**
 * Mic level meter container. Renders a row of bars.
 */
export const preCallMicMeterClass = 'flex h-5 items-end gap-[3px]'

/**
 * An individual bar in the mic level meter.
 * The `lit` variant distinguishes active (lit) from inactive bars.
 */
export const preCallMicBarVariants = cva({
  base: 'w-1 rounded-[var(--radius-pill,9999px)] transition-colors motion-reduce:transition-none',
  variants: {
    lit: {
      true: 'bg-[var(--rfr-pre-call-lobby-level-fg,hsl(var(--primary)))]',
      false: 'bg-[var(--rfr-pre-call-lobby-level-bg,hsl(var(--muted-foreground)/0.3))]',
    },
  },
  defaultVariants: {
    lit: 'false',
  },
})

/** Height of each bar of the level, from the first to the last: a steady climb. */
export const preCallMicBarHeights = [
  'h-1.5',
  'h-2',
  'h-2.5',
  'h-3',
  'h-3.5',
  'h-4',
  'h-4.5',
  'h-5',
] as const

/** Row holding the camera-toggle and mic-toggle buttons, and the level at its end. */
export const preCallControlsRowClass = 'flex flex-wrap items-center gap-x-3 gap-y-2'

/** The two toggles. */
export const preCallTogglesClass = 'me-auto flex items-center gap-2'

/**
 * Toggle button for camera or microphone, as the call bar draws it: neutral
 * while the device is on, a warning while it is off.
 */
export const preCallToggleVariants = ({ active = 'false' }: { active?: 'true' | 'false' } = {}): string =>
  callControlButtonVariants({ tone: active === 'true' ? 'default' : 'destructive' })

/** Icon of a toggle. */
export const preCallToggleIconClass = 'size-[var(--rfr-call-controls-icon-size,1.25rem)] shrink-0'

/** Primary "Join" button. */
export const preCallJoinButtonClass = `${buttonVariants({ size: 'lg' })} h-auto min-h-[var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] w-full cursor-pointer whitespace-normal! px-4 py-2 leading-5`
