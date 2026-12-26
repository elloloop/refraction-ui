/** A participant in an audio-only room. */
export interface AudioParticipant {
  /** Unique participant identifier. */
  id: string
  /** Display name shown below the orb. */
  name: string
  /** Optional avatar image URL. Falls back to initials when absent or when it fails to load. */
  avatarUrl?: string
  /** Whether this participant is currently speaking. */
  speaking?: boolean
  /** Whether this participant's microphone is muted. */
  muted?: boolean
  /** Whether this participant has raised their hand. */
  handRaised?: boolean
}

export interface AudioRoomAPI {
  /** ARIA attributes to spread on the room container element. */
  ariaProps: { role: 'group' }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Derive up to two uppercase initials from a display name.
 *
 * Examples: "Alice" → "A", "Bob Smith" → "BS", "Dr. Jane Doe" → "JD"
 * (words without a letter, of any script, are left out).
 */
export function getInitials(name: string): string {
  const words = name
    .trim()
    .split(/\s+/)
    .filter((w) => /\p{L}/u.test(w))
  if (words.length === 0) return ''
  const ends = words.length === 1 ? words : [words[0], words[words.length - 1]]
  return ends.map((word) => [...word][0]).join('').toUpperCase()
}

/**
 * Determine how many people stand in a row at most.
 *
 * | Count  | Columns |
 * |--------|---------|
 * | 1      | 1       |
 * | 2–4    | 2       |
 * | 5–9    | 3       |
 * | 10+    | 4       |
 */
export function orbColumns(count: number): number {
  if (count <= 1) return 1
  if (count <= 4) return 2
  if (count <= 9) return 3
  return 4
}

/**
 * What an orb is called for assistive technology: the name, then whatever its
 * ring and badges show, because an image has no readable parts of its own.
 */
export function describeOrb({
  name,
  speaking,
  muted,
  handRaised,
}: Pick<AudioParticipant, 'name' | 'speaking' | 'muted' | 'handRaised'>): string {
  return [name, speaking && 'Speaking', muted && 'Muted', handRaised && 'Hand raised']
    .filter(Boolean)
    .join(', ')
}

/** Lines of the badges' icons, on a 24-unit square. */
export const AUDIO_ROOM_ICONS = {
  muted: [
    'm2 2 20 20',
    'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
    'M5 10v2a7 7 0 0 0 12 5',
    'M15 9.34V5a3 3 0 0 0-5.68-1.33',
    'M9 9v3a3 3 0 0 0 5.12 2.12',
    'M12 19v3',
  ],
  hand: [
    'M18 11V6a2 2 0 0 0-4 0',
    'M14 10V4a2 2 0 0 0-4 0v2',
    'M10 10.5V6a2 2 0 0 0-4 0v8',
    'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15',
  ],
} as const

/**
 * Build the framework-agnostic container props for an audio room.
 *
 * Returns `role="group"` plus data attributes that adapters spread onto
 * their outermost container element.
 */
export function createAudioRoom(): AudioRoomAPI {
  return {
    ariaProps: { role: 'group' },
    dataAttributes: {
      'data-component': 'audio-room',
    },
  }
}
