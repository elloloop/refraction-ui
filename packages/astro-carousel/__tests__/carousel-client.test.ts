// @vitest-environment jsdom
import { describe, it, expect, beforeEach } from 'vitest'
import { initCarousels } from '../src/carousel-client.js'
import { connectParts } from '../src/carousel-parts.js'

const item = (value: string, content = 'Text') => `
  <div data-rfr-carousel-item="${encodeURIComponent(value)}" data-state="closed">
    <h3><button data-rfr-carousel-trigger data-state="closed"><span>${value}</span></button></h3>
    <div data-rfr-carousel-content data-state="closed">${content}</div>
  </div>`

/** A carousel as the server sends it. */
const carousel = (attributes: string, items: string, open: string[] = []) =>
  `<div data-rfr-carousel="single" ${attributes}>${connectParts(items, (value) => open.includes(value))}</div>`

const button = (name: string) =>
  Array.from(document.querySelectorAll('button')).find((el) => el.textContent === name)!
const opened = () =>
  Array.from(document.querySelectorAll('button'))
    .filter((el) => el.getAttribute('aria-expanded') === 'true')
    .map((el) => el.textContent)
const shown = () =>
  Array.from(document.querySelectorAll<HTMLElement>('[data-rfr-carousel-content]'))
    .filter((el) => !el.hidden && el.dataset.state === 'open')
    .map((el) => document.querySelector(`[aria-controls="${el.id}"]`)!.textContent)

describe('initCarousels', () => {
  beforeEach(() => {
    document.body.innerHTML = ''
  })

  it('opens one item in place of another, and says so', () => {
    document.body.innerHTML = carousel('', item('a') + item('b "2"'), ['a'])
    initCarousels()
    const values: unknown[] = []
    document.querySelector('[data-rfr-carousel]')!.addEventListener('change', (event) => {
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
    document.body.innerHTML = carousel('data-rfr-carousel-collapsible', item('a'), ['a'])
    initCarousels()
    button('a').click()
    expect(opened()).toEqual([])
    expect(shown()).toEqual([])
  })

  it('is set up once, however often the page asks', () => {
    document.body.innerHTML = carousel('data-rfr-carousel-collapsible', item('a'))
    initCarousels()
    initCarousels()
    button('a').click()
    expect(opened()).toEqual(['a'])
  })

  it('keeps several open when it may', () => {
    document.body.innerHTML = carousel('', item('a') + item('b') + item('c'), ['a', 'b']).replace('single', 'multiple')
    initCarousels()
    button('c').click()
    button('a').click()
    expect(opened()).toEqual(['b', 'c'])
  })

  it("leaves the item alone when the page prevents the click's default", () => {
    document.body.innerHTML = carousel('', item('a'))
    initCarousels()
    button('a').addEventListener('click', (event) => event.preventDefault())
    button('a').click()
    expect(opened()).toEqual([])
  })

  it('works on its own items, not on those of a carousel inside it', () => {
    const inner = carousel('data-rfr-carousel-collapsible', item('inner'))
    document.body.innerHTML = carousel('data-rfr-carousel-collapsible', item('outer', inner), ['outer'])
    initCarousels()
    button('inner').click()
    expect(opened()).toEqual(['outer', 'inner'])
    button('outer').click()
    expect(opened()).toEqual(['inner'])
  })
})
