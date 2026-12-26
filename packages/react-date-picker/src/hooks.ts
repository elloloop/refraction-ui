import * as React from 'react'
import { DATE_PICKER_DEFAULT_LOCALE } from '@refraction-ui/date-picker'

export function useMergedRef<T>(own: React.MutableRefObject<T | null>, forwarded: React.ForwardedRef<T>) {
  return React.useCallback(
    (node: T | null) => {
      own.current = node
      if (typeof forwarded === 'function') forwarded(node)
      else if (forwarded) forwarded.current = node
    },
    [own, forwarded],
  )
}

/** Calls the newest `onReset` when the form of a field is reset. */
export function useFormReset(fieldRef: React.RefObject<HTMLInputElement | null>, onReset: () => void) {
  const latest = React.useRef(onReset)
  React.useEffect(() => {
    latest.current = onReset
  })
  React.useEffect(() => {
    const handleReset = (event: Event) => {
      if (event.target === fieldRef.current?.form) latest.current()
    }
    // A field can move to another form.
    document.addEventListener('reset', handleReset)
    return () => document.removeEventListener('reset', handleReset)
  }, [fieldRef])
}

/** The language of the browser never changes during a session, so there is nothing to subscribe to. */
const subscribeToNothing = () => () => {}
const browserLocale = () => new Intl.DateTimeFormat().resolvedOptions().locale
const serverLocale = () => DATE_PICKER_DEFAULT_LOCALE

/** The given locale, or the browser's right after hydration: the server cannot know it. */
export function useLocale(locale?: string): string {
  const own = React.useSyncExternalStore(subscribeToNothing, browserLocale, serverLocale)
  return locale ?? own
}

/** Runs `effect` before the browser paints. Layout can only be read in a browser; on the server it does nothing. */
export const useIsomorphicLayoutEffect = typeof window === 'undefined' ? React.useEffect : React.useLayoutEffect
