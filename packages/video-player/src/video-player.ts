import { formatClockTime, type AccessibilityProps } from '@refraction-ui/shared'

export interface VideoPlayerProps {
  /** Where the video is. Without it the player says that one is to come. */
  src?: string
  /** The picture shown until the video first plays. */
  poster?: string
  /** Starts by itself. Most browsers allow this only when `muted` is set too. */
  autoPlay?: boolean
  /** @deprecated Use `autoPlay`. */
  autoplay?: boolean
  /** Starts without sound. */
  muted?: boolean
  /** Shows the controls. */
  controls?: boolean
  /** The words the player shows and says. */
  labels?: Partial<VideoPlayerLabels>
}

/** The words a video player shows and says. */
export interface VideoPlayerLabels {
  /** The name of the player. */
  player: string
  /** Starts the video. */
  play: string
  /** Stops the video where it is. */
  pause: string
  /** Starts a video again that has ended. */
  replay: string
  /** Turns the sound off. */
  mute: string
  /** Turns the sound on. */
  unmute: string
  /** The name of the slider that moves through the video. */
  position: string
  /** What the slider says, from the time so far and the length, such as `0:12` and `1:40`. */
  time: (position: string, duration: string) => string
  /** Said while the video loads. */
  loading: string
  /** Shown for a video that cannot be loaded. */
  error: string
  /** Shown where there is no video yet. */
  empty: string
}

export const DEFAULT_VIDEO_PLAYER_LABELS: VideoPlayerLabels = {
  player: 'Video player',
  play: 'Play',
  pause: 'Pause',
  replay: 'Replay',
  mute: 'Mute',
  unmute: 'Unmute',
  position: 'Position',
  time: (position, duration) => `${position} of ${duration}`,
  loading: 'Loading',
  error: 'This video cannot be played',
  empty: 'Coming soon',
}

/** The words of a player, with the usual ones where none are given. */
export function resolveVideoPlayerLabels(labels?: Partial<VideoPlayerLabels>): VideoPlayerLabels {
  return { ...DEFAULT_VIDEO_PLAYER_LABELS, ...labels }
}

export type VideoState = 'idle' | 'loading' | 'playing' | 'paused' | 'ended' | 'error'

/** Whether the video plays, or waits for more of itself to go on. */
export function isVideoRunning(state: VideoState): boolean {
  return state === 'playing' || state === 'loading'
}

/** What a press on the play button does next. */
export function getVideoPlayerAction(state: VideoState): 'play' | 'pause' | 'replay' {
  return isVideoRunning(state) ? 'pause' : state === 'ended' ? 'replay' : 'play'
}

/** How long the controls stay over a playing video once nobody touches it. */
export const VIDEO_PLAYER_REST_MS = 3000

/** How far one press of an arrow key goes, in seconds. */
export const VIDEO_PLAYER_SEEK_STEP = 5

export interface VideoPlayerAPI {
  /** Current player state */
  state: VideoState
  /** Whether the sound is off */
  muted: boolean
  /** Transition to playing state */
  play: () => void
  /** Transition to paused state, also from the end after a move back */
  pause: () => void
  /** Wait for more of a video that plays */
  load: () => void
  /** The video has come to its end */
  end: () => void
  /** The video cannot be loaded */
  fail: () => void
  /** Back to the start, for another video */
  reset: () => void
  /** Toggle between playing and paused */
  togglePlay: () => void
  /** Toggle mute state */
  toggleMute: () => boolean
  /** ARIA props for the player region */
  ariaProps: Partial<AccessibilityProps>
  /** ARIA props for control buttons */
  controlAriaProps: {
    playPause: Partial<AccessibilityProps>
    mute: Partial<AccessibilityProps>
  }
  /** Data attributes reflecting current state */
  dataAttributes: Record<string, string>
}

export function createVideoPlayer(props: VideoPlayerProps = {}): VideoPlayerAPI {
  const { muted: initialMuted = false } = props
  const labels = resolveVideoPlayerLabels(props.labels)

  let state: VideoState = 'idle'
  let isMuted = initialMuted

  function play() {
    state = 'playing'
  }

  function pause() {
    if (isVideoRunning(state) || state === 'ended') state = 'paused'
  }

  function load() {
    if (state === 'playing') state = 'loading'
  }

  function end() {
    state = 'ended'
  }

  function fail() {
    state = 'error'
  }

  function reset() {
    state = 'idle'
  }

  function togglePlay() {
    if (isVideoRunning(state)) {
      pause()
    } else {
      play()
    }
  }

  function toggleMute(): boolean {
    isMuted = !isMuted
    return isMuted
  }

  const ariaProps: Partial<AccessibilityProps> = {
    role: 'region',
    'aria-label': labels.player,
  }

  const api: VideoPlayerAPI = {
    get state() {
      return state
    },
    get muted() {
      return isMuted
    },
    play,
    pause,
    load,
    end,
    fail,
    reset,
    togglePlay,
    toggleMute,
    ariaProps,
    get controlAriaProps() {
      return {
        playPause: {
          'aria-label': labels[getVideoPlayerAction(state)],
        },
        mute: {
          'aria-label': isMuted ? labels.unmute : labels.mute,
        },
      }
    },
    get dataAttributes() {
      return {
        'data-state': state,
      }
    },
  }

  return api
}

/** How long a video is, or 0 while nobody knows: before it loads, and for a live one. */
export function knownVideoLength(duration: number): number {
  return Number.isFinite(duration) && duration > 0 ? duration : 0
}

/** The time beside the slider: `0:12 / 1:40`, or the time so far where the length is not known. */
export function getVideoPlayerClock(position: number, duration: number): string {
  const length = knownVideoLength(duration)
  return length ? `${formatClockTime(position)} / ${formatClockTime(length)}` : formatClockTime(position)
}

/** What a screen reader hears for the slider: `0:12 of 1:40`. */
export function getVideoPlayerValueText(
  position: number,
  duration: number,
  time: VideoPlayerLabels['time'] = DEFAULT_VIDEO_PLAYER_LABELS.time,
): string {
  return time(formatClockTime(position), formatClockTime(duration))
}

/**
 * Where an arrow key on the slider goes to, or `null` for a key that is not one.
 * It moves the thumb the way it points, also where the slider runs from right to
 * left. Home, End, Page up and Page down stay with the slider.
 */
export function getVideoPlayerSeekTarget(
  position: number,
  key: string,
  duration: number,
  rtl = false,
): number | null {
  const right = rtl ? -VIDEO_PLAYER_SEEK_STEP : VIDEO_PLAYER_SEEK_STEP
  const steps: Record<string, number | undefined> = {
    ArrowRight: right,
    ArrowLeft: -right,
    ArrowUp: VIDEO_PLAYER_SEEK_STEP,
    ArrowDown: -VIDEO_PLAYER_SEEK_STEP,
  }
  const by = steps[key]
  if (by === undefined) return null
  return Math.min(Math.max(position + by, 0), knownVideoLength(duration))
}
