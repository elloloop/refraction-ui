// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { VideoPlayer } from '../src/video-player.js'

// React 19 expects this flag when running tests outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

/** What the media element says of itself. jsdom has no media, and no numbers. */
let media: { currentTime: number; duration: number; ended: boolean; paused: boolean }
const restorers: Array<() => void> = []

function stub(key: keyof typeof media) {
  const { prototype } = window.HTMLMediaElement
  const original = Object.getOwnPropertyDescriptor(prototype, key)!
  Object.defineProperty(prototype, key, {
    configurable: true,
    get: () => media[key],
    set: (value) => Object.assign(media, { [key]: value }),
  })
  restorers.push(() => Object.defineProperty(prototype, key, original))
}

beforeEach(() => {
  media = { currentTime: 0, duration: NaN, ended: false, paused: true }
  for (const key of ['currentTime', 'duration', 'ended', 'paused'] as const) stub(key)

  // jsdom's media element methods are unimplemented stubs; replace them with
  // spies so media interactions can be simulated without console noise.
  vi.spyOn(window.HTMLMediaElement.prototype, 'play').mockImplementation(
    () => Promise.resolve(),
  )
  vi.spyOn(window.HTMLMediaElement.prototype, 'pause').mockImplementation(() => {})

  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => {
    root.unmount()
  })
  container.remove()
  vi.restoreAllMocks()
  while (restorers.length) restorers.pop()!()
})

function render(ui: React.ReactElement) {
  act(() => {
    root.render(ui)
  })
}

function click(el: Element) {
  act(() => {
    el.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))
  })
}

function region(): HTMLElement {
  const el = container.querySelector('[role="region"]')
  if (!el) throw new Error('player region not rendered')
  return el as HTMLElement
}

function video(): HTMLVideoElement {
  const el = container.querySelector('video')
  if (!el) throw new Error('video element not rendered')
  return el
}

function button(label: string): HTMLButtonElement | null {
  return container.querySelector(`button[aria-label="${label}"]`)
}

function overlay(): HTMLElement | undefined {
  return Array.from(container.querySelectorAll('div')).find((d) =>
    d.className.includes('inset-0'),
  )
}

function bar(): HTMLElement {
  return button('Mute')!.parentElement!.parentElement!
}

function slider(): HTMLInputElement {
  return container.querySelector('input[type="range"]')!
}

function fireMediaEvent(type: string) {
  act(() => {
    video().dispatchEvent(new Event(type, { bubbles: false }))
  })
}

/** The video has loaded, and stands at `currentTime`. */
function loaded(duration: number, currentTime = 0) {
  Object.assign(media, { duration, currentTime })
  fireMediaEvent('loadedmetadata')
}

function press(el: Element, type: string, pointerType = 'mouse') {
  act(() => {
    el.dispatchEvent(new PointerEvent(type, { bubbles: true, pointerType, relatedTarget: document.body }))
  })
}

function key(name: string, init: KeyboardEventInit = {}): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init })
  act(() => {
    slider().dispatchEvent(event)
  })
  return event
}

function drag(to: number) {
  act(() => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(slider(), String(to))
    slider().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

describe('play/pause toggle', () => {
  it('starts idle with a Play button', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    expect(region().getAttribute('data-state')).toBe('idle')
    expect(button('Play')).not.toBeNull()
    expect(button('Pause')).toBeNull()
  })

  it('clicking Play switches to the playing state with a Pause button', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    expect(region().getAttribute('data-state')).toBe('playing')
    expect(button('Pause')).not.toBeNull()
    expect(button('Play')).toBeNull()
  })

  it('clicking Pause returns to the paused state with a Play button', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    click(button('Pause')!)
    expect(region().getAttribute('data-state')).toBe('paused')
    expect(button('Play')).not.toBeNull()
  })

  it('hides the controls a moment after it starts to play', () => {
    vi.useFakeTimers()
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    expect(overlay()!.className).toContain('opacity-100')
    click(button('Play')!)
    expect(overlay()!.className).toContain('opacity-100')
    act(() => {
      vi.advanceTimersByTime(3000)
    })
    expect(overlay()!.className).toContain('opacity-0')
    expect(overlay()!.className).toContain('pointer-events-none')
    expect(bar().className).toContain('opacity-0')
    vi.useRealTimers()
  })

  it('the play event from the media element drives the playing state', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    fireMediaEvent('play')
    expect(region().getAttribute('data-state')).toBe('playing')
    expect(button('Pause')).not.toBeNull()
  })

  it('the pause event from the media element drives the paused state', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    fireMediaEvent('play')
    fireMediaEvent('pause')
    expect(region().getAttribute('data-state')).toBe('paused')
    expect(button('Play')).not.toBeNull()
  })

  it('a stray pause event while idle does not change the state', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    fireMediaEvent('pause')
    expect(region().getAttribute('data-state')).toBe('idle')
  })
})

