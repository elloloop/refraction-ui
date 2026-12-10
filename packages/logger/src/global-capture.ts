/** The part of a page global capture listens on: the window, or a test's stand-in. */
export interface CaptureScope {
  addEventListener(type: string, listener: (event: Event) => void): void
  removeEventListener(type: string, listener: (event: Event) => void): void
}

/** Where an uncaught failure came from, as an exception's `source` names it. */
export type CaptureSource = 'window_error' | 'unhandled_rejection'

/**
 * Where a page records the capture listening on it, so that a second capture
 * replaces the first even when it comes from another copy of this module (two
 * bundles on one page).
 */
const ACTIVE = Symbol.for('@refraction-ui/logger:global-capture')

type Marked = CaptureScope & { [ACTIVE]?: () => void }

/** Whether `pattern` matches `text`, from its start whatever flags it has (`g` and `y` remember). */
export function matches(pattern: RegExp, text: string): boolean {
  pattern.lastIndex = 0
  return pattern.test(text)
}

/**
 * Listens on `scope` for every error nothing caught (a `reportError` call is
 * one) and every promise rejection nobody handled, and hands each to `report`
 * with where it came from. An error event whose browser message matches
 * `ignoreMessages` (the browser's note that a resize settled a frame late) and
 * a rejection with no reason are left out; anything else the app never reports
 * is its policy's to leave out. Only one capture listens on a page: starting
 * another stops this one, so no failure is reported twice. Returns what stops it.
 */
export function captureGlobalErrors(
  scope: CaptureScope,
  report: (error: unknown, source: CaptureSource) => void,
  ignoreMessages: readonly RegExp[],
): () => void {
  const page = scope as Marked
  page[ACTIVE]?.()

  const onError = (event: Event): void => {
    const { error, message } = event as Event & { readonly error?: unknown; readonly message?: unknown }
    if (typeof message === 'string' && ignoreMessages.some((pattern) => matches(pattern, message))) return
    report(error ?? message, 'window_error')
  }
  const onRejection = (event: Event): void => {
    const { reason } = event as Event & { readonly reason?: unknown }
    if (reason === undefined || reason === null) return
    report(reason, 'unhandled_rejection')
  }

  scope.addEventListener('error', onError)
  scope.addEventListener('unhandledrejection', onRejection)
  const stop = (): void => {
    scope.removeEventListener('error', onError)
    scope.removeEventListener('unhandledrejection', onRejection)
    if (page[ACTIVE] === stop) delete page[ACTIVE]
  }
  page[ACTIVE] = stop
  return stop
}
