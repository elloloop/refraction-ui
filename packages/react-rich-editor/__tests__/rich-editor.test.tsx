// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, hydrateRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { RichEditor, type RichEditorProps } from '../src/index.js'

describe('RichEditor', () => {
  let container: HTMLElement
  let root: Root | undefined
  const execCommand = vi.fn((_name: string, _shown?: boolean, _value?: string) => true)
  const on = new Set<string>()

  beforeEach(() => {
    ;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true
    execCommand.mockClear()
    on.clear()
    Object.assign(document, { execCommand, queryCommandState: (name: string) => on.has(name) })
    container = document.body.appendChild(document.createElement('div'))
  })

  afterEach(() => {
    act(() => root?.unmount())
    root = undefined
    container.remove()
    Reflect.deleteProperty(document, 'execCommand')
    Reflect.deleteProperty(document, 'queryCommandState')
  })

  const show = (props: RichEditorProps = {}) => {
    root ??= createRoot(container)
    act(() => root!.render(<RichEditor {...props} />))
  }
  const text = () => container.querySelector<HTMLElement>('[role=textbox]')!
  const button = (name: string) =>
    [...container.querySelectorAll('button')].find((each) => (each.getAttribute('aria-label') ?? each.textContent) === name)!
  const address = () => container.querySelector<HTMLInputElement>('input[aria-label="Link address"]')
  const press = (name: string) => act(() => button(name).click())
  /** As a browser does: the element changes, then it tells of it. */
  const type = (html: string) =>
    act(() => {
      text().innerHTML = html
      text().dispatchEvent(new Event('input', { bubbles: true }))
    })
  const select = (node: Node, from: number, to = from) =>
    act(() => {
      document.getSelection()!.setBaseAndExtent(node, from, node, to)
      document.dispatchEvent(new Event('selectionchange'))
    })
  const typeAddress = (value: string) =>
    act(() => {
      Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(address(), value)
      address()!.dispatchEvent(new Event('input', { bubbles: true }))
    })
  const key = (name: string) => {
    const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true })
    act(() => void address()!.dispatchEvent(event))
    return event
  }

  it('is a text box with a name, its words while empty and a toolbar', () => {
    show()
    expect(text().getAttribute('aria-label')).toBe('Rich text')
    expect(text().getAttribute('aria-multiline')).toBe('true')
    expect(text().getAttribute('contenteditable')).toBe('true')
    expect(text().dataset.placeholder).toBe('Start typing...')
    expect(text().hasAttribute('data-empty')).toBe(true)
    expect(container.querySelector('[role=toolbar]')!.getAttribute('aria-label')).toBe('Formatting options')
    expect([...container.querySelectorAll('[role=toolbar] button')].map((each) => each.getAttribute('aria-label'))).toEqual([
      'Bold', 'Italic', 'Strikethrough', 'Code', 'Link', 'Heading', 'Quote', 'Bullet List', 'Numbered List', 'Undo', 'Redo',
    ])
    expect(button('Bold').getAttribute('aria-pressed')).toBe('false')
    expect(button('Undo').hasAttribute('aria-pressed')).toBe(false)
  })

  it('takes a name of its own, or that of another element', () => {
    show({ 'aria-label': 'Note' })
    expect(text().getAttribute('aria-label')).toBe('Note')
    show({ 'aria-labelledby': 'title' })
    expect(text().getAttribute('aria-labelledby')).toBe('title')
    expect(text().hasAttribute('aria-label')).toBe(false)
  })

  it('keeps the text itself from `defaultValue`, and what is typed stays as it is drawn again', () => {
    const onValueChange = vi.fn()
    show({ defaultValue: '<p>Two loaves</p>', onValueChange })
    type('<p>Three loaves</p>')
    expect(onValueChange).toHaveBeenCalledExactlyOnceWith('<p>Three loaves</p>')
    show({ defaultValue: '<p>Two loaves</p>', placeholder: 'Write a note' })
    expect(text().innerHTML).toBe('<p>Three loaves</p>')
  })

  it('follows `value`, and puts it back when a change is not taken over', () => {
    const onValueChange = vi.fn()
    show({ value: '<p>Two loaves</p>', onValueChange })
    show({ value: '<p>Three loaves</p>', onValueChange })
    expect(text().innerHTML).toBe('<p>Three loaves</p>')
    expect(onValueChange).not.toHaveBeenCalled()
    type('<p>Four loaves</p>')
    expect(onValueChange).toHaveBeenCalledExactlyOnceWith('<p>Four loaves</p>')
    expect(text().innerHTML).toBe('<p>Three loaves</p>')
  })

  it('does not touch the text while the page that keeps it follows', () => {
    const Page = () => {
      const [html, setHtml] = React.useState('')
      return <RichEditor value={html} onValueChange={setHtml} />
    }
    root = createRoot(container)
    act(() => root!.render(<Page />))
    type('<p>Two</p>')
    const paragraph = text().firstChild
    type('<p>Two</p><p>loaves</p>')
    expect(text().innerHTML).toBe('<p>Two</p><p>loaves</p>')
    act(() => root!.render(<Page />))
    expect(text().firstChild).not.toBe(paragraph)
    expect(text().children).toHaveLength(2)
  })

  it('counts, and is sent with a form', () => {
    show({ defaultValue: '<p>Two loaves</p>', showCount: true, name: 'note' })
    expect(container.textContent).toContain('10 chars2 words')
    type('<p>One</p>')
    expect(container.textContent).toContain('3 chars1 word')
    expect(container.querySelector<HTMLInputElement>('input[name=note]')!.value).toBe('<p>One</p>')
  })

  it('shows the formats of the text at the caret on its buttons, and runs them', () => {
    show({ defaultValue: '<blockquote>Two loaves</blockquote>' })
    on.add('bold')
    select(text().querySelector('blockquote')!.firstChild!, 2)
    expect(button('Quote').getAttribute('aria-pressed')).toBe('true')
    expect(button('Bold').getAttribute('aria-pressed')).toBe('true')
    expect(button('Heading').getAttribute('aria-pressed')).toBe('false')
    press('Italic')
    expect(execCommand).toHaveBeenLastCalledWith('italic', false, undefined)
    expect(document.activeElement).toBe(text())
  })

  it('keeps the selection in the text while a button is pressed', () => {
    show()
    const event = new MouseEvent('mousedown', { bubbles: true, cancelable: true })
    act(() => void button('Bold').dispatchEvent(event))
    expect(event.defaultPrevented).toBe(true)
  })

  it('links the selected words to the address that is typed below the toolbar', () => {
    const onSubmit = vi.fn((event: React.FormEvent) => event.preventDefault())
    root = createRoot(container)
    act(() => root!.render(<form onSubmit={onSubmit}><RichEditor defaultValue="<p>Two loaves</p>" /></form>))
    select(text().querySelector('p')!.firstChild!, 0, 3)
    expect(button('Link').getAttribute('aria-expanded')).toBe('false')
    press('Link')
    expect(button('Link').getAttribute('aria-expanded')).toBe('true')
    expect(document.activeElement).toBe(address())
    expect(button('Remove')).toBeUndefined()
    typeAddress('example.com')
    expect(key('Enter').defaultPrevented).toBe(true)
    expect(execCommand).toHaveBeenLastCalledWith('createLink', false, 'https://example.com')
    expect(address()).toBeNull()
    expect(document.activeElement).toBe(text())
    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('does not take an address that runs a script', () => {
    show({ defaultValue: '<p>Two loaves</p>' })
    press('Link')
    typeAddress('javascript:alert(1)')
    press('Apply')
    expect(address()!.getAttribute('aria-invalid')).toBe('true')
    expect(document.activeElement).toBe(address())
    expect(execCommand).not.toHaveBeenCalled()
    typeAddress('/a')
    expect(address()!.hasAttribute('aria-invalid')).toBe(false)
  })

  it('shows the address of the link at the caret, and takes the link away', () => {
    show({ defaultValue: '<p><a href="/loaf">loaf</a></p>' })
    select(text().querySelector('a')!.firstChild!, 1)
    press('Link')
    expect(address()!.value).toBe('/loaf')
    press('Remove')
    expect(execCommand).toHaveBeenLastCalledWith('unlink', false, undefined)
    expect(address()).toBeNull()
  })

  it('closes the address with Escape, without the dialog around it hearing of it', () => {
    const heard = vi.fn()
    root = createRoot(container)
    act(() => root!.render(<div onKeyDown={heard}><RichEditor /></div>))
    press('Link')
    key('Escape')
    expect(address()).toBeNull()
    expect(heard).not.toHaveBeenCalled()
    expect(execCommand).not.toHaveBeenCalled()
  })

  it('has no toolbar while it can only be read, and stays a stop for the keyboard', () => {
    show({ defaultValue: '<p>Two loaves</p>', readOnly: true })
    expect(container.querySelector('[role=toolbar]')).toBeNull()
    expect(text().getAttribute('contenteditable')).toBe('false')
    expect(text().getAttribute('aria-readonly')).toBe('true')
    expect(text().tabIndex).toBe(0)
  })

  it('leaves out the toolbar', () => {
    show({ showToolbar: false })
    expect(container.querySelector('[role=toolbar]')).toBeNull()
    expect(text().getAttribute('contenteditable')).toBe('true')
  })

  it('gives its frame the class, the attributes and the ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    root = createRoot(container)
    act(() => root!.render(<RichEditor ref={ref} id="note" className="w-60" data-testid="note" />))
    expect(ref.current).toBe(container.firstChild)
    expect(ref.current!.id).toBe('note')
    expect(ref.current!.dataset.testid).toBe('note')
    expect(ref.current!.classList.contains('w-60')).toBe(true)
  })

  it('has its text on the page of a server, and React finds the same there', async () => {
    const editor = <RichEditor defaultValue="<p>Two loaves</p>" name="note" />
    container.innerHTML = renderToString(editor)
    expect(text().innerHTML).toBe('<p>Two loaves</p>')
    const onRecoverableError = vi.fn()
    await act(async () => {
      root = hydrateRoot(container, editor, { onRecoverableError })
    })
    expect(onRecoverableError).not.toHaveBeenCalled()
    type('<p>Three loaves</p>')
    expect(container.querySelector<HTMLInputElement>('input[name=note]')!.value).toBe('<p>Three loaves</p>')
  })

  it('turns the icons of undo and redo round on a right-to-left page', () => {
    show()
    expect(button('Undo').querySelector('svg')!.getAttribute('class')).toContain('rtl:-scale-x-100')
    expect(button('Redo').querySelector('svg')!.getAttribute('class')).toContain('rtl:-scale-x-100')
  })
})
