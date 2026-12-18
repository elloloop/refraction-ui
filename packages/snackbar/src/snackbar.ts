/** How long a snackbar stays, in milliseconds, when the caller does not say. */
export const SNACKBAR_DEFAULT_DURATION = 6000

/** Why a snackbar closed: its time ran out, its action was taken, or it was dismissed. */
export type SnackbarCloseReason = 'timeout' | 'action' | 'dismiss'

/** What the timer needs from the clock: the browser's by default, a fake one in tests. */
export interface SnackbarClock {
  now: () => number
  setTimeout: (fn: () => void, ms: number) => unknown
  clearTimeout: (handle: unknown) => void
}

const browserClock: SnackbarClock = {
  now: () => Date.now(),
  setTimeout: (fn, ms) => globalThis.setTimeout(fn, ms),
  clearTimeout: (handle) => globalThis.clearTimeout(handle as ReturnType<typeof setTimeout>),
}

export interface SnackbarTimer {
  /** Starts counting down the full duration. */
  start: () => void
  /** Stops the countdown and keeps what is left. */
  pause: () => void
  /** Counts down what was left when it paused. */
  resume: () => void
  /** Stops for good: the timer never fires after this. */
  cancel: () => void
}

/**
 * A countdown that calls `onElapsed` once after `duration` milliseconds of
 * running time. A duration of 0 or less never elapses: a snackbar that stays
 * until it is acted on or dismissed.
 */
export function createSnackbarTimer(duration: number, onElapsed: () => void, clock: SnackbarClock = browserClock): SnackbarTimer {
  let remaining = duration
  let startedAt = 0
  let handle: unknown = null
  let done = duration <= 0

  const stop = () => {
    if (handle !== null) clock.clearTimeout(handle)
    handle = null
  }
  const run = () => {
    if (done || handle !== null) return
    startedAt = clock.now()
    handle = clock.setTimeout(() => {
      handle = null
      done = true
      onElapsed()
    }, remaining)
  }

  return {
    start: () => {
      stop()
      remaining = duration
      run()
    },
    pause: () => {
      if (handle === null) return
      stop()
      remaining = Math.max(0, remaining - (clock.now() - startedAt))
    },
    resume: run,
    cancel: () => {
      stop()
      done = true
    },
  }
}
