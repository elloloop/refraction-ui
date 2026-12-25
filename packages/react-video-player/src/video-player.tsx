import * as React from 'react'
import {
  createVideoPlayer,
  playerVariants,
  controlsVariants,
  overlayVariants,
  videoPlayerControlClass,
  videoPlayerEmptyClass,
  videoPlayerIcons,
  videoPlayerPlayButtonClass,
  videoPlayerPlayMarkClass,
  type VideoPlayerIcon,
  type VideoPlayerProps as CoreVideoPlayerProps,
} from '@refraction-ui/video-player'
import { cn } from '@refraction-ui/shared'

export interface VideoPlayerProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'src'>,
    CoreVideoPlayerProps {}

/** How long the controls stay over a playing video once the pointer rests. */
const REST_MS = 2500

function Icon({ name, className }: { name: VideoPlayerIcon; className?: string }) {
  const { fill, stroke } = videoPlayerIcons[name]
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      {fill.map((d) => (
        <path key={d} d={d} fill="currentColor" stroke="none" />
      ))}
      {stroke.map((d) => (
        <path key={d} d={d} />
      ))}
    </svg>
  )
}

export const VideoPlayer = React.forwardRef<HTMLDivElement, VideoPlayerProps>(
  function VideoPlayer(
    {
      src,
      poster,
      autoplay = false,
      muted: initialMuted = false,
      controls = true,
      className,
      onPointerMove,
      onPointerLeave,
      ...props
    },
    ref,
  ) {
    const [, setTick] = React.useState(0)
    const rerender = React.useCallback(() => setTick((t) => t + 1), [])
    const videoRef = React.useRef<HTMLVideoElement>(null)

    const apiRef = React.useRef(
      createVideoPlayer({ src, poster, autoplay, muted: initialMuted, controls }),
    )
    const api = apiRef.current

    // Whether the pointer has just moved over the player.
    const [awake, setAwake] = React.useState(false)
    const rest = React.useRef<ReturnType<typeof setTimeout>>(undefined)
    React.useEffect(() => () => clearTimeout(rest.current), [])

    // No src — show placeholder
    if (!src) {
      return (
        <div
          ref={ref}
          className={cn(playerVariants({ empty: 'true' }), 'flex items-center justify-center aspect-video', className)}
          {...api.ariaProps}
          onPointerMove={onPointerMove}
          onPointerLeave={onPointerLeave}
          {...props}
        >
          <div className={videoPlayerEmptyClass}>
            <Icon name="empty" className="size-6" />
            <p>Coming soon</p>
          </div>
        </div>
      )
    }

    const wake = () => {
      setAwake(true)
      clearTimeout(rest.current)
      rest.current = setTimeout(() => setAwake(false), REST_MS)
    }

    const sleep = () => {
      clearTimeout(rest.current)
      setAwake(false)
    }

    const handlePlay = () => {
      api.play()
      rerender()
    }

    const handlePause = () => {
      api.pause()
      rerender()
    }

    const handleTogglePlay = () => {
      api.togglePlay()
      rerender()
      const video = videoRef.current
      if (api.state === 'playing') {
        sleep()
        // A browser may refuse to play, and says so in the promise.
        Promise.resolve(video?.play()).catch(handlePause)
      } else {
        video?.pause()
      }
    }

    const handleToggleMute = () => {
      const muted = api.toggleMute()
      if (videoRef.current) videoRef.current.muted = muted
      rerender()
    }

    const isPlaying = api.state === 'playing'
    const muteLabel = api.controlAriaProps.mute['aria-label']
    const visibility = !isPlaying || awake ? 'visible' : 'hidden'

    return (
      <div
        ref={ref}
        className={cn(playerVariants(), 'aspect-video', className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        onPointerMove={(event) => {
          onPointerMove?.(event)
          if (controls && isPlaying) wake()
        }}
        onPointerLeave={(event) => {
          onPointerLeave?.(event)
          sleep()
        }}
        {...props}
      >
        <video
          ref={videoRef}
          className="h-full w-full"
          src={src}
          poster={poster}
          autoPlay={autoplay}
          muted={initialMuted}
          onPlay={handlePlay}
          onPause={handlePause}
          // While it plays the button is out of the pointer's way.
          onClick={controls ? handleTogglePlay : undefined}
        />

        {/* The play button over the picture */}
        {controls && (
          <div className={overlayVariants({ visibility, shaded: isPlaying ? 'false' : 'true' })}>
            <button
              type="button"
              className={videoPlayerPlayButtonClass}
              onClick={handleTogglePlay}
              {...api.controlAriaProps.playPause}
            >
              <span className={videoPlayerPlayMarkClass}>
                <Icon name={isPlaying ? 'pause' : 'play'} />
              </span>
            </button>
          </div>
        )}

        {/* Bottom controls bar */}
        {controls && (
          <div className={controlsVariants({ visibility })}>
            <button
              type="button"
              className={videoPlayerControlClass}
              onClick={handleToggleMute}
              {...api.controlAriaProps.mute}
            >
              <Icon name={muteLabel === 'Unmute' ? 'muted' : 'sound'} />
            </button>
          </div>
        )}
      </div>
    )
  },
)
