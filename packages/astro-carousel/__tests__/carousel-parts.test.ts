// @vitest-environment jsdom
import { describe, it, expect } from 'vitest'
import { connectParts } from '../src/carousel-parts.js'

/** One item as the parts draw it, before the carousel has read them. */
const item = (value: string, content = 'Text', id = '') => `
  <div data-rfr-carousel-item="${encodeURIComponent(value)}" data-state="closed">
    <h3><button data-rfr-carousel-trigger data-state="closed">${value}</button></h3>
    <div data-rfr-carousel-content${id && `="${id}"`} data-state="closed">${content}</div>
  </div>`

const page = (html: string) => {
  document.body.innerHTML = html
  return {
    items: Array.from(document.querySelectorAll('[data-rfr-carousel-item]')),
    buttons: Array.from(document.querySelectorAll('button')),
    panels: Array.from(document.querySelectorAll<HTMLElement>('[data-rfr-carousel-content]')),
  }
}

describe('connectParts', () => {
  it('opens the items that are open from the start, and no other', () => {
    const { items, buttons, panels } = page(connectParts(item('a') + item('b & "c"'), (value) => value === 'b & "c"'))
    expect(items.map((el) => el.getAttribute('data-state'))).toEqual(['closed', 'open'])
    expect(buttons.map((el) => el.getAttribute('data-state'))).toEqual(['closed', 'open'])
    expect(buttons.map((el) => el.getAttribute('aria-expanded'))).toEqual(['false', 'true'])
    expect(panels.map((el) => el.getAttribute('data-state'))).toEqual(['closed', 'open'])
    expect(panels.map((el) => el.hidden)).toEqual([true, false])
  })

  it('ties each title to its own panel', () => {
    const { buttons, panels } = page(connectParts(item('a') + item('b'), () => false))
    expect(new Set(panels.map((el) => el.id)).size).toBe(2)
    buttons.forEach((button, i) => {
      expect(button.getAttribute('aria-controls')).toBe(panels[i].id)
    })
  })

  it("keeps the page's own id on a panel", () => {
    const { buttons, panels } = page(connectParts(item('a', 'Text', 'answer'), () => false))
    expect([buttons[0].getAttribute('aria-controls'), panels[0].id]).toEqual(['answer', 'answer'])
  })

  it('leaves the parts of a carousel inside it alone', () => {
    const inner = connectParts(item('same'), () => false)
    const { items, buttons } = page(connectParts(item('same', inner) + item('last'), (value) => value === 'same'))
    expect(items.map((el) => el.getAttribute('data-state'))).toEqual(['open', 'closed', 'closed'])
    expect(buttons.map((el) => el.getAttribute('aria-expanded'))).toEqual(['true', 'false', 'false'])
  })

  it('leaves everything else as it is', () => {
    expect(connectParts('<p>Plain</p>', () => true)).toBe('<p>Plain</p>')
    const loose = '<button data-rfr-carousel-trigger data-state="closed">Loose</button>'
    expect(connectParts(loose, () => true)).toBe(loose)
  })
})
