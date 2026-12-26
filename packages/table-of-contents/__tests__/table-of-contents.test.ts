import { describe, it, expect, vi, afterEach } from 'vitest'
import { parseHeadings, observeHeadings } from '../src/index.js'

// The core's parsing logic is DOM-shaped but not DOM-dependent: parseHeadings
// only needs `querySelectorAll` plus `tagName`/`id`/`textContent` per item, so
// minimal fakes cover it without jsdom. observeHeadings reads where things are,
// which jsdom does not know, so a page that can be scrolled is made below.
// The DOM seam: jsdom/happy-dom would let these run against real elements.

function fakeHeading(tagName: string, id: string, text: string | null) {
  return { tagName, id, textContent: text } as unknown as HTMLElement
}

function fakeContainer(headings: HTMLElement[]) {
  const querySelectorAll = vi.fn((_selectors: string) => headings)
  return {
    container: { querySelectorAll } as unknown as HTMLElement,
    querySelectorAll,
  }
}

afterEach(() => {
  vi.unstubAllGlobals()
})

describe('parseHeadings', () => {
  it('parses heading level from the tag name', () => {
    const { container } = fakeContainer([
      fakeHeading('H2', 'a', 'Alpha'),
      fakeHeading('H3', 'b', 'Beta'),
      fakeHeading('H4', 'c', 'Gamma'),
    ])
    const items = parseHeadings(container)
    expect(items.map((i) => i.level)).toEqual([2, 3, 4])
  })

  it('keeps explicit ids and text content', () => {
    const { container } = fakeContainer([fakeHeading('H2', 'intro', 'Introduction')])
    expect(parseHeadings(container)).toEqual([{ id: 'intro', text: 'Introduction', level: 2 }])
  })

  it('derives a slug id from the text when the heading has no id', () => {
    const { container } = fakeContainer([fakeHeading('H2', '', 'Getting Started Guide')])
    const items = parseHeadings(container)
    expect(items).toEqual([{ id: 'getting-started-guide', text: 'Getting Started Guide', level: 2 }])
  })

  it('drops headings that would get an empty id', () => {
    const { container } = fakeContainer([
      fakeHeading('H2', '', ''),
      fakeHeading('H3', '', null),
      fakeHeading('H2', 'kept', 'Kept'),
    ])
    const items = parseHeadings(container)
    expect(items).toHaveLength(1)
    expect(items[0].id).toBe('kept')
  })

  it('returns an empty list when the container has no matching headings', () => {
    const { container } = fakeContainer([])
    expect(parseHeadings(container)).toEqual([])
  })

  it('passes the selectors through to the container', () => {
    const { container, querySelectorAll } = fakeContainer([])
    parseHeadings(container, 'h1, h2')
    expect(querySelectorAll).toHaveBeenCalledWith('h1, h2')
  })

  it('defaults to h2, h3, h4 selectors', () => {
    const { container, querySelectorAll } = fakeContainer([])
    parseHeadings(container)
    expect(querySelectorAll).toHaveBeenCalledWith('h2, h3, h4')
  })
})