describe('the course of a video', () => {
  it('turns a ring while it waits for more, and can be stopped', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    expect(container.querySelector('[role="status"]')).toBeNull()
    click(button('Play')!)
    fireMediaEvent('waiting')
    expect(region().getAttribute('data-state')).toBe('loading')
    expect(container.querySelector('[role="status"]')!.textContent).toBe('Loading')
    expect(button('Pause')).not.toBeNull()
    fireMediaEvent('playing')
    expect(container.querySelector('[role="status"]')).toBeNull()
  })

  it('offers to play again at the end', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    media.ended = true
    fireMediaEvent('pause')
    fireMediaEvent('ended')
    expect(region().getAttribute('data-state')).toBe('ended')
    click(button('Replay')!)
    expect(region().getAttribute('data-state')).toBe('playing')
    expect(window.HTMLMediaElement.prototype.play).toHaveBeenCalledTimes(2)
  })

  it('says it when the video cannot be loaded, in place of the picture and its controls', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    fireMediaEvent('error')
    expect(container.querySelector('[role="alert"]')!.textContent).toBe('This video cannot be played')
    expect(region().getAttribute('data-state')).toBe('error')
    expect(container.querySelector('video, button, input')).toBeNull()
  })

  it('starts over with another video', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100, 50)
    fireMediaEvent('error')
    render(React.createElement(VideoPlayer, { src: 'other.mp4' }))
    expect(region().getAttribute('data-state')).toBe('idle')
    expect(video().getAttribute('src')).toBe('other.mp4')
    expect(container.textContent).toContain('0:00')
    expect(container.textContent).not.toContain('1:40')
  })

  it('takes over a video that started before React did', () => {
    media.paused = false
    render(React.createElement(VideoPlayer, { src: 'video.mp4', autoPlay: true }))
    expect(region().getAttribute('data-state')).toBe('playing')
  })

  it('tells the page each new state, and not the first one', () => {
    const onStateChange = vi.fn()
    render(React.createElement(VideoPlayer, { src: 'video.mp4', onStateChange }))
    expect(onStateChange).not.toHaveBeenCalled()
    click(button('Play')!)
    fireMediaEvent('play')
    fireMediaEvent('waiting')
    fireMediaEvent('playing')
    click(button('Pause')!)
    expect(onStateChange.mock.calls.flat()).toEqual(['playing', 'loading', 'playing', 'paused'])
  })

  it('speaks the words of the page, also once they change', () => {
    const labels = { play: 'Abspielen', pause: 'Anhalten', mute: 'Ton aus', position: 'Stelle', loading: 'Lädt' }
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    render(React.createElement(VideoPlayer, { src: 'video.mp4', labels }))
    expect(button('Ton aus')!.title).toBe('Ton aus')
    expect(slider().getAttribute('aria-label')).toBe('Stelle')
    click(button('Abspielen')!)
    fireMediaEvent('waiting')
    expect(button('Anhalten')).not.toBeNull()
    expect(container.querySelector('[role="status"]')!.textContent).toBe('Lädt')
  })
})

describe('the slider and the time', () => {
  it('waits for the length', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    expect(slider().disabled).toBe(true)
    loaded(100)
    expect(slider().disabled).toBe(false)
    expect(slider().max).toBe('100')
    expect(container.textContent).toContain('0:00 / 1:40')
  })

  it('follows the video', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100)
    media.currentTime = 12
    fireMediaEvent('timeupdate')
    expect(slider().value).toBe('12')
    expect(slider().getAttribute('aria-valuetext')).toBe('0:12 of 1:40')
    expect(container.textContent).toContain('0:12 / 1:40')
  })

  it('moves the video', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100)
    drag(40)
    expect(media.currentTime).toBe(40)
    expect(container.textContent).toContain('0:40 / 1:40')
  })

  it('moves it by five seconds with an arrow key', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100, 50)
    expect(key('ArrowRight').defaultPrevented).toBe(true)
    expect(media.currentTime).toBe(55)
    key('ArrowLeft')
    key('ArrowLeft')
    expect(media.currentTime).toBe(45)
  })

  it('follows the arrow in a page that runs from right to left', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100, 50)
    slider().style.direction = 'rtl'
    key('ArrowRight')
    expect(media.currentTime).toBe(45)
  })

  it('leaves the other keys and the shortcuts of the browser alone', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100, 50)
    expect(key('Home').defaultPrevented).toBe(false)
    expect(key('ArrowLeft', { altKey: true }).defaultPrevented).toBe(false)
    expect(media.currentTime).toBe(50)
  })

  it('leaves the end behind when it is moved back', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100, 100)
    fireMediaEvent('ended')
    key('ArrowLeft')
    expect(region().getAttribute('data-state')).toBe('paused')
  })
})

