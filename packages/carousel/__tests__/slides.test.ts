// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { CAROUSEL_AUTO_PLAY_INTERVAL, carouselPageLabel, createCarouselSlides, type CarouselSlidesConfig } from '../src/index.js'

const WIDTH = 300

/** A track as a browser would lay it out, which goes where it is told in one step. */
function build(pages: number, config: CarouselSlidesConfig = {}, { arrives = true, rtl = false } = {}) {
  document.body.innerHTML = `<div id="root"><div id="track">${'<div></div>'.repeat(pages)}</div><button>Next</button></div>`
  const track = document.getElementById('track') as HTMLElement
  if (rtl) track.style.direction = 'rtl'
  Object.defineProperty(track, 'clientWidth', { value: WIDTH, configurable: true })
  const scrollTo = vi.fn(({ left }: ScrollToOptions) => {
    if (!arrives) return
    track.scrollLeft = left as number
    track.dispatchEvent(new Event('scroll'))
  })
  track.scrollTo = scrollTo as never
  const onPageChange = vi.fn()
  const api = createCarouselSlides(track, { onPageChange, ...config })
  /** Moves the pages as a finger does. */
  const swipeTo = (left: number) => {
    track.scrollLeft = left
    track.dispatchEvent(new Event('scroll'))
  }
  return { root: document.getElementById('root') as HTMLElement, track, scrollTo, onPageChange, api, swipeTo }
}

function askForStillness(still: boolean) {
  vi.stubGlobal('matchMedia', (query: string) => ({ matches: still && query.includes('reduced-motion: reduce') }))
}

beforeEach(() => {
  vi.useFakeTimers()
  askForStillness(false)
})
afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

describe('the pages of a carousel', () => {
  it('are counted from 1 for a reader', () => {
    expect(carouselPageLabel(1)).toBe('Page 1')
  })

  it('glide to the page that is asked for, and say so once', () => {
    const { api, scrollTo, onPageChange } = build(3)
    api.goTo(2)
    expect(scrollTo).toHaveBeenCalledExactlyOnceWith({ left: 2 * WIDTH, behavior: 'smooth' })
    expect(onPageChange.mock.calls).toEqual([[2]])
  })

  it('do not speak of the pages they pass on the way', () => {
    const { api, swipeTo, onPageChange } = build(4, {}, { arrives: false })
    api.goTo(3)
    swipeTo(WIDTH)
    swipeTo(2 * WIDTH)
    swipeTo(3 * WIDTH)
    expect(onPageChange.mock.calls).toEqual([[3]])
    // There, a reader's own swipe counts again.
    swipeTo(2 * WIDTH)
    expect(onPageChange.mock.calls).toEqual([[3], [2]])
  })

  it.each(['pointerdown', 'wheel', 'scrollend'])('follow a reader who takes them on the way (%s)', (event) => {
    const { api, track, swipeTo, onPageChange } = build(4, {}, { arrives: false })
    api.goTo(3)
    swipeTo(WIDTH)
    track.dispatchEvent(new Event(event))
    expect(onPageChange.mock.calls).toEqual([[3], [1]])
  })

  it('go to the nearest page there is', () => {
    const { api, onPageChange } = build(3)
    api.goTo(9)
    api.goTo(-4)
    expect(onPageChange.mock.calls).toEqual([[2], [0]])
  })

  it('say which page a swipe came to, once more than half of it shows', () => {
    const { swipeTo, onPageChange } = build(3)
    swipeTo(WIDTH * 0.4)
    expect(onPageChange).not.toHaveBeenCalled()
    swipeTo(WIDTH * 0.6)
    swipeTo(WIDTH)
    expect(onPageChange.mock.calls).toEqual([[1]])
  })

  it('are set without a word', () => {
    const { api, scrollTo, onPageChange } = build(3)
    api.setPage(1, { instant: true })
    expect(scrollTo).toHaveBeenLastCalledWith({ left: WIDTH, behavior: 'instant' })
    api.setPage(2)
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 2 * WIDTH, behavior: 'smooth' })
    expect(onPageChange).not.toHaveBeenCalled()
  })

  it('stay still when they are there already', () => {
    const { api, scrollTo, swipeTo, onPageChange } = build(3)
    api.setPage(0)
    expect(scrollTo).not.toHaveBeenCalled()
    swipeTo(WIDTH)
    expect(onPageChange.mock.calls).toEqual([[1]])
  })

  it('run the other way in right-to-left text', () => {
    const { api, scrollTo, swipeTo, onPageChange } = build(3, {}, { rtl: true })
    api.goTo(1)
    expect(scrollTo).toHaveBeenLastCalledWith({ left: -WIDTH, behavior: 'smooth' })
    swipeTo(-2 * WIDTH)
    expect(onPageChange.mock.calls).toEqual([[1], [2]])
  })

  it('jump for someone who asked for less motion', () => {
    askForStillness(true)
    const { api, scrollTo } = build(3)
    api.goTo(1)
    expect(scrollTo).toHaveBeenLastCalledWith({ left: WIDTH, behavior: 'instant' })
  })

  it('are left alone in the end', () => {
    const { api, swipeTo, onPageChange } = build(3, { autoPlay: true })
    api.destroy()
    swipeTo(WIDTH)
    vi.advanceTimersByTime(CAROUSEL_AUTO_PLAY_INTERVAL * 2)
    expect(onPageChange).not.toHaveBeenCalled()
  })
})

