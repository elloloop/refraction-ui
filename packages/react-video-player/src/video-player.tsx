import * as React from 'react'
import {
  controlsVariants,
  createVideoPlayer,
  getVideoPlayerAction,
  getVideoPlayerClock,
  getVideoPlayerSeekTarget,
  getVideoPlayerValueText,
  isVideoRunning,
  knownVideoLength,
  overlayVariants,
  playerVariants,
  resolveVideoPlayerLabels,
  VIDEO_PLAYER_REST_MS,
  videoPlayerBarClass,
  videoPlayerControlClass,
  videoPlayerEmptyClass,
  videoPlayerIcons,
  videoPlayerMiddleClass,
  videoPlayerPlayButtonClass,
  videoPlayerPlayMarkClass,
  videoPlayerSliderClass,
  videoPlayerTimeVariants,
  type VideoPlayerIcon,
  type VideoPlayerProps as CoreVideoPlayerProps,
  type VideoState,
} from '@refraction-ui/video-player'
import { Slider } from '@refraction-ui/react-slider'
import { Spinner } from '@refraction-ui/react-spinner'
import { cn } from '@refraction-ui/shared'

export interface VideoPlayerProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'src'>,
    CoreVideoPlayerProps {
  /** How wide the player gets: 384, 672 or 896 pixels, or as wide as its parent. */
  size?: 'sm' | 'md' | 'lg' | 'full'
  /** Called when the video starts, waits, stops, ends or cannot be loaded. */
  onStateChange?: (state: VideoState) => void
}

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

/**
 * One video with a play button over its picture, and a bar below with play,
 * sound, a slider and the time.
 *
 * The controls go while the video plays and nobody touches it. They come back
 * with the pointer, a tap or the keyboard.
 */