describe('mute toggle', () => {
  it('starts with a Mute button by default', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    expect(button('Mute')).not.toBeNull()
    expect(button('Unmute')).toBeNull()
  })

  it('clicking Mute switches to Unmute', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Mute')!)
    expect(button('Unmute')).not.toBeNull()
    expect(button('Mute')).toBeNull()
  })

  it('clicking Unmute switches back to Mute', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Mute')!)
    click(button('Unmute')!)
    expect(button('Mute')).not.toBeNull()
  })

  it('starts as Unmute when the muted prop is set', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4', muted: true }))
    expect(button('Unmute')).not.toBeNull()
    expect(video().muted).toBe(true)
  })
})

describe('the media element', () => {
  it('plays and pauses with the button', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    expect(window.HTMLMediaElement.prototype.play).toHaveBeenCalledTimes(1)
    click(button('Pause')!)
    expect(window.HTMLMediaElement.prototype.pause).toHaveBeenCalledTimes(1)
  })

  it('pauses when the picture is pressed while it plays', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    click(video())
    expect(window.HTMLMediaElement.prototype.pause).toHaveBeenCalledTimes(1)
    expect(region().getAttribute('data-state')).toBe('paused')
  })

  it('goes back to paused when the browser refuses to play', async () => {
    vi.mocked(window.HTMLMediaElement.prototype.play).mockRejectedValue(new Error('NotAllowedError'))
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    await act(async () => {
      button('Play')!.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))
    })
    expect(region().getAttribute('data-state')).toBe('paused')
    expect(button('Play')).not.toBeNull()
  })

  it('is muted and unmuted with the button', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Mute')!)
    expect(video().muted).toBe(true)
    click(button('Unmute')!)
    expect(video().muted).toBe(false)
  })
})

describe('controls over a playing video', () => {
  beforeEach(() => vi.useFakeTimers())
  afterEach(() => vi.useRealTimers())

  function pointer(type: 'pointermove' | 'pointerout') {
    act(() => {
      region().dispatchEvent(new MouseEvent(type, { bubbles: true, relatedTarget: document.body }))
    })
  }

  it('come back when the pointer moves, and go again once it rests', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    pointer('pointermove')
    expect(overlay()!.className).toContain('opacity-100')
    act(() => {
      vi.advanceTimersByTime(3000)
    })
    expect(overlay()!.className).toContain('opacity-0')
  })

  it('go when the pointer leaves', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    pointer('pointermove')
    pointer('pointerout')
    expect(overlay()!.className).toContain('opacity-0')
  })

  function rest(ms = 3000) {
    act(() => {
      vi.advanceTimersByTime(ms)
    })
  }

  it('stay under a finger, which leaves after every tap', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    press(region(), 'pointerout', 'touch')
    expect(overlay()!.className).toContain('opacity-100')
  })

  it('come back with the keyboard', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100)
    click(button('Play')!)
    rest()
    key('Tab')
    expect(bar().className).toContain('opacity-100')
  })

  it('come back with the first tap, and the second one pauses', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    click(button('Play')!)
    rest()
    press(video(), 'pointerdown', 'touch')
    click(video())
    expect(region().getAttribute('data-state')).toBe('playing')
    expect(overlay()!.className).toContain('opacity-100')
    press(overlay()!.firstElementChild!, 'pointerdown', 'touch')
    click(overlay()!.firstElementChild!)
    expect(region().getAttribute('data-state')).toBe('paused')
  })

  it('stay while the slider is held', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4' }))
    loaded(100)
    click(button('Play')!)
    press(slider(), 'pointerdown')
    rest(10000)
    press(region(), 'pointerout')
    expect(bar().className).toContain('opacity-100')
    press(slider(), 'pointerup')
    expect(bar().className).toContain('opacity-100')
    rest()
    expect(bar().className).toContain('opacity-0')
  })

  it('leave the page its own pointer handlers', () => {
    const onPointerMove = vi.fn()
    render(React.createElement(VideoPlayer, { src: 'video.mp4', onPointerMove }))
    pointer('pointermove')
    expect(onPointerMove).toHaveBeenCalledTimes(1)
  })
})

describe('controls=false', () => {
  it('leaves a press on the picture to the page', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4', controls: false }))
    click(video())
    expect(window.HTMLMediaElement.prototype.play).not.toHaveBeenCalled()
  })

  it('still turns a ring while the video waits', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4', controls: false }))
    fireMediaEvent('play')
    fireMediaEvent('waiting')
    expect(container.querySelector('[role="status"]')!.textContent).toBe('Loading')
  })

  it('renders no control buttons', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4', controls: false }))
    expect(container.querySelector('button')).toBeNull()
    expect(container.querySelector('video')).not.toBeNull()
  })

  it('still tracks media events when controls are hidden', () => {
    render(React.createElement(VideoPlayer, { src: 'video.mp4', controls: false }))
    fireMediaEvent('play')
    expect(region().getAttribute('data-state')).toBe('playing')
  })
})

describe('placeholder', () => {
  it('renders no video element without src', () => {
    render(React.createElement(VideoPlayer))
    expect(container.querySelector('video')).toBeNull()
    expect(container.textContent).toContain('Coming soon')
    expect(region().getAttribute('aria-label')).toBe('Video player')
  })
})
