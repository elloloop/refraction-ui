// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { keepInVisibleArea } from '../src/visible-area.js'

/** A phone 800 pixels high. */
const WINDOW = 800
const area = Object.assign(new EventTarget(), { height: WINDOW, offsetTop: 0, scale: 1 })

function keyboard(height: number, offsetTop = 0) {
  Object.assign(area, { height: WINDOW - height, offsetTop })
  area.dispatchEvent(new Event('resize'))
}

/** A panel of `height`, laid out as CSS would: from the middle, or on the bottom. */
function panel(height: number, stands: 'middle' | 'bottom') {
  const element = document.body.appendChild(document.createElement('div'))
  const px = (value: string) => Number.parseFloat(value) || 0
  element.getBoundingClientRect = () => {
    const high = Math.min(height, px(element.style.maxHeight) || Infinity)
    const top =
      stands === 'middle'
        ? WINDOW / 2 - high / 2 + px(element.style.marginTop)
        : WINDOW - high - px(element.style.marginBottom)
    return { top, bottom: top + high, height: high } as DOMRect
  }
  return element
}
const edges = (element: HTMLElement) => {
  const { top, bottom } = element.getBoundingClientRect()
  return [top, bottom]
}

beforeEach(() => {
  Object.defineProperty(window, 'visualViewport', { value: area, configurable: true })
  vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(WINDOW)
})

afterEach(() => {
  vi.restoreAllMocks()
  Object.assign(area, { height: WINDOW, offsetTop: 0, scale: 1 })
  Reflect.deleteProperty(window, 'visualViewport')
  document.body.replaceChildren()
})

describe('keepInVisibleArea', () => {
  it('moves a centred panel above the keyboard, and back when it goes', () => {
    const dialog = panel(300, 'middle')
    const release = keepInVisibleArea(dialog)
    expect(dialog.getAttribute('style')).toBeNull()
    keyboard(350)
    expect(edges(dialog)).toEqual([134, 434])
    // The browser moved what is seen to the field that has the focus.
    keyboard(350, 200)
    expect(edges(dialog)).toEqual([250, 550])
    keyboard(0)
    expect(dialog.style.length).toBe(0)
    release()
  })

  it('makes a panel less high when it is higher than what is left, and shows the field in it', () => {
    const dialog = panel(700, 'middle')
    const field = dialog.appendChild(document.createElement('input'))
    field.scrollIntoView = vi.fn()
    const release = keepInVisibleArea(dialog)
    field.focus()
    keyboard(350, 40)
    expect(edges(dialog)).toEqual([56, 474])
    expect(field.scrollIntoView).toHaveBeenCalledWith({ block: 'nearest' })
    release()
    expect(dialog.style.length).toBe(0)
    keyboard(300)
    expect(dialog.style.length).toBe(0)
  })

  it('stands a panel of the bottom edge on the keyboard, without a gap', () => {
    const sheet = panel(200, 'bottom')
    keyboard(350)
    const release = keepInVisibleArea(sheet)
    expect(edges(sheet)).toEqual([250, 450])
    release()
    expect(edges(sheet)).toEqual([600, 800])
  })

  it('measures a panel that slides in again once it has arrived', () => {
    const sheet = panel(200, 'bottom')
    const resting = sheet.getBoundingClientRect
    // It starts below the window.
    sheet.getBoundingClientRect = () => {
      const { top, bottom, height } = resting()
      return { top: top + 200, bottom: bottom + 200, height } as DOMRect
    }
    keyboard(350)
    const release = keepInVisibleArea(sheet)
    sheet.getBoundingClientRect = resting
    expect(edges(sheet)).not.toEqual([250, 450])
    const field = sheet.appendChild(document.createElement('input'))
    field.dispatchEvent(new Event('transitionend', { bubbles: true }))
    expect(edges(sheet)).not.toEqual([250, 450])
    sheet.dispatchEvent(new Event('transitionend', { bubbles: true }))
    expect(edges(sheet)).toEqual([250, 450])
    release()
    expect(sheet.style.length).toBe(0)
  })

  it('does nothing when somebody zooms in, or where the browser cannot tell', () => {
    const dialog = panel(300, 'middle')
    const release = keepInVisibleArea(dialog)
    Object.assign(area, { height: WINDOW / 2, scale: 2, offsetTop: 100 })
    area.dispatchEvent(new Event('scroll'))
    expect(dialog.getAttribute('style')).toBeNull()
    release()
    Reflect.deleteProperty(window, 'visualViewport')
    expect(() => keepInVisibleArea(dialog)()).not.toThrow()
  })
})
