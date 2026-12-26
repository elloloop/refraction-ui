import * as React from 'react'
import {
  AUDIO_ROOM_ICONS,
  createAudioRoom,
  describeOrb,
  getInitials,
  orbColumns,
  audioRoomVariants,
  audioRoomOrbCellVariants,
  speakingOrbVariants,
  speakingOrbImageClass,
  speakingOrbInitialsClass,
  audioRoomNameLabelClass,
  audioRoomMutedBadgeClass,
  audioRoomHandBadgeClass,
  audioRoomBadgeIconClass,
  type AudioParticipant,
} from '@refraction-ui/audio-room'
import { cn } from '@refraction-ui/shared'

export type { AudioParticipant }

function BadgeIcon({ name }: { name: keyof typeof AUDIO_ROOM_ICONS }) {
  return (
    <svg
      className={audioRoomBadgeIconClass}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2.25}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {AUDIO_ROOM_ICONS[name].map((path) => (
        <path key={path} d={path} />
      ))}
    </svg>
  )
}

/** Whether to show the picture at `src`, and what its `<img>` needs to tell that it failed. */
function usePicture(src: string | undefined) {
  const [failed, setFailed] = React.useState<string>()
  const ref = React.useRef<HTMLImageElement>(null)
  React.useEffect(() => {
    // A picture in a page from the server may have failed before anything listened.
    const image = ref.current
    if (image?.complete && image.naturalWidth === 0) setFailed(src)
  }, [src])
  return { isShown: Boolean(src) && failed !== src, props: { ref, onError: () => setFailed(src) } }
}

// ── SpeakingOrb ──────────────────────────────────────────────────────────────

export interface SpeakingOrbProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** Participant display name; used for initials and aria-label. */
  name: string
  /** Optional avatar image URL. Falls back to initials when absent or when it fails to load. */
  avatarUrl?: string
  /** Whether this participant is actively speaking. */
  speaking?: boolean
  /** Whether this participant is muted. */
  muted?: boolean
  /** Whether this participant has raised their hand. */
  handRaised?: boolean
}

/**
 * SpeakingOrb — a circular avatar for one audio-room participant.
 *
 * Renders an avatar image (or initials fallback), an animated speaking ring
 * when `speaking` is true, a mic-muted badge when `muted` is true, and an
 * optional raised-hand badge. It is one image (`role="img"`) whose label is
 * the participant's name followed by those states.
 */
export const SpeakingOrb = React.forwardRef<HTMLDivElement, SpeakingOrbProps>(
  function SpeakingOrb(
    {
      name,
      avatarUrl,
      speaking = false,
      muted = false,
      handRaised = false,
      className,
      ...props
    },
    ref,
  ) {
    const initials = getInitials(name)
    const picture = usePicture(avatarUrl)

    return (
      <div
        ref={ref}
        role="img"
        aria-label={describeOrb({ name, speaking, muted, handRaised })}
        data-speaking={speaking ? 'true' : 'false'}
        data-muted={muted ? 'true' : 'false'}
        data-hand-raised={handRaised ? 'true' : 'false'}
        className={cn(
          speakingOrbVariants({
            speaking: speaking ? 'true' : 'false',
            muted: muted ? 'true' : 'false',
          }),
          className,
        )}
        {...props}
      >
        <span aria-hidden="true" className={speakingOrbInitialsClass}>
          {initials}
        </span>
        {picture.isShown && <img src={avatarUrl} alt="" className={speakingOrbImageClass} {...picture.props} />}

        {muted && (
          <span className={audioRoomMutedBadgeClass} data-slot="muted-badge">
            <BadgeIcon name="muted" />
          </span>
        )}

        {handRaised && (
          <span className={audioRoomHandBadgeClass} data-slot="hand-badge">
            <BadgeIcon name="hand" />
          </span>
        )}
      </div>
    )
  },
)

// ── AudioRoom ─────────────────────────────────────────────────────────────────

export interface AudioRoomProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** List of participants to render as speaking orbs. */
  participants: AudioParticipant[]
}

/**
 * AudioRoom — rows of SpeakingOrbs for an audio-only meeting.
 *
 * `orbColumns(n)` says how many stand in a row at most, so the layout adapts
 * as participants join or leave; where the room is narrow, fewer do.
 */
export const AudioRoom = React.forwardRef<HTMLDivElement, AudioRoomProps>(
  function AudioRoom({ participants, className, style, ...props }, ref) {
    const cols = orbColumns(participants.length)
    const { ariaProps, dataAttributes } = createAudioRoom()

    return (
      <div
        ref={ref}
        className={cn(audioRoomVariants(), className)}
        style={{ '--audio-room-columns': cols, ...style } as React.CSSProperties}
        {...ariaProps}
        {...dataAttributes}
        {...props}
      >
        {participants.map((participant) => (
          <div key={participant.id} className={audioRoomOrbCellVariants()}>
            <SpeakingOrb
              name={participant.name}
              avatarUrl={participant.avatarUrl}
              speaking={participant.speaking}
              muted={participant.muted}
              handRaised={participant.handRaised}
            />
            {/* The orb's label already says the name. */}
            <span aria-hidden="true" className={audioRoomNameLabelClass}>
              {participant.name}
            </span>
          </div>
        ))}
      </div>
    )
  },
)
