// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import {
  countRichText,
  createRichText,
  richEditorLinkAddress,
  richEditorTools,
  type RichText,
  type RichTextOptions,
} from '../src/rich-text.js'

describe('richEditorTools', () => {
  it('has the formats, the kinds of paragraph and the history in groups of their own', () => {
    expect(richEditorTools.map((group) => group.map(({ label }) => label))).toEqual([
      ['Bold', 'Italic', 'Strikethrough', 'Code', 'Link'],
      ['Heading', 'Quote', 'Bullet List', 'Numbered List'],
      ['Undo', 'Redo'],
    ])
  })

  it('tells the keys under the pointer only', () => {
    expect(richEditorTools[0][0]).toEqual({ action: 'bold', label: 'Bold', title: 'Bold (Ctrl+B)', toggles: true })
    expect(richEditorTools[2][0].toggles).toBe(false)
  })
})

describe('countRichText', () => {
  it.each([
    ['', '0 chars', '0 words'],
    ['a', '1 char', '1 word'],
    ['two  loaves\n', '12 chars', '2 words'],
  ])('%j', (text, chars, words) => {
    expect(countRichText(text)).toEqual({ chars, words })
  })
})

describe('richEditorLinkAddress', () => {
  it.each([
    [' https://example.com ', 'https://example.com'],
    ['example.com', 'https://example.com'],
    ['example.com:8080/a', 'https://example.com:8080/a'],
    ['me@example.com', 'mailto:me@example.com'],
    ['tel:123', 'tel:123'],
    ['/prices', '/prices'],
    ['#top', '#top'],
    ['', ''],
  ])('%j leads to %j', (typed, address) => {
    expect(richEditorLinkAddress(typed)).toBe(address)
  })

  it.each(['javascript:alert(1)', ' JavaScript:alert(1)', 'data:text/html,x', 'file:///etc'])('refuses %j', (typed) => {
    expect(richEditorLinkAddress(typed)).toBeNull()
  })
})

