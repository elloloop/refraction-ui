// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { initCarouselSlides } from '../src/slides-client.js'

const WIDTH = 300

/** A carousel as the server sends it. */
const carousel = (pages: string[], { attributes = '', arrows = true, indicators = true } = {}) => `
  <div data-rfr-carousel-slides="0" data-rfr-carousel-page-label="Page {page}" ${attributes}>
    <div data-rfr-carousel-track tabindex="0" role="group">${pages.map((page) => `<div>${page}</div>`).join('')}</div>
    ${arrows ? '<button hidden data-rfr-carousel-arrow="previous" aria-label="Previous"></button><button hidden data-rfr-carousel-arrow="next" aria-label="Next"></button>' : ''}
    ${indicators ? '<div hidden data-rfr-carousel-indicators><div><button class="dot"><span></span></button></div></div>' : ''}
  </div>`

const root = () => document.querySelector('[data-rfr-carousel-slides]') as HTMLElement
const track = () => document.querySelector('[data-rfr-carousel-track]') as HTMLElement
const button = (name: string) => document.querySelector(`button[aria-label="${name}"]`) as HTMLButtonElement
const current = () => Array.from(document.querySelectorAll('[aria-current=true]')).map((el) => el.getAttribute('aria-label'))
const show = (html: string) => {
  document.body.innerHTML = html
  initCarouselSlides()
}

beforeEach(() => {
  vi.spyOn(Element.prototype, 'clientWidth', 'get').mockReturnValue(WIDTH)
  HTMLElement.prototype.scrollTo = function (this: HTMLElement, { left }: ScrollToOptions) {
    this.scrollLeft = left as number
    this.dispatchEvent(new Event('scroll'))
  } as never
})
afterEach(() => {
  vi.restoreAllMocks()
  delete (HTMLElement.prototype as Partial<HTMLElement>).scrollTo
})

describe('initCarouselSlides', () => {
  it('shows the buttons, and a dot for each page', () => {
    show(carousel(['a', 'b', 'c']))
    expect(Array.from(document.querySelectorAll('button')).map((el) => [el.getAttribute('aria-label'), el.closest('[hidden]')])).toEqual([
      ['Previous', null],
      ['Next', null],
      ['Page 1', null],
      ['Page 2', null],
      ['Page 3', null],
    ])
    expect(document.querySelectorAll('.dot > span')).toHaveLength(3)
    expect(current()).toEqual(['Page 1'])
    expect(track().getAttribute('aria-label')).toBe('Page 1')
    expect([button('Previous'), button('Next')].map((el) => el.getAttribute('aria-disabled'))).toEqual(['true', null])
  })

  it('turns with the buttons and the dots, and says so', () => {
    show(carousel(['a', 'b', 'c']))
    const pages: unknown[] = []
    root().addEventListener('change', (event) => pages.push((event as CustomEvent).detail.page))
    button('Previous').click()
    button('Next').click()
    expect(track().scrollLeft).toBe(WIDTH)
    button('Page 3').click()
    button('Next').click()
    expect(track().scrollLeft).toBe(2 * WIDTH)
    expect(pages).toEqual([1, 2])
    expect(current()).toEqual(['Page 3'])
    expect([button('Previous'), button('Next')].map((el) => el.getAttribute('aria-disabled'))).toEqual([null, 'true'])
  })

  it('starts at the page it is told, without a word', () => {
    document.body.innerHTML = carousel(['a', 'b', 'c']).replace('slides="0"', 'slides="9"')
    const heard = vi.fn()
    root().addEventListener('change', heard)
    initCarouselSlides()
    expect(current()).toEqual(['Page 3'])
    expect(track().scrollLeft).toBe(2 * WIDTH)
    expect(heard).not.toHaveBeenCalled()
  })

  it.each([[[]], [['a']]])('leaves everything away with fewer than two pages', (pages) => {
    show(carousel(pages))
    expect(Array.from(document.querySelectorAll('button')).every((el) => el.closest('[hidden]'))).toBe(true)
  })

  it('does without buttons and dots', () => {
    show(carousel(['a', 'b'], { arrows: false, indicators: false }))
    track().scrollLeft = WIDTH
    track().dispatchEvent(new Event('scroll'))
    expect(track().getAttribute('aria-label')).toBe('Page 2')
  })

  it('moves by itself after the time it is given', () => {
    vi.useFakeTimers()
    try {
      show(carousel(['a', 'b'], { attributes: 'data-rfr-carousel-auto-play="100"' }))
      vi.advanceTimersByTime(100)
      expect(current()).toEqual(['Page 2'])
      show(carousel(['a', 'b'], { attributes: 'data-rfr-carousel-auto-play=""' }))
      vi.advanceTimersByTime(3999)
      expect(current()).toEqual(['Page 1'])
      vi.advanceTimersByTime(1)
      expect(current()).toEqual(['Page 2'])
    } finally {
      vi.useRealTimers()
    }
  })

  it('is set up once, and leaves a carousel inside it alone', () => {
    show(carousel(['a', carousel(['x', 'y', 'z']).replaceAll('Page {', 'Inner {')]))
    initCarouselSlides()
    expect(Array.from(document.querySelectorAll('.dot')).map((el) => el.getAttribute('aria-label')).sort()).toEqual([
      'Inner 1',
      'Inner 2',
      'Inner 3',
      'Page 1',
      'Page 2',
    ])
    button('Inner 2').click()
    expect(current().sort()).toEqual(['Inner 2', 'Page 1'])
  })
})
