import * as React from 'react'
import {
  createVideoTile,
  getInitials,
  getVideoTileLabel,
  videoTileDefaultLabels,
  videoTileVariants,
  videoTileMediaVariants,
  videoTileEdgeVariants,
  videoTileNameChipClass,
  videoTileNameClass,
  videoTileScreenShareLabelClass,
  videoTileMicIconClass,
  videoTileSpeakingIconClass,
  videoTileAvatarFallbackClass,
  videoTileAvatarCircleClass,
  videoTileInitialsClass,
  videoTileInitialsSvg,
  videoTileTopStartClass,
  videoTileTopEndClass,
  videoTileMenuClass,
  videoTileBadgeVariants,
  videoTileReactionBadgeClass,
  videoTileIcons,
  type VideoTileIcon,
  type VideoTileMicState,
  type VideoTileData,
  type VideoTileLabels,
} from '@refraction-ui/video-tile'
import { cn } from '@refraction-ui/shared'

export type { VideoTileMicState, VideoTileData, VideoTileLabels }

export interface VideoTileProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'content' | 'color'> {
  /** Participant display name — shown in the name chip and used for initials. */
  name: string
  /** Current microphone state. Defaults to 'on'. */
  micState?: VideoTileMicState
  /** Whether the participant is actively speaking: a success-toned edge and a sound-wave icon. */
  speaking?: boolean
  /** Whether the tile is pinned: a primary edge and a pin badge. */
  pinned?: boolean
  /** Whether the participant has raised their hand: a hand badge at the top start corner. */
  handRaised?: boolean
  /**
   * Whether the tile carries a shared screen. The name chip gains a screen
   * icon and a "Presenting" qualifier, and media is letterboxed instead of
   * cropped.
   */
  screenShare?: boolean
  /** URL of the participant's avatar image, used in the fallback circle. The initials stand in when it fails to load. */
  avatarUrl?: string
  /**
   * Fill the parent instead of keeping a 16:9 aspect ratio — for a spotlight
   * or stage cell whose size the layout sets. Defaults to false.
   */
  fill?: boolean
  /**
   * Media slot — pass a `<video>` element (or any ReactNode) to render as the
   * tile's background media layer. Direct children fill the tile. When
   * omitted, an avatar fallback is shown.
   */
  mediaSlot?: React.ReactNode
  /**
   * Optional emoji/reaction badge rendered at the top end corner of the tile.
   * It is decoration: a screen reader does not hear it.
   */
  reaction?: React.ReactNode
  /**
   * Tile options slot, rendered at the top end corner above the media —
   * typically a menu trigger (pin, maximise, mute for me). A ghost Button or
   * IconButton gets a fill here, to be seen on any picture. Interactive
   * content stays keyboard reachable; the slot adds no behaviour of its own.
   */
  menu?: React.ReactNode
  /** Override the announced and visible indicator text. */
  labels?: Partial<VideoTileLabels>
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

function Icon({ name }: { name: VideoTileIcon }) {
  const { strokeWidth, paths } = videoTileIcons[name]
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {paths.map((d) => (
        <path key={d} d={d} />
      ))}
    </svg>
  )
}

/**
 * VideoTile — a single participant tile for a video meeting grid.
 *
 * Renders a `role="group"` container with a 16:9 aspect ratio (or filling
 * its parent with `fill`).
 * If a `mediaSlot` is provided it fills the tile; otherwise an avatar fallback
 * with initials is centred on a muted background.
 *
 * Overlays:
 * - Name chip (bottom start) with the speaking sound-wave, mic-muted indicator
 *   and the "Presenting" qualifier for a shared screen
 * - Inset edge: success when speaking, primary when pinned
 * - Raised-hand badge (top start)
 * - Reaction, pin badge and the `menu` slot (top end)
 *
 * Logic and styles come from the headless `@refraction-ui/video-tile` core.
 */
export const VideoTile = React.forwardRef<HTMLDivElement, VideoTileProps>(
  function VideoTile(
    {
      name,
      micState = 'on',
      speaking = false,
      pinned = false,
      handRaised = false,
      screenShare = false,
      avatarUrl,
      fill = false,
      mediaSlot,
      reaction,
      menu,
      labels: labelOverrides,
      className,
      ...props
    },
    ref,
  ) {
    const labels = { ...videoTileDefaultLabels, ...labelOverrides }
    const api = createVideoTile({ speaking, pinned, handRaised, screenShare })
    const initials = getInitials(name)
    const picture = usePicture(avatarUrl)
    const isMuted = micState === 'muted'
    const hasTopEnd = reaction != null || pinned || menu != null
    const label = getVideoTileLabel(name, { screenShare }, labels)

    return (
      <div
        ref={ref}
        className={cn(videoTileVariants({ fill: fill ? 'true' : 'false' }), className)}
        aria-label={label}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {/* Media layer */}
        {mediaSlot != null ? (
          <div className={videoTileMediaVariants({ fit: screenShare ? 'contain' : 'cover' })}>
            {mediaSlot}
          </div>
        ) : (
          /* Avatar fallback */
          <div className={videoTileAvatarFallbackClass}>
            {picture.isShown ? (
              <img
                src={avatarUrl}
                alt={name}
                className={videoTileAvatarCircleClass}
                {...picture.props}
              />
            ) : (
              <div className={videoTileAvatarCircleClass} aria-hidden="true">
                <svg viewBox={videoTileInitialsSvg.viewBox} className={videoTileInitialsClass}>
                  <text
                    x={videoTileInitialsSvg.x}
                    y={videoTileInitialsSvg.y}
                    fontSize={videoTileInitialsSvg.fontSize}
                    textAnchor="middle"
                    dominantBaseline="central"
                    fill="currentColor"
                  >
                    {initials}
                  </text>
                </svg>
              </div>
            )}
          </div>
        )}

        {/* Inset state edge — above the media so it is never covered or clipped */}
        <div
          className={videoTileEdgeVariants({ emphasis: api.emphasis })}
          data-emphasis={api.emphasis}
          aria-hidden="true"
        />

        {handRaised && (
          <div className={videoTileTopStartClass}>
            <span
              className={videoTileBadgeVariants({ tone: 'hand' })}
              role="img"
              aria-label={labels.handRaised}
              title={labels.handRaised}
            >
              <Icon name="hand" />
            </span>
          </div>
        )}

        {hasTopEnd && (
          <div className={videoTileTopEndClass}>
            {reaction != null && (
              <div className={videoTileReactionBadgeClass} aria-hidden="true">
                {reaction}
              </div>
            )}
            {pinned && (
              <span
                className={videoTileBadgeVariants({ tone: 'pinned' })}
                role="img"
                aria-label={labels.pinned}
                title={labels.pinned}
              >
                <Icon name="pin" />
              </span>
            )}
            {menu != null && <div className={videoTileMenuClass}>{menu}</div>}
          </div>
        )}

        {/* Name chip (bottom start) */}
        <div className={videoTileNameChipClass}>
          {speaking && (
            <span className={videoTileSpeakingIconClass} role="img" aria-label={labels.speaking}>
              <Icon name="speaking" />
            </span>
          )}
          {screenShare && (
            <span className={videoTileScreenShareLabelClass}>
              <Icon name="screen" />
            </span>
          )}
          <span className={videoTileNameClass} dir="auto">
            {label}
          </span>
          {isMuted && (
            <span className={videoTileMicIconClass} role="img" aria-label={labels.muted}>
              <Icon name="muted" />
            </span>
          )}
        </div>
      </div>
    )
  },
)
