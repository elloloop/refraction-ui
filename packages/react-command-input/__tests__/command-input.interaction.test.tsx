// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { CommandInput, type CommandInputProps } from '../src/command-input.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let host: HTMLDivElement
let root: Root

beforeEach(() => {
  host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  document.body.replaceChildren()
})

const field = () => host.querySelector<HTMLElement>('[role="textbox"]')!
const popover = () => host.querySelector('[data-testid="popover"]')?.textContent ?? null

/** Puts `text` in the field with the caret after `caret` characters, as typing would. */
function type(text: string, caret = text.length) {
  act(() => {
    field().textContent = text
    if (field().firstChild) document.getSelection()!.collapse(field().firstChild, caret)
    field().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

function moveCaret(caret: number) {
  act(() => {
    document.getSelection()!.collapse(field().firstChild, caret)
    document.dispatchEvent(new Event('selectionchange'))
  })
}

function key(name: string, init?: KeyboardEventInit) {
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init })
  act(() => {
    field().dispatchEvent(event)
  })
  return event
}

function Mentions(props: Partial<CommandInputProps>) {
  const [value, setValue] = React.useState('')
  return (
    <CommandInput
      value={value}
      triggers={[{ char: '@' }]}
      renderPopover={({ isOpen, trigger, search, close }) =>
        isOpen ? (
          <button
            data-testid="popover"
            onClick={() => {
              setValue('hello @ada ')
              close()
            }}
          >
            {trigger}
            {search}
          </button>
        ) : null
      }
      {...props}
      onChange={(next) => {
        setValue(next)
        props.onChange?.(next)
      }}
    />
  )
}

const render = (props: Partial<CommandInputProps> = {}) => act(() => root.render(<Mentions {...props} />))

describe('CommandInput while typing', () => {
  it('reports a line break, without the one a browser adds for its caret', () => {
    const onChange = vi.fn()
    render({ onChange })
    type('ab\n\n', 3)
    expect(onChange).toHaveBeenLastCalledWith('ab\n')
    expect(field().textContent).toBe('ab\n\n')
    type('ab\nc')
    expect(onChange).toHaveBeenLastCalledWith('ab\nc')
  })

  it('opens for the word at the caret and follows it', () => {
    const onChange = vi.fn()
    render({ onChange })
    type('hello @a')
    expect(popover()).toBe('@a')
    type('hello @ad')
    expect(popover()).toBe('@ad')
    expect(onChange).toHaveBeenLastCalledWith('hello @ad')
  })

  it('goes by the caret, not by the end of the text', () => {
    render()
    type('@ada hello', 4)
    expect(popover()).toBe('@ada')
    type('@ada hello', 10)
    expect(popover()).toBeNull()
  })

  it('closes once the word is over', () => {
    render()
    type('@ada')
    expect(popover()).toBe('@ada')
    type('@ada ')
    expect(popover()).toBeNull()
  })

  it.each(['Escape', 'Enter'])('%s closes it and is not typed', (name) => {
    render()
    type('@ada')
    expect(key(name).defaultPrevented).toBe(true)
    expect(popover()).toBeNull()
    expect(key(name).defaultPrevented).toBe(false)
  })

  it('takes the text a choice puts in, and gives Enter back', () => {
    render()
    type('hello @a')
    act(() => host.querySelector<HTMLElement>('[data-testid="popover"]')!.click())
    expect(field().textContent).toBe('hello @ada ')
    expect(popover()).toBeNull()
    expect(key('Enter').defaultPrevented).toBe(false)
  })

  it('replaces the word at the caret and nothing else', () => {
    const onChange = vi.fn()
    render({
      onChange,
      renderPopover: ({ isOpen, replace }) =>
        isOpen ? <button data-testid="popover" onClick={() => replace('@alan ')} /> : null,
    })
    // The same letters stand earlier in the text, and more text follows.
    type('@ada and @a are here', 11)
    act(() => host.querySelector<HTMLElement>('[data-testid="popover"]')!.click())
    expect(field().textContent).toBe('@ada and @alan  are here')
    expect(onChange).toHaveBeenLastCalledWith('@ada and @alan  are here')
    expect(document.activeElement).toBe(field())
    expect(document.getSelection()!.anchorOffset).toBe('@ada and @alan '.length)
    expect(popover()).toBeNull()
  })

  it('closes when the page is pressed or focused elsewhere, not inside', () => {
    const outside = document.createElement('button')
    document.body.append(outside)
    render()
    const press = (target: Element) => act(() => void target.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true })))

    type('@a')
    press(host.querySelector('[data-testid="popover"]')!)
    act(() => host.querySelector<HTMLElement>('[data-testid="popover"]')!.focus())
    expect(popover()).toBe('@a')
    press(outside)
    expect(popover()).toBeNull()
    expect(key('Enter').defaultPrevented).toBe(false)

    type('@al')
    expect(popover()).toBe('@al')
    act(() => outside.focus())
    expect(popover()).toBeNull()
  })

  it('follows the caret through the word, and closes when it leaves it', () => {
    render()
    type('ask @ada')
    moveCaret(6)
    expect(popover()).toBe('@a')
    moveCaret(2)
    expect(popover()).toBeNull()
    expect(key('Enter').defaultPrevented).toBe(false)
    // Moving the caret back is not typing.
    moveCaret(8)
    expect(popover()).toBeNull()
  })

  it('says which word Enter was pressed on, and nothing else', () => {
    const onCommandCommit = vi.fn()
    const onCommandCancel = vi.fn()
    render({ onCommandCommit, onCommandCancel })
    type('ask @ada')
    key('Enter')
    expect(onCommandCommit.mock.calls).toEqual([['@', 'ada']])
    key('Enter')
    expect(onCommandCommit).toHaveBeenCalledTimes(1)
    expect(onCommandCancel).not.toHaveBeenCalled()
  })

  it('says that the word was given up, with Escape or by going elsewhere', () => {
    const onCommandCancel = vi.fn()
    render({ onCommandCancel })
    type('@a')
    key('Escape')
    expect(onCommandCancel).toHaveBeenCalledTimes(1)
    type('@ad')
    act(() => void document.body.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true })))
    expect(onCommandCancel).toHaveBeenCalledTimes(2)
    // A choice is not giving up.
    type('@ada')
    act(() => host.querySelector<HTMLElement>('[data-testid="popover"]')!.click())
    expect(onCommandCancel).toHaveBeenCalledTimes(2)
  })

  it('leaves the keys to an input method that is composing', () => {
    render()
    type('@a')
    expect(key('Enter', { isComposing: true }).defaultPrevented).toBe(false)
    expect(popover()).toBe('@a')
  })

  it('closes when it is disabled', () => {
    render()
    type('@a')
    render({ disabled: true })
    expect(popover()).toBeNull()
    expect(field().getAttribute('contenteditable')).toBe('false')
  })

  it('shows a value as text, never as markup', () => {
    act(() => root.render(<CommandInput value="<b>bold</b>" />))
    expect(field().textContent).toBe('<b>bold</b>')
    expect(field().children).toHaveLength(0)
  })

  it('is empty again when the browser leaves a line break behind', () => {
    render()
    act(() => {
      field().innerHTML = '<br>'
      field().dispatchEvent(new Event('input', { bubbles: true }))
    })
    expect(field().childNodes).toHaveLength(0)
  })

  it('calls the handlers passed to it as well', () => {
    const onInput = vi.fn()
    const onKeyDown = vi.fn((event: React.KeyboardEvent) => event.preventDefault())
    render({ onInput, onKeyDown })
    type('@a')
    expect(onInput).toHaveBeenCalledTimes(1)
    key('Escape')
    expect(onKeyDown).toHaveBeenCalledTimes(1)
    // The caller took the key, so the popover is theirs to close.
    expect(popover()).toBe('@a')
  })

  it('gives the field to the ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    act(() => root.render(<CommandInput ref={ref} />))
    expect(ref.current).toBe(field())
  })
})