describe('createRichText', () => {
  let content: HTMLElement
  let text: RichText
  const execCommand = vi.fn((_name: string, _shown?: boolean, _value?: string) => true)
  const on = new Set<string>()

  beforeEach(() => {
    execCommand.mockClear()
    on.clear()
    Object.assign(document, { execCommand, queryCommandState: (name: string) => on.has(name) })
    content = document.body.appendChild(document.createElement('div'))
    content.tabIndex = 0
  })

  afterEach(() => {
    text.destroy()
    content.remove()
    Reflect.deleteProperty(document, 'execCommand')
    Reflect.deleteProperty(document, 'queryCommandState')
  })

  const start = (html: string, options: RichTextOptions = {}) => {
    content.innerHTML = html
    text = createRichText(content, () => options)
  }
  const select = (node: Node, from: number, to = from) => {
    document.getSelection()!.setBaseAndExtent(node, from, node, to)
    document.dispatchEvent(new Event('selectionchange'))
  }
  const words = (selector: string) => content.querySelector(selector)!.firstChild!
  const press = (key: string, init: KeyboardEventInit = { ctrlKey: true }) => {
    const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
    content.dispatchEvent(event)
    return event
  }

  it('marks itself empty for the placeholder, and not once there is a list or a picture', () => {
    start('')
    expect(content.hasAttribute('data-empty')).toBe(true)
    text.setContent('<p>Two loaves</p>')
    expect(content.hasAttribute('data-empty')).toBe(false)
    text.setContent('<ul><li></li></ul>')
    expect(content.hasAttribute('data-empty')).toBe(false)
    text.setContent('<p><br></p>')
    expect(content.hasAttribute('data-empty')).toBe(true)
  })

  it('tells of a change as HTML and as text', () => {
    const onChange = vi.fn()
    start('<p>Two <b>loaves</b></p>', { onChange })
    content.dispatchEvent(new Event('input'))
    expect(onChange).toHaveBeenCalledWith({ html: '<p>Two <b>loaves</b></p>', text: 'Two loaves' })
  })

  it('tells which formats the text at the caret has, when that changes', () => {
    const onActive = vi.fn()
    start('<h2>Bread</h2><ol><li><a href="/loaf">loaf</a></li></ol>', { onActive })
    select(words('h2'), 1)
    select(words('h2'), 2)
    expect(onActive.mock.calls).toEqual([[['heading']]])
    on.add('bold')
    select(words('a'), 1)
    expect(onActive).toHaveBeenLastCalledWith(['bold', 'link', 'ordered-list'])
  })

  it('makes a paragraph of a heading, and a heading of a paragraph', () => {
    start('<h2>Bread</h2><p>loaf</p>')
    select(words('h2'), 1)
    text.run('heading')
    expect(execCommand).toHaveBeenLastCalledWith('formatBlock', false, 'p')
    select(words('p'), 1)
    text.run('heading')
    expect(execCommand).toHaveBeenLastCalledWith('formatBlock', false, 'h2')
    text.run('ordered-list')
    expect(execCommand).toHaveBeenLastCalledWith('insertOrderedList', false, undefined)
  })

  it('marks the selected words as code, and takes the mark away again', () => {
    const onChange = vi.fn()
    start('<p>Two loaves</p>', { onChange })
    select(words('p'), 0, 3)
    text.run('code')
    expect(text.getHTML()).toBe('<p><code>Two</code> loaves</p>')
    text.run('code')
    expect(text.getHTML()).toBe('<p>Two loaves</p>')
    expect(onChange).toHaveBeenCalledTimes(2)
  })

  it('links the words that were selected before the address was typed elsewhere', () => {
    start('<p>Two loaves</p>')
    select(words('p'), 0, 3)
    expect(text.startLink()).toBe('')
    document.getSelection()!.removeAllRanges()
    text.endLink('https://example.com')
    expect(document.getSelection()!.toString()).toBe('Two')
    expect(execCommand).toHaveBeenLastCalledWith('createLink', false, 'https://example.com')
  })

  it('writes the address itself where nothing is selected, without letting it be HTML', () => {
    start('<p>Two loaves</p>')
    select(words('p'), 3)
    text.startLink()
    text.endLink('/a"><b>')
    expect(execCommand).toHaveBeenLastCalledWith('insertHTML', false, '<a href="/a&quot;&gt;&lt;b&gt;">/a&quot;&gt;&lt;b&gt;</a>')
  })

  it('changes the whole link the caret is in, or takes it away', () => {
    start('<p>Two <a href="/loaf">loaves</a></p>')
    select(words('a'), 2)
    expect(text.startLink()).toBe('/loaf')
    text.endLink('/bread')
    expect(document.getSelection()!.toString()).toBe('loaves')
    expect(execCommand).toHaveBeenLastCalledWith('createLink', false, '/bread')
    text.startLink()
    text.endLink('')
    expect(execCommand).toHaveBeenLastCalledWith('unlink', false, undefined)
    execCommand.mockClear()
    text.startLink()
    text.endLink()
    expect(execCommand).not.toHaveBeenCalled()
  })

  it('formats what was selected when a button is pressed while an address is typed', () => {
    const elsewhere = document.body.appendChild(document.createElement('input'))
    start('<p>Two loaves</p>')
    select(words('p'), 0, 3)
    text.startLink()
    elsewhere.focus()
    document.getSelection()!.removeAllRanges()
    text.run('bold')
    elsewhere.remove()
    expect(document.getSelection()!.toString()).toBe('Two')
    expect(execCommand).toHaveBeenLastCalledWith('bold', false, undefined)
  })

  it('answers the keys, also with the Command key, and leaves those with Alt alone', () => {
    start('<p>Two loaves</p>')
    expect(press('b').defaultPrevented).toBe(true)
    expect(execCommand).toHaveBeenLastCalledWith('bold', false, undefined)
    press('Z', { metaKey: true, shiftKey: true })
    expect(execCommand).toHaveBeenLastCalledWith('redo', false, undefined)
    execCommand.mockClear()
    expect(press('b', { ctrlKey: true, altKey: true }).defaultPrevented).toBe(false)
    expect(press('p').defaultPrevented).toBe(false)
    expect(execCommand).not.toHaveBeenCalled()
  })

  it('answers no key while it can only be read', () => {
    start('<p>Two loaves</p>', { readOnly: true })
    expect(press('b').defaultPrevented).toBe(false)
    expect(execCommand).not.toHaveBeenCalled()
  })

  it('takes no key that would make the text too long', () => {
    start('<p>Two</p>', { maxLength: 3 })
    const type = () => {
      const event = new InputEvent('beforeinput', { inputType: 'insertText', data: 'x', cancelable: true })
      content.dispatchEvent(event)
      return event.defaultPrevented
    }
    select(words('p'), 3)
    expect(type()).toBe(true)
    // The key would write over what is selected.
    select(words('p'), 0, 3)
    expect(type()).toBe(false)
  })

  it('leaves the caret where it is when the text is replaced', () => {
    start('<p>Two loaves</p>')
    select(words('p'), 5)
    text.setContent('<p>Two <b>loaves</b></p>')
    const { anchorNode, anchorOffset } = document.getSelection()!
    expect([anchorNode, anchorOffset]).toEqual([words('b'), 1])
  })

  it('hears nothing once it is destroyed', () => {
    const onChange = vi.fn()
    start('<p>Two loaves</p>', { onChange })
    text.destroy()
    content.dispatchEvent(new Event('input'))
    press('b')
    expect(onChange).not.toHaveBeenCalled()
    expect(execCommand).not.toHaveBeenCalled()
  })
})