describe('a carousel that moves by itself', () => {
  it('goes round', () => {
    const { onPageChange } = build(2, { autoPlay: true })
    vi.advanceTimersByTime(CAROUSEL_AUTO_PLAY_INTERVAL - 1)
    expect(onPageChange).not.toHaveBeenCalled()
    vi.advanceTimersByTime(1)
    vi.advanceTimersByTime(CAROUSEL_AUTO_PLAY_INTERVAL)
    expect(onPageChange.mock.calls).toEqual([[1], [0]])
  })

  it('takes a new time, and stops when told to', () => {
    const { api, onPageChange } = build(3, { autoPlay: true })
    api.setOptions({ autoPlay: true, autoPlayInterval: 100, onPageChange })
    vi.advanceTimersByTime(100)
    expect(onPageChange).toHaveBeenCalledTimes(1)
    api.setOptions({ autoPlay: false, onPageChange })
    vi.advanceTimersByTime(CAROUSEL_AUTO_PLAY_INTERVAL)
    expect(onPageChange).toHaveBeenCalledTimes(1)
  })

  it('does not start again with options that say the same', () => {
    const { api, onPageChange } = build(3, { autoPlay: true, autoPlayInterval: 100 })
    vi.advanceTimersByTime(60)
    api.setOptions({ autoPlay: true, autoPlayInterval: 100, onPageChange })
    vi.advanceTimersByTime(60)
    expect(onPageChange).toHaveBeenCalledTimes(1)
  })

  it('waits while a mouse is over it, and not for a finger', () => {
    const { root, onPageChange } = build(3, { autoPlay: true, autoPlayInterval: 100 })
    const enter = (pointerType: string) => root.dispatchEvent(Object.assign(new Event('pointerenter'), { pointerType }))
    enter('mouse')
    vi.advanceTimersByTime(100)
    expect(onPageChange).not.toHaveBeenCalled()
    root.dispatchEvent(new Event('pointerleave'))
    vi.advanceTimersByTime(100)
    expect(onPageChange).toHaveBeenCalledTimes(1)
    enter('touch')
    vi.advanceTimersByTime(100)
    expect(onPageChange).toHaveBeenCalledTimes(2)
  })

  it('waits while the focus is in it', () => {
    const { root, onPageChange } = build(3, { autoPlay: true, autoPlayInterval: 100 })
    const button = root.querySelector('button') as HTMLButtonElement
    button.focus()
    vi.advanceTimersByTime(100)
    expect(onPageChange).not.toHaveBeenCalled()
    button.blur()
    vi.advanceTimersByTime(100)
    expect(onPageChange).toHaveBeenCalledTimes(1)
  })

  it('stays still for someone who asked for less motion', () => {
    askForStillness(true)
    const { onPageChange } = build(3, { autoPlay: true, autoPlayInterval: 100 })
    vi.advanceTimersByTime(500)
    expect(onPageChange).not.toHaveBeenCalled()
  })
})
