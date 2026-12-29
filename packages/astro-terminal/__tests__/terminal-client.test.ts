// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import { initTabStops } from '../src/terminal-client.js'

/** As the server sends it. */
function page(attribute = 'data-rfr-terminal-tabstop'): HTMLElement {
  document.body.innerHTML = `<div tabindex="0" ${attribute}>a</div>`
  return document.body.firstElementChild as HTMLElement
}

afterEach(() => {
  vi.restoreAllMocks()
  document.body.innerHTML = ''
})

describe('initTabStops', () => {
  it('takes the tab stop away while there is nothing to scroll to', () => {
    const element = page()
    initTabStops()
    expect(element.hasAttribute('tabindex')).toBe(false)
  })

  it('keeps it while there is more than it shows', () => {
    vi.spyOn(Element.prototype, 'scrollWidth', 'get').mockReturnValue(500)
    const element = page()
    initTabStops()
    expect(element.getAttribute('tabindex')).toBe('0')
  })

  it('leaves a tabindex of the page as it is', () => {
    const element = page('data-own')
    initTabStops()
    expect(element.getAttribute('tabindex')).toBe('0')
  })

  it('looks again at a page that comes later', () => {
    initTabStops()
    const element = page()
    document.dispatchEvent(new Event('astro:page-load'))
    expect(element.hasAttribute('tabindex')).toBe(false)
  })
})
