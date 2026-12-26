// @vitest-environment jsdom
import { describe, it, expect, beforeEach } from 'vitest'
import { initAccordions } from '../src/accordion-client.js'
import { connectParts } from '../src/accordion-parts.js'

const item = (value: string, content = 'Text') => `
  <div data-rfr-accordion-item="${encodeURIComponent(value)}" data-state="closed">
    <h3><button data-rfr-accordion-trigger data-state="closed"><span>${value}</span></button></h3>
    <div data-rfr-accordion-content data-state="closed" data-moved="false" role="region">${content}</div>
  </div>`

/** An accordion as the server sends it. */
const accordion = (attributes: string, items: string, open: string[] = []) =>
  `<div data-rfr-accordion="single" ${attributes}>${connectParts(items, (value) => open.includes(value))}</div>`

const button = (name: string) =>
  Array.from(document.querySelectorAll('button')).find((el) => el.textContent === name)!
const opened = () =>
  Array.from(document.querySelectorAll('button'))
    .filter((el) => el.getAttribute('aria-expanded') === 'true')
    .map((el) => el.textContent)
const shown = () =>
  Array.from(document.querySelectorAll<HTMLElement>('[role="region"]'))
    .filter((el) => !el.hidden && el.dataset.state === 'open')
    .map((el) => document.getElementById(el.getAttribute('aria-labelledby')!)!.textContent)

describe('initAccordions', () => {
  beforeEach(() => {
    document.body.innerHTML = ''
  })

  it('opens one item in place of another, and says so', () => {
    document.body.innerHTML = accordion('', item('a') + item('b "2"'), ['a'])
    initAccordions()
    const values: unknown[] = []
    document.querySelector('[data-rfr-accordion]')!.addEventListener('change', (event) => {
      values.push((event as CustomEvent).detail.value)
    })

    button('b "2"').querySelector('span')!.click()
    expect(opened()).toEqual(['b "2"'])
    expect(shown()).toEqual(['b "2"'])
    // The open one stays open: nothing changes and nothing is said.
    button('b "2"').click()
    expect(opened()).toEqual(['b "2"'])
    expect(values).toEqual(['b "2"'])
  })

  it('closes the open item when it is collapsible', () => {
    document.body.innerHTML = accordion('data-rfr-accordion-collapsible', item('a'), ['a'])
    initAccordions()
    button('a').click()
    expect(opened()).toEqual([])
    expect(shown()).toEqual([])
  })

  it('is set up once, however often the page asks', () => {
    document.body.innerHTML = accordion('data-rfr-accordion-collapsible', item('a'))
    initAccordions()
    initAccordions()
    button('a').click()
    expect(opened()).toEqual(['a'])
  })

  it('keeps several open when it may', () => {
    document.body.innerHTML = accordion('', item('a') + item('b') + item('c'), ['a', 'b']).replace('single', 'multiple')
    initAccordions()
    button('c').click()
    button('a').click()
    expect(opened()).toEqual(['b', 'c'])
  })

  it('moves only the content that opened or closed on the page', () => {
    document.body.innerHTML = accordion('', item('a') + item('b') + item('c'), ['a'])
    initAccordions()
    button('b').click()
    const moved = Array.from(document.querySelectorAll('[role="region"]')).map((el) => el.getAttribute('data-moved'))
    expect(moved).toEqual(['true', 'true', 'false'])
  })

  it("leaves the item alone when the page prevents the click's default", () => {
    document.body.innerHTML = accordion('', item('a'))
    initAccordions()
    button('a').addEventListener('click', (event) => event.preventDefault())
    button('a').click()
    expect(opened()).toEqual([])
  })

  it('works on its own items, not on those of an accordion inside it', () => {
    const inner = accordion('data-rfr-accordion-collapsible', item('inner'))
    document.body.innerHTML = accordion('data-rfr-accordion-collapsible', item('outer', inner), ['outer'])
    initAccordions()
    button('inner').click()
    expect(opened()).toEqual(['outer', 'inner'])
    button('outer').click()
    expect(opened()).toEqual(['inner'])
  })
})