describe('observeHeadings', () => {
  /** A window of 1000 by default, over a page with headings at these places. The line is a fifth down it. */
  function stubPage(places: Record<string, number>, { height = 1000, pageHeight = 5000 } = {}) {
    const listeners = new Map<string, (event: { target: unknown }) => void>()
    const frames = new Map<number, () => void>()
    const page = { clientHeight: height, scrollHeight: pageHeight, scrollTop: 0, parentElement: null, contains: () => true }
    const heading = (id: string) => ({ id, parentElement: page, getBoundingClientRect: () => ({ top: places[id] - page.scrollTop }) })
    const elements = Object.fromEntries(Object.keys(places).map((id) => [id, heading(id)]))
    let asked = 0
    vi.stubGlobal('document', { documentElement: page, getElementById: (id: string) => elements[id] ?? null })
    vi.stubGlobal('getComputedStyle', () => ({ overflowY: 'visible' }))
    vi.stubGlobal('window', {
      addEventListener: (type: string, listener: (event: { target: unknown }) => void) => listeners.set(type, listener),
      removeEventListener: (type: string, listener: (event: { target: unknown }) => void) => listeners.get(type) === listener && listeners.delete(type),
    })
    vi.stubGlobal('requestAnimationFrame', (draw: () => void) => {
      frames.set(++asked, draw)
      return asked
    })
    vi.stubGlobal('cancelAnimationFrame', (frame: number) => frames.delete(frame))
    const tell = (type: string, target: unknown = page) => {
      listeners.get(type)?.({ target })
      const due = [...frames.values()]
      frames.clear()
      due.forEach((draw) => draw())
    }
    return {
      page,
      elements,
      listeners,
      frames,
      tell,
      scrollTo: (top: number) => {
        page.scrollTop = top
        tell('scroll')
      },
    }
  }

  const places = { a: 100, b: 1500, c: 3000, d: 4800 }
  const ids = Object.keys(places)

  it('names the section that is read when it starts in the middle of the page', () => {
    const { page } = stubPage(places)
    page.scrollTop = 2000
    const onActive = vi.fn()
    observeHeadings(ids, onActive)
    expect(onActive.mock.calls).toEqual([['b']])
  })

  it('follows the page down and back up, and tells a section once', () => {
    const { scrollTo } = stubPage(places)
    const seen: string[] = []
    observeHeadings(ids, (id) => seen.push(id))
    // The heading of b comes to the line at 1300.
    for (const top of [1299, 1300, 1400, 2900, 2700, 1200, 0]) scrollTo(top)
    expect(seen).toEqual(['a', 'b', 'c', 'b', 'a'])
  })

  it('names the last section at the end, though its heading never gets to the line', () => {
    const { scrollTo } = stubPage(places)
    const seen: string[] = []
    observeHeadings(ids, (id) => seen.push(id))
    scrollTo(3998)
    scrollTo(4000)
    expect(seen).toEqual(['a', 'c', 'd'])
  })

  it('says nothing before the first heading, and stays on the first one above it', () => {
    const { scrollTo } = stubPage({ a: 900, b: 1500 })
    const onActive = vi.fn()
    observeHeadings(['a', 'b'], onActive)
    expect(onActive).not.toHaveBeenCalled()
    scrollTo(1400)
    scrollTo(0)
    expect(onActive.mock.calls).toEqual([['b'], ['a']])
  })

  it('does not take a page that does not scroll for one at its end', () => {
    stubPage({ a: 50, b: 600 }, { pageHeight: 1000 })
    const onActive = vi.fn()
    observeHeadings(['a', 'b'], onActive)
    expect(onActive.mock.calls).toEqual([['a']])
  })

  it('skips ids with no matching element', () => {
    const { scrollTo } = stubPage(places)
    const onActive = vi.fn()
    observeHeadings(['a', 'missing'], onActive)
    scrollTo(4000)
    expect(onActive.mock.calls).toEqual([['a']])
    observeHeadings(['missing'], onActive)
    expect(onActive).toHaveBeenCalledTimes(1)
  })

  it('measures in the box the headings scroll in, or in the one it is given', () => {
    const { page, elements, scrollTo } = stubPage(places)
    const box = {
      clientHeight: 300,
      scrollHeight: 5000,
      scrollTop: 0,
      parentElement: page,
      getBoundingClientRect: () => ({ top: 1250 }),
    }
    // Below the line of the window, and above that of the box, at 1310.
    elements.e = { id: 'e', parentElement: box as never, getBoundingClientRect: () => ({ top: 1300 }) }
    vi.stubGlobal('getComputedStyle', (el: unknown) => ({ overflowY: el === box ? 'auto' : 'visible' }))
    const inBox = vi.fn()
    observeHeadings(['e'], inBox)
    expect(inBox).toHaveBeenCalledWith('e')
    const given = vi.fn()
    observeHeadings(['b'], given, { root: box as unknown as Element })
    expect(given).not.toHaveBeenCalled()
    scrollTo(200)
    expect(given).toHaveBeenCalledWith('b')
  })

  it('does not measure when a box without the headings scrolls, such as a side bar', () => {
    const { page, frames, listeners, tell } = stubPage(places)
    const seen: string[] = []
    observeHeadings(Object.keys(places), (id) => seen.push(id))
    seen.length = 0
    page.scrollTop = 1400
    listeners.get('scroll')!({ target: { contains: () => false } })
    expect(frames.size).toBe(0)
    expect(seen).toEqual([])
    tell('scroll')
    expect(seen).toHaveLength(1)
  })

  it('moves the line with the bottom of rootMargin', () => {
    stubPage(places)
    const onActive = vi.fn()
    observeHeadings(ids, onActive, { rootMargin: '0px 0px 600px' })
    expect(onActive).toHaveBeenCalledWith('b')
  })

  it('measures again when the window changes, once a frame, and stops when told to', () => {
    const { page, listeners, frames, tell } = stubPage(places)
    const onActive = vi.fn()
    const stop = observeHeadings(ids, onActive)
    page.clientHeight = 8000
    tell('resize')
    // A window that tall shows b above its line too.
    expect(onActive).toHaveBeenLastCalledWith('b')
    listeners.get('scroll')!({ target: page })
    listeners.get('scroll')!({ target: page })
    expect(frames.size).toBe(1)
    stop()
    expect(frames.size).toBe(0)
    expect(listeners.size).toBe(0)
  })
})
