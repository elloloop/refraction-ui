import { act } from '@testing-library/react'
import { vi } from 'vitest'
import type { ScreenMessage } from './messages'

/** Gives every element a width, as jsdom lays nothing out. */
export function stubWidth(width: number) {
  vi.stubGlobal(
    'ResizeObserver',
    class {
      constructor(private tell: (entries: { contentRect: { width: number } }[]) => void) {}
      observe() {
        this.tell([{ contentRect: { width } }])
      }
      unobserve() {}
      disconnect() {}
    },
  )
}

/** Sends what the page in a frame, or the page around it, would say. */
export function hear(data: ScreenMessage, source: Window | null, origin = window.location.origin) {
  act(() => {
    window.dispatchEvent(new MessageEvent('message', { data, source, origin }))
  })
}
