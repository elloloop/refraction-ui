// @vitest-environment jsdom
import { describe, it, expect } from 'vitest'
import { connectParts } from '../src/accordion-parts.js'

/** One item as the parts draw it, before the accordion has read them. */
const item = (value: string, content = 'Text', ids = { trigger: '', content: '' }) => `
  <div data-rfr-accordion-item="${encodeURIComponent(value)}" data-state="closed">
    <h3><button data-rfr-accordion-trigger${ids.trigger && `="${ids.trigger}"`} data-state="closed">${value}</button></h3>
    <div data-rfr-accordion-content${ids.content && `="${ids.content}"`} data-state="closed" role="region">${content}</div>
  </div>`

const page = (html: string) => {
  document.body.innerHTML = html
  return {
    items: Array.from(document.querySelectorAll('[data-rfr-accordion-item]')),
    buttons: Array.from(document.querySelectorAll('button')),
    panels: Array.from(document.querySelectorAll<HTMLElement>('[role="region"]')),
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

  it('ties each heading to its own content', () => {
    const { buttons, panels } = page(connectParts(item('a') + item('b'), () => false))
    expect(new Set([...buttons, ...panels].map((el) => el.id)).size).toBe(4)
    buttons.forEach((button, i) => {
      expect(button.getAttribute('aria-controls')).toBe(panels[i].id)
      expect(panels[i].getAttribute('aria-labelledby')).toBe(button.id)
    })
  })

  it("keeps the page's own ids", () => {
    const { buttons, panels } = page(connectParts(item('a', 'Text', { trigger: 'ask', content: 'answer' }), () => false))
    expect([buttons[0].id, buttons[0].getAttribute('aria-controls')]).toEqual(['ask', 'answer'])
    expect([panels[0].id, panels[0].getAttribute('aria-labelledby')]).toEqual(['answer', 'ask'])
  })

  it('leaves the parts of an accordion inside it alone', () => {
    const inner = connectParts(item('same'), () => false)
    const { items, buttons } = page(connectParts(item('same', inner) + item('last'), (value) => value === 'same'))
    expect(items.map((el) => el.getAttribute('data-state'))).toEqual(['open', 'closed', 'closed'])
    expect(buttons.map((el) => el.getAttribute('aria-expanded'))).toEqual(['true', 'false', 'false'])
  })

  it('gives its own headings their level, and no other', () => {
    const heading = (text: string) => `<h3 data-rfr-accordion-heading class="flex"><button>${text}</button></h3>`
    const inner = connectParts(heading('Inner'), () => false, 'h4')
    expect(connectParts(`${heading('Outer')}${inner}<h3>Mine</h3>`, () => false, 'h2')).toBe(
      '<h2 class="flex"><button>Outer</button></h2><h4 class="flex"><button>Inner</button></h4><h3>Mine</h3>',
    )
  })

  it('leaves everything else as it is', () => {
    expect(connectParts('<p>Plain</p>', () => true)).toBe('<p>Plain</p>')
    const loose = '<button data-rfr-accordion-trigger data-state="closed">Loose</button>'
    expect(connectParts(loose, () => true)).toBe(loose)
  })
})