export const VideoPlayer = React.forwardRef<HTMLDivElement, VideoPlayerProps>(
  function VideoPlayer(
    {
      src,
      poster,
      autoplay = false,
      autoPlay = autoplay,
      muted: initialMuted = false,
      controls = true,
      size,
      labels,
      onStateChange,
      className,
      onPointerMove,
      onPointerLeave,
      onKeyDown,
      ...props
    },
    ref,
  ) {
    const words = resolveVideoPlayerLabels(labels)
    const videoRef = React.useRef<HTMLVideoElement>(null)
    const [api] = React.useState(() => createVideoPlayer({ muted: initialMuted }))
    const [, redraw] = React.useReducer((count: number) => count + 1, 0)
    const [position, setPosition] = React.useState(0)
    const [duration, setDuration] = React.useState(0)

    // Another video starts from the beginning.
    const [shownSrc, setShownSrc] = React.useState(src)
    if (shownSrc !== src) {
      setShownSrc(src)
      setPosition(0)
      setDuration(0)
      api.reset()
    }

    const { state } = api
    const told = React.useRef(state)
    React.useEffect(() => {
      if (told.current === state) return
      told.current = state
      onStateChange?.(state)
    }, [state, onStateChange])

    // Whether somebody has just touched the player.
    const [awake, setAwake] = React.useState(false)
    const held = React.useRef(false)
    const rest = React.useRef<ReturnType<typeof setTimeout>>(undefined)
    // Whether the tap that is on its way only calls the controls back.
    const calls = React.useRef(false)

    const sleep = React.useCallback(() => {
      clearTimeout(rest.current)
      if (!held.current) setAwake(false)
    }, [])

    const wake = React.useCallback(() => {
      setAwake(true)
      clearTimeout(rest.current)
      rest.current = setTimeout(sleep, VIDEO_PLAYER_REST_MS)
    }, [sleep])

    /** Takes one step, and leaves the controls for a moment when the video starts. */
    const change = React.useCallback(
      (step: () => void) => {
        const before = api.state
        step()
        if (api.state === 'playing' && before !== 'playing') wake()
        redraw()
      },
      [api, wake],
    )

    const follow = React.useCallback((video: HTMLVideoElement) => {
      setPosition(video.currentTime)
      setDuration(knownVideoLength(video.duration))
    }, [])

    React.useEffect(() => {
      // A video may have loaded, started or failed before React listens to it.
      const video = videoRef.current
      if (video) follow(video)
      if (video?.error) change(api.fail)
      else if (video && !video.paused) change(api.play)
      return () => clearTimeout(rest.current)
    }, [api, change, follow])

    const failed = state === 'error'
    if (!src || failed) {
      return (
        <div
          ref={ref}
          className={cn(playerVariants({ size, empty: 'true' }), 'flex items-center justify-center aspect-video', className)}
          {...api.ariaProps}
          aria-label={words.player}
          {...(failed ? api.dataAttributes : undefined)}
          onPointerMove={onPointerMove}
          onPointerLeave={onPointerLeave}
          onKeyDown={onKeyDown}
          {...props}
        >
          <div className={videoPlayerEmptyClass} role={failed ? 'alert' : undefined}>
            <Icon name={failed ? 'error' : 'empty'} className="size-6" />
            <p>{failed ? words.error : words.empty}</p>
          </div>
        </div>
      )
    }

    const isPlaying = state === 'playing'
    const visibility = !isPlaying || awake ? 'visible' : 'hidden'
    const action = getVideoPlayerAction(state)
    const soundLabel = api.muted ? words.unmute : words.mute

    const togglePlay = () => {
      const video = videoRef.current
      change(api.togglePlay)
      if (isVideoRunning(api.state)) {
        // A browser may refuse to play, and says so in the promise.
        Promise.resolve(video?.play()).catch(() => change(api.pause))
      } else {
        video?.pause()
      }
    }

    const seek = (to: number) => {
      if (videoRef.current) videoRef.current.currentTime = to
      setPosition(to)
      if (api.state === 'ended' && to < duration) change(api.pause)
    }

    const hold = (holds: boolean) => {
      held.current = holds
      wake()
    }

    // A press on the picture plays and pauses. A finger has no way to call the
    // controls back but a tap, so its first one does only that.
    const picture = {
      onPointerDown: (event: React.PointerEvent) => {
        calls.current = visibility === 'hidden' && event.pointerType !== 'mouse'
      },
      onClick: () => {
        if (calls.current) wake()
        else togglePlay()
        calls.current = false
      },
    }

    const spinner = (
      <span className={videoPlayerPlayMarkClass}>
        <Spinner label={words.loading} />
      </span>
    )

    return (
      <div
        ref={ref}
        className={cn(playerVariants({ size }), 'aspect-video', className)}
        {...api.ariaProps}
        aria-label={words.player}
        {...api.dataAttributes}
        onPointerMove={(event) => {
          onPointerMove?.(event)
          if (controls && isPlaying) wake()
        }}
        onPointerLeave={(event) => {
          onPointerLeave?.(event)
          // A finger leaves after every tap.
          if (event.pointerType !== 'touch') sleep()
        }}
        onKeyDown={(event) => {
          onKeyDown?.(event)
          if (controls && isPlaying) wake()
        }}
        {...props}
      >
        <video
          ref={videoRef}
          className="h-full w-full"
          src={src}
          poster={poster}
          autoPlay={autoPlay}
          muted={api.muted}
          onPlay={() => change(api.play)}
          onPlaying={() => change(api.play)}
          onWaiting={() => change(api.load)}
          onPause={(event) => {
            // At its end a video pauses first.
            if (!event.currentTarget.ended) change(api.pause)
          }}
          onEnded={() => change(api.end)}
          onError={() => change(api.fail)}
          onTimeUpdate={(event) => follow(event.currentTarget)}
          onLoadedMetadata={(event) => follow(event.currentTarget)}
          onDurationChange={(event) => follow(event.currentTarget)}
          // While it plays the layer over it is out of the pointer's way.
          {...(controls ? picture : undefined)}
        />

        {controls ? (
          <div className={overlayVariants({ visibility, shaded: isPlaying ? 'false' : 'true' })}>
            <div className={videoPlayerPlayButtonClass} {...picture}>
              <div className={videoPlayerMiddleClass}>
                {state === 'loading' ? (
                  spinner
                ) : (
                  <span className={videoPlayerPlayMarkClass}>
                    <Icon name={action} />
                  </span>
                )}
              </div>
            </div>
          </div>
        ) : (
          state === 'loading' && <div className={videoPlayerMiddleClass}>{spinner}</div>
        )}

        {controls && (
          <div className={controlsVariants({ visibility })}>
            <div className={videoPlayerBarClass}>
              <button
                type="button"
                className={videoPlayerControlClass}
                aria-label={words[action]}
                title={words[action]}
                onClick={togglePlay}
              >
                <Icon name={action} />
              </button>
              <button
                type="button"
                className={videoPlayerControlClass}
                aria-label={soundLabel}
                title={soundLabel}
                onClick={() => change(api.toggleMute)}
              >
                <Icon name={api.muted ? 'muted' : 'sound'} />
              </button>
              <div className={videoPlayerSliderClass}>
                <Slider
                  aria-label={words.position}
                  aria-valuetext={getVideoPlayerValueText(position, duration, words.time)}
                  value={position}
                  max={duration || 1}
                  step={0.01}
                  disabled={!duration}
                  onValueChange={seek}
                  onKeyDown={(event) => {
                    if (event.altKey || event.ctrlKey || event.metaKey) return
                    const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
                    const to = getVideoPlayerSeekTarget(position, event.key, duration, rtl)
                    if (to === null) return
                    event.preventDefault()
                    seek(to)
                  }}
                  // The controls stay while the thumb is held.
                  onPointerDown={() => hold(true)}
                  onPointerUp={() => hold(false)}
                  onPointerCancel={() => hold(false)}
                />
              </div>
              <span className={videoPlayerTimeVariants({ hours: duration >= 3600 ? 'true' : 'false' })}>
                {getVideoPlayerClock(position, duration)}
              </span>
            </div>
          </div>
        )}
      </div>
    )
  },
)
