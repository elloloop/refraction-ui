// @vitest-environment jsdom
import { describe, expect, it } from 'vitest'
import { createMarkdownRenderer, sanitizeMarkdownHtml } from '../src/markdown-renderer.js'

function page(html: string): HTMLElement {
  const box = document.createElement('template')
  box.innerHTML = sanitizeMarkdownHtml(html)
  const root = document.createElement('div')
  root.append(box.content)
  return root
}

describe('sanitizeMarkdownHtml, as a browser reads what it leaves', () => {
  it.each([
    '<svg/onload=alert(1)>',
    '<svg/ onload=alert(1)>',
    '<svg//onload="alert(1)">',
    '<img src="x"onerror=alert(1)>',
    "<img src='x'onerror='alert(1)'>",
    '<img/src="x"/onerror=alert(1)>',
    '<img alt="="onerror=alert(1) src=x>',
    '<svg a==" /onload=alert(1) ">',
    '<svg/on/onload=x load=alert(1)>',
    '<svg/ONLOAD\n=\nalert(1)>',
  ])('leaves no event handler in %s', (html) => {
    for (const element of page(html).querySelectorAll('*'))
      expect(element.getAttributeNames().filter((name) => /^on\w/.test(name))).toEqual([])
  })

  it('keeps the words, addresses and titles that only look like a handler', () => {
    const { html } = createMarkdownRenderer({
      content: 'once=1 and/on=2 [a](/x/once=1 "only=2") "online=3" `/on=4` ![on=5](/i.png)',
    })
    const root = page(html)
    const link = root.querySelector('a')!
    expect(link.getAttribute('href')).toBe('/x/once=1')
    expect(link.getAttribute('title')).toBe('only=2')
    expect(root.textContent).toContain('once=1 and/on=2 a "online=3" /on=4')
    expect(root.innerHTML).toContain('on=5')
  })
})
