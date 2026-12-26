// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { Carousel, type CarouselSlidesProps } from '../src/index'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

const WIDTH = 300
let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
  vi.spyOn(Element.prototype, 'clientWidth', 'get').mockReturnValue(WIDTH)
  HTMLElement.prototype.scrollTo = function (this: HTMLElement, { left }: ScrollToOptions) {
    this.scrollLeft = left as number
    this.dispatchEvent(new Event('scroll'))
  } as never
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.restoreAllMocks()
  delete (HTMLElement.prototype as Partial<HTMLElement>).scrollTo
})

const element = (props: Partial<CarouselSlidesProps> = {}, pages = ['One', 'Two', 'Three']) => (
  <Carousel type="slides" aria-label="Tour" {...props}>
    {pages.map((page) => (
      <p key={page}>{page}</p>
    ))}
  </Carousel>
)
const render = (props?: Partial<CarouselSlidesProps>, pages?: string[]) => act(() => root.render(element(props, pages)))

const track = () => container.querySelector<HTMLElement>('[tabindex="0"]') as HTMLElement
const button = (name: string) => container.querySelector<HTMLButtonElement>(`button[aria-label="${name}"]`)
const press = (name: string) => act(() => button(name)!.click())
const current = () => container.querySelector('[aria-current=true]')?.getAttribute('aria-label')

describe('Carousel of slides', () => {
  it('is a carousel of the pages it is given, on the server too', () => {
    const page = document.createElement('div')
    page.innerHTML = renderToString(element({ defaultPage: 1 }))
    const carousel = page.firstElementChild as HTMLElement
    expect(carousel.getAttribute('role')).toBe('group')
    expect(carousel.getAttribute('aria-roledescription')).toBe('carousel')
    expect(carousel.getAttribute('aria-label')).toBe('Tour')
    expect(Array.from(carousel.firstElementChild!.children).map((el) => el.textContent)).toEqual(['One', 'Two', 'Three'])
    expect(carousel.firstElementChild!.getAttribute('aria-label')).toBe('Page 2')
    expect(Array.from(carousel.querySelectorAll('button')).map((el) => el.getAttribute('aria-label'))).toEqual([
      'Previous',
      'Next',
      'Page 1',
      'Page 2',
      'Page 3',
    ])
  })

  it('turns with its buttons, which stay at both ends', () => {
    const onPageChange = vi.fn()
    render({ onPageChange })
    expect(button('Previous')!.getAttribute('aria-disabled')).toBe('true')
    press('Previous')
    expect(onPageChange).not.toHaveBeenCalled()
    press('Next')
    press('Next')
    expect(track().scrollLeft).toBe(2 * WIDTH)
    expect(track().getAttribute('aria-label')).toBe('Page 3')
    expect(button('Previous')!.hasAttribute('aria-disabled')).toBe(false)
    expect(button('Next')!.getAttribute('aria-disabled')).toBe('true')
    expect(button('Next')!.disabled).toBe(false)
    press('Next')
    expect(onPageChange.mock.calls).toEqual([[1], [2]])
  })

  it('turns with its dots, and marks the one that is shown', () => {
    render()
    expect(current()).toBe('Page 1')
    press('Page 3')
    expect(current()).toBe('Page 3')
    expect(track().scrollLeft).toBe(2 * WIDTH)
  })

  it('follows a swipe', () => {
    const onPageChange = vi.fn()
    render({ onPageChange })
    act(() => {
      track().scrollLeft = WIDTH
      track().dispatchEvent(new Event('scroll'))
    })
    expect(current()).toBe('Page 2')
    expect(onPageChange.mock.calls).toEqual([[1]])
  })

  it('starts at a page, and at the last one when there are fewer', () => {
    render({ defaultPage: 9 })
    expect(track().scrollLeft).toBe(2 * WIDTH)
    expect(current()).toBe('Page 3')
  })

  it('moves to the page it is given, without calling back', () => {
    const onPageChange = vi.fn()
    render({ page: 0, onPageChange })
    render({ page: 2, onPageChange })
    expect(track().scrollLeft).toBe(2 * WIDTH)
    expect(current()).toBe('Page 3')
    expect(onPageChange).not.toHaveBeenCalled()
  })

  it('goes without buttons and dots', () => {
    render({ showArrows: false })
    expect([button('Next'), button('Page 1')?.tagName]).toEqual([null, 'BUTTON'])
    render({ showIndicators: false })
    expect([button('Next')?.tagName, button('Page 1')]).toEqual(['BUTTON', null])
  })

  it.each([[[]], [['One']]])('has nothing to turn with fewer than two pages', (pages) => {
    render({}, pages)
    expect(container.querySelector('button')).toBeNull()
  })

  it('uses the words it is given', () => {
    render({ previousLabel: 'Zurück', nextLabel: 'Weiter', pageLabel: (page) => `Seite ${page}` })
    expect(Array.from(container.querySelectorAll('button')).map((el) => el.getAttribute('aria-label'))).toEqual([
      'Zurück',
      'Weiter',
      'Seite 1',
      'Seite 2',
      'Seite 3',
    ])
  })

  it('puts the dots where it is told', () => {
    render({ indicatorAlignment: 'top-end' })
    expect(button('Page 1')!.parentElement!.parentElement!.className).toContain('items-start justify-end')
  })

  it('moves on by itself while nobody is in it', () => {
    vi.useFakeTimers()
    try {
      render({ autoPlay: true, autoPlayInterval: 100 })
      act(() => void vi.advanceTimersByTime(100))
      expect(current()).toBe('Page 2')
      act(() => button('Next')!.focus())
      act(() => void vi.advanceTimersByTime(300))
      expect(current()).toBe('Page 2')
    } finally {
      vi.useRealTimers()
    }
  })
})
