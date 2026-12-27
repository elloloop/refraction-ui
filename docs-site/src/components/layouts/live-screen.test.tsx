import { act, render } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { LiveScreen } from './live-screen'
import { hear, stubWidth } from './testing'

/** The observers of each element, by how far around the window they look. */
let watching: { margin: string; element?: Element; tell: (inside: boolean) => void }[] = []

const come = (root: Element, inside: boolean, margin: string) =>
  act(() => watching.filter((one) => one.margin === margin && root.contains(one.element!)).forEach((one) => one.tell(inside)))
const near = (root: Element) => come(root, true, '250px 0px')
const far = (root: Element) => come(root, false, '1400px 0px')

beforeEach(() => {
  watching = []
  stubWidth(640)
  vi.stubGlobal(
    'IntersectionObserver',
    class {
      private entry
      constructor(tell: (entries: { isIntersecting: boolean }[]) => void, { rootMargin }: { rootMargin: string }) {
        this.entry = { margin: rootMargin, tell: (inside: boolean) => tell([{ isIntersecting: inside }]) } as (typeof watching)[number]
      }
      observe(element: Element) {
        this.entry.element = element
        watching.push(this.entry)
      }
      disconnect() {
        watching = watching.filter((one) => one !== this.entry)
      }
    },
  )
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

const frames = (root: Element) => root.querySelectorAll('iframe')

describe('LiveScreen', () => {
  it('loads when it comes near, small and out of reach, and is let go far away', () => {
    const { container } = render(<LiveScreen id="board" />)
    expect(frames(container)).toHaveLength(0)

    near(container)
    const [frame] = frames(container)
    expect(frame).toHaveAttribute('src', '/layouts/board/view/')
    expect(frame).toHaveStyle({ width: '1280px', transform: 'scale(0.5)' })
    expect(frame.closest('[inert]')).toHaveAttribute('aria-hidden', 'true')
    expect(frame).toHaveAttribute('data-live', 'false')

    hear({ screen: 'drawn', state: 'ready' }, frame.contentWindow)
    expect(frame).toHaveAttribute('data-live', 'true')

    far(container)
    expect(frames(container)).toHaveLength(0)
  })

  it('loads two at a time, and goes on when one is drawn, leaves, or does not answer', () => {
    vi.useFakeTimers()
    const all = Array.from({ length: 5 }, () => render(<LiveScreen id="board" />))
    all.forEach(({ container }) => near(container))
    const loaded = () => all.map(({ container }) => frames(container).length)
    expect(loaded()).toEqual([1, 1, 0, 0, 0])

    hear({ screen: 'drawn', state: 'ready' }, frames(all[0].container)[0].contentWindow)
    expect(loaded()).toEqual([1, 1, 1, 0, 0])

    far(all[1].container)
    expect(loaded()).toEqual([1, 0, 1, 1, 0])

    act(() => vi.advanceTimersByTime(8000))
    expect(loaded()).toEqual([1, 0, 1, 1, 1])
    all.forEach(({ unmount }) => unmount())
  })
})
