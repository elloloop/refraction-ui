import { getInitials } from '@refraction-ui/shared'

export type VoicePillSpeaker = 'ai' | 'user' | (string & {})

export type VoicePillPosition =
  | 'inline'
  | 'top-start'
  | 'top-center'
  | 'top-end'
  | 'bottom-start'
  | 'bottom-center'
  | 'bottom-end'
  | 'left-start'
  | 'left-center'
  | 'left-end'
  | 'right-start'
  | 'right-center'
  | 'right-end'

export interface VoicePillProps {
  /** Speaker identity used for labels and data-speaker theming */
  speaker?: VoicePillSpeaker
  /** Primary voice status text */
  label: string
  /** Optional secondary status text */
  sub?: string
  /** Voice activity intensity, clamped from 0 to 1 */
  intensity?: number
  /** Whether voice output/input is muted */
  muted?: boolean
  /** Callback for the optional mute toggle */
  onToggleMute?: () => void
  /** Viewport position, or inline for embedding inside another layout */
  position?: VoicePillPosition
}

export interface VoicePillStyleVars {
  [key: `--${string}`]: string
}

export interface VoicePillAPI {
  /** Display speaker label */
  speaker: string
  /** Normalized key for data-speaker */
  speakerKey: string
  /** Primary label */
  label: string
  /** Secondary label */
  sub?: string
  /** Clamped raw intensity */
  intensity: number
  /** Intensity used for visual animation after muted state is applied */
  visualIntensity: number
  /** Muted state */
  muted: boolean
  /** Viewport position, or inline for embedding inside another layout */
  position: VoicePillPosition
  /** Fallback initials for the speaker avatar */
  initials: string
  /** Invoke the mute callback when provided */
  toggleMute(): void
  /** ARIA props for the live status pill */
  ariaProps: Record<string, string | number | boolean>
  /** ARIA props for the mute toggle */
  toggleMuteAriaProps: Record<string, unknown>
  /** Data attributes reflecting speaker/state */
  dataAttributes: Record<string, string>
  /** CSS custom properties that drive pulse visuals */
  style: VoicePillStyleVars
}

export const DEFAULT_VOICE_PILL_SPEAKER = 'ai'
export const DEFAULT_VOICE_PILL_POSITION: VoicePillPosition = 'bottom-center'

/**
 * Length of one pulse, the same at every intensity: a new length moves an
 * animation that is running to another place, so the rings would jump with
 * every change of a live voice.
 */
const PULSE_DURATION_MS = 1400

function formatNumber(value: number): string {
  return Number(value.toFixed(3)).toString()
}

function getRawSpeaker(speaker?: VoicePillSpeaker): string {
  const value = String(speaker ?? DEFAULT_VOICE_PILL_SPEAKER).trim()
  return value.length > 0 ? value : DEFAULT_VOICE_PILL_SPEAKER
}

export function clampVoicePillIntensity(intensity = 0): number {
  const value = Number(intensity)

  if (!Number.isFinite(value)) {
    return 0
  }

  return Math.min(1, Math.max(0, value))
}

export function getVoicePillSpeakerKey(speaker?: VoicePillSpeaker): string {
  const normalized = getRawSpeaker(speaker)
    .toLowerCase()
    .replace(/[^\p{L}\p{M}\p{N}]+/gu, '-')
    .replace(/^-+|-+$/g, '')

  return normalized.length > 0 ? normalized : DEFAULT_VOICE_PILL_SPEAKER
}

export function getVoicePillSpeakerLabel(speaker?: VoicePillSpeaker): string {
  const raw = getRawSpeaker(speaker)
  const key = getVoicePillSpeakerKey(raw)

  if (key === 'ai') return 'AI'
  if (key === 'user') return 'User'

  return raw
}

export function getVoicePillInitials(speaker?: VoicePillSpeaker): string {
  const key = getVoicePillSpeakerKey(speaker)

  if (key === 'ai') return 'AI'
  if (key === 'user') return 'U'

  // A key such as `guest_host` has two words too.
  return getInitials(getVoicePillSpeakerLabel(speaker).replace(/[_-]+/g, ' ')) || 'V'
}

export function getVoicePillPosition(
  position?: VoicePillPosition,
): VoicePillPosition {
  return position ?? DEFAULT_VOICE_PILL_POSITION
}

export function getVoicePillAriaLabel(props: {
  speaker?: VoicePillSpeaker
  label: string
  sub?: string
  muted?: boolean
}): string {
  const parts = [`${getVoicePillSpeakerLabel(props.speaker)}: ${props.label}`]

  if (props.sub) {
    parts.push(props.sub)
  }

  if (props.muted) {
    parts.push('muted')
  }

  return parts.join(', ')
}

export function getVoicePillPulseStyle(
  intensity?: number,
  muted = false,
): VoicePillStyleVars {
  const clamped = clampVoicePillIntensity(intensity)
  const visualIntensity = muted ? 0 : clamped
  const ringOpacity = visualIntensity === 0 ? 0 : 0.12 + visualIntensity * 0.42
  const ringScale = 1 + visualIntensity * 0.35

  return {
    '--rfr-voice-pill-intensity': formatNumber(clamped),
    '--rfr-voice-pill-visual-intensity': formatNumber(visualIntensity),
    '--rfr-voice-pill-ring-opacity': formatNumber(ringOpacity),
    '--rfr-voice-pill-ring-scale': formatNumber(ringScale),
    '--rfr-voice-pill-pulse-duration': `${PULSE_DURATION_MS}ms`,
    '--rfr-voice-pill-pulse-delay': `-${PULSE_DURATION_MS / 2}ms`,
  }
}

export function createVoicePill(props: VoicePillProps): VoicePillAPI {
  const {
    speaker: speakerProp,
    label,
    sub,
    intensity: intensityProp,
    muted: mutedProp = false,
    onToggleMute,
    position: positionProp,
  } = props

  const speaker = getVoicePillSpeakerLabel(speakerProp)
  const speakerKey = getVoicePillSpeakerKey(speakerProp)
  const intensity = clampVoicePillIntensity(intensityProp)
  const muted = Boolean(mutedProp)
  const visualIntensity = muted ? 0 : intensity
  const position = getVoicePillPosition(positionProp)

  function toggleMute(): void {
    onToggleMute?.()
  }

  const ariaProps: Record<string, string | number | boolean> = {
    role: 'status',
    'aria-live': 'polite',
    'aria-atomic': true,
    'aria-label': getVoicePillAriaLabel({ speaker: speakerProp, label, sub, muted }),
  }

  const toggleMuteAriaProps: Record<string, unknown> = {
    // The name stays: "Unmute voice, pressed" would say the state twice, and
    // the second time the wrong way round.
    'aria-label': 'Mute voice',
    'aria-pressed': muted,
  }

  const dataAttributes: Record<string, string> = {
    'data-speaker': speakerKey,
    'data-muted': String(muted),
    'data-position': position,
    'data-intensity': formatNumber(intensity),
    'data-active': String(visualIntensity > 0),
  }

  return {
    speaker,
    speakerKey,
    label,
    sub,
    intensity,
    visualIntensity,
    muted,
    position,
    initials: getVoicePillInitials(speakerProp),
    toggleMute,
    ariaProps,
    toggleMuteAriaProps,
    dataAttributes,
    style: getVoicePillPulseStyle(intensity, muted),
  }
}
