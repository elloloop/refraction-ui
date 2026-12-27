import type { ScreenState } from '@/app/layouts/guides'

/** What a page and the screen it shows in a frame say to each other. */
export type ScreenMessage =
  /** From the screen: it is drawn, in this state. */
  | { screen: 'drawn'; state: ScreenState }
  /** To the screen: show this state. */
  | { screen: 'show'; state: ScreenState }

/** The message in an event, when it is one and comes from the window it is expected from. */
export function messageFrom(event: MessageEvent, source: Window | null | undefined): ScreenMessage | undefined {
  if (!source || event.source !== source || event.origin !== window.location.origin) return undefined
  const data: unknown = event.data
  return typeof data === 'object' && data !== null && 'screen' in data ? (data as ScreenMessage) : undefined
}

export const say = (to: Window, message: ScreenMessage) => to.postMessage(message, window.location.origin)
