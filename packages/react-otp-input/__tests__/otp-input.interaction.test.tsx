// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { OtpInput } from '../src/otp-input.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => {
    root.unmount()
  })
  container.remove()
})

function render(ui: React.ReactElement) {
  act(() => {
    root.render(ui)
  })
}

function inputs(): HTMLInputElement[] {
  return Array.from(container.querySelectorAll('input'))
}

function cellValues(): string[] {
  return inputs().map((i) => i.value)
}

const nativeValueSetter = Object.getOwnPropertyDescriptor(
  HTMLInputElement.prototype,
  'value',
)!.set!

/** Simulate typing: append a character and fire a bubbling input event. */
function typeInto(el: HTMLInputElement, ch: string) {
  act(() => {
    nativeValueSetter.call(el, el.value + ch)
    el.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

function keyDown(el: HTMLElement, key: string): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function paste(el: HTMLInputElement, text: string): Event {
  const event = new Event('paste', { bubbles: true, cancelable: true })
  Object.defineProperty(event, 'clipboardData', {
    value: {
      getData: (type: string) => (type === 'text' || type === 'text/plain' ? text : ''),
      setData: () => undefined,
    },
  })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function focus(el: HTMLElement) {
  act(() => {
    el.focus()
  })
}

describe('OtpInput (React) interaction - per-cell entry', () => {
  it('typing a digit fills the cell, reports the joined value and advances focus', () => {
    const onChange = vi.fn()
    render(<OtpInput length={6} onChange={onChange} />)
    typeInto(inputs()[0], '5')
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenCalledWith('5')
    expect(inputs()[0].value).toBe('5')
    expect(inputs()[0].hasAttribute('data-filled')).toBe(true)
    // Auto-advance to the next cell.
    expect(document.activeElement).toBe(inputs()[1])
    expect(inputs()[1].hasAttribute('data-focused')).toBe(true)
    expect(inputs()[0].hasAttribute('data-focused')).toBe(false)
  })

  it('sequential entry builds the full code across cells', () => {
    const onChange = vi.fn()
    render(<OtpInput length={4} onChange={onChange} />)
    typeInto(inputs()[0], '1')
    typeInto(inputs()[1], '2')
    typeInto(inputs()[2], '3')
    expect(onChange.mock.calls.map((c) => c[0])).toEqual(['1', '12', '123'])
    expect(cellValues()).toEqual(['1', '2', '3', ''])
  })

  it('typing on the last cell does not advance past the end', () => {
    render(<OtpInput length={2} />)
    focus(inputs()[1])
    typeInto(inputs()[1], '9')
    expect(inputs()[1].value).toBe('9')
    expect(document.activeElement).toBe(inputs()[1])
  })

  it('typing over a filled cell keeps only the last character', () => {
    const onChange = vi.fn()
    render(<OtpInput length={2} value="12" onChange={onChange} />)
    typeInto(inputs()[0], '9')
    expect(inputs()[0].value).toBe('9')
    expect(onChange).toHaveBeenCalledWith('92')
  })
})

describe('OtpInput (React) interaction - numeric masking', () => {
  it('number type rejects non-digit characters', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} type="number" onChange={onChange} />)
    focus(inputs()[0])
    typeInto(inputs()[0], 'a')
    expect(inputs()[0].value).toBe('')
    expect(onChange).toHaveBeenCalledWith('')
    // No auto-advance when nothing landed in the cell.
    expect(document.activeElement).not.toBe(inputs()[1])
  })

  it('text type accepts letters', () => {
    const onChange = vi.fn()
    render(<OtpInput length={2} type="text" onChange={onChange} />)
    typeInto(inputs()[0], 'a')
    expect(inputs()[0].value).toBe('a')
    expect(onChange).toHaveBeenCalledWith('a')
  })
})

describe('OtpInput (React) interaction - backspace navigation', () => {
  it('backspace on a filled cell clears it in place', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} value="12" onChange={onChange} />)
    focus(inputs()[1])
    const event = keyDown(inputs()[1], 'Backspace')
    expect(cellValues()).toEqual(['1', '', ''])
    expect(onChange).toHaveBeenCalledWith('1')
    expect(event.defaultPrevented).toBe(true)
    // Focus stays on the cell that was cleared.
    expect(document.activeElement).toBe(inputs()[1])
  })

  it('backspace on an empty cell clears the previous cell and moves focus back', () => {
    const onChange = vi.fn()
    render(<OtpInput length={4} value="123" onChange={onChange} />)
    focus(inputs()[3])
    keyDown(inputs()[3], 'Backspace')
    expect(cellValues()).toEqual(['1', '2', '', ''])
    expect(onChange).toHaveBeenCalledWith('12')
    expect(document.activeElement).toBe(inputs()[2])
    expect(inputs()[2].hasAttribute('data-focused')).toBe(true)
  })

  it('backspace on an empty first cell is a no-op', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} onChange={onChange} />)
    focus(inputs()[0])
    const event = keyDown(inputs()[0], 'Backspace')
    expect(onChange).not.toHaveBeenCalled()
    expect(cellValues()).toEqual(['', '', ''])
    expect(event.defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(inputs()[0])
  })
})

describe('OtpInput (React) interaction - arrow navigation', () => {
  it('ArrowLeft moves focus to the previous cell without changing values', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} value="12" onChange={onChange} />)
    focus(inputs()[1])
    const event = keyDown(inputs()[1], 'ArrowLeft')
    expect(document.activeElement).toBe(inputs()[0])
    expect(onChange).not.toHaveBeenCalled()
    expect(cellValues()).toEqual(['1', '2', ''])
    expect(event.defaultPrevented).toBe(true)
  })

  it('ArrowRight moves focus to the next cell without changing values', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} value="12" onChange={onChange} />)
    focus(inputs()[0])
    keyDown(inputs()[0], 'ArrowRight')
    expect(document.activeElement).toBe(inputs()[1])
    expect(onChange).not.toHaveBeenCalled()
    expect(cellValues()).toEqual(['1', '2', ''])
  })

  it('ArrowLeft on the first cell is a no-op and not prevented', () => {
    render(<OtpInput length={3} />)
    focus(inputs()[0])
    const event = keyDown(inputs()[0], 'ArrowLeft')
    expect(document.activeElement).toBe(inputs()[0])
    expect(event.defaultPrevented).toBe(false)
  })

  it('ArrowRight on the last cell is a no-op and not prevented', () => {
    render(<OtpInput length={3} />)
    focus(inputs()[2])
    const event = keyDown(inputs()[2], 'ArrowRight')
    expect(document.activeElement).toBe(inputs()[2])
    expect(event.defaultPrevented).toBe(false)
  })
})

describe('OtpInput (React) interaction - paste distribution', () => {
  it('paste distributes digits across cells and focuses the last cell when full', () => {
    const onChange = vi.fn()
    render(<OtpInput length={6} onChange={onChange} />)
    const event = paste(inputs()[0], '123456')
    expect(cellValues()).toEqual(['1', '2', '3', '4', '5', '6'])
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenCalledWith('123456')
    expect(event.defaultPrevented).toBe(true)
    // Full paste: focus lands on the last cell.
    expect(document.activeElement).toBe(inputs()[5])
    expect(inputs()[5].hasAttribute('data-focused')).toBe(true)
  })

  it('partial paste focuses the next empty cell', () => {
    const onChange = vi.fn()
    render(<OtpInput length={6} onChange={onChange} />)
    paste(inputs()[0], '123')
    expect(cellValues()).toEqual(['1', '2', '3', '', '', ''])
    expect(onChange).toHaveBeenCalledWith('123')
    expect(document.activeElement).toBe(inputs()[3])
  })

  it('paste in number mode strips non-digit characters before distributing', () => {
    const onChange = vi.fn()
    render(<OtpInput length={6} type="number" onChange={onChange} />)
    paste(inputs()[0], '12ab34')
    expect(cellValues()).toEqual(['1', '2', '3', '4', '', ''])
    expect(onChange).toHaveBeenCalledWith('1234')
    expect(document.activeElement).toBe(inputs()[4])
  })

  it('paste longer than length is truncated', () => {
    const onChange = vi.fn()
    render(<OtpInput length={4} onChange={onChange} />)
    paste(inputs()[0], '123456')
    expect(cellValues()).toEqual(['1', '2', '3', '4'])
    expect(onChange).toHaveBeenCalledWith('1234')
  })

  it('paste in text mode keeps letters', () => {
    const onChange = vi.fn()
    render(<OtpInput length={4} type="text" onChange={onChange} />)
    paste(inputs()[0], 'ab12')
    expect(cellValues()).toEqual(['a', 'b', '1', '2'])
    expect(onChange).toHaveBeenCalledWith('ab12')
  })

  it('paste with no usable characters changes nothing', () => {
    const onChange = vi.fn()
    render(<OtpInput length={3} value="12" onChange={onChange} />)
    focus(inputs()[1])
    paste(inputs()[1], 'abc')
    expect(cellValues()).toEqual(['1', '2', ''])
    expect(onChange).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(inputs()[1])
  })
})

describe('OtpInput (React) interaction - a whole code', () => {
  it('is told once every box is filled, typed or pasted', () => {
    const onComplete = vi.fn()
    render(<OtpInput length={3} onComplete={onComplete} />)
    typeInto(inputs()[0], '4')
    typeInto(inputs()[2], '6')
    expect(onComplete).not.toHaveBeenCalled()
    typeInto(inputs()[1], '5')
    expect(onComplete.mock.calls).toEqual([['456']])
    keyDown(inputs()[1], 'Backspace')
    paste(inputs()[0], '12')
    expect(onComplete).toHaveBeenCalledTimes(1)
    paste(inputs()[0], '789')
    expect(onComplete.mock.calls).toEqual([['456'], ['789']])
  })

  it('is told after the change', () => {
    const calls: string[] = []
    render(
      <OtpInput
        length={2}
        value="1"
        onChange={(code) => calls.push(`change ${code}`)}
        onComplete={(code) => calls.push(`complete ${code}`)}
      />,
    )
    typeInto(inputs()[1], '2')
    expect(calls).toEqual(['change 12', 'complete 12'])
  })
})

describe('OtpInput (React) interaction - a code filled in at once', () => {
  /** What the browser does with a code from a message: it sets the whole value. */
  function fillIn(el: HTMLInputElement, code: string) {
    act(() => {
      nativeValueSetter.call(el, code)
      el.dispatchEvent(new Event('input', { bubbles: true }))
    })
  }

  it('goes from the first box into every box, as one change', () => {
    const onChange = vi.fn()
    render(<OtpInput length={6} onChange={onChange} />)
    fillIn(inputs()[0], '604318')
    expect(cellValues()).toEqual(['6', '0', '4', '3', '1', '8'])
    expect(onChange.mock.calls).toEqual([['604318']])
    expect(document.activeElement).toBe(inputs()[5])
  })

  it('takes the place of what was there', () => {
    render(<OtpInput length={4} value="12" />)
    fillIn(inputs()[0], '6043')
    expect(cellValues()).toEqual(['6', '0', '4', '3'])
    fillIn(inputs()[0], '60 41')
    expect(cellValues()).toEqual(['6', '0', '4', '1'])
  })

  it('finds room in the first box only, which is the one the browser fills', () => {
    render(<OtpInput length={3} />)
    expect(inputs().map((input) => input.maxLength)).toEqual([-1, 1, 1])
    expect(inputs().map((input) => input.autocomplete)).toEqual(['one-time-code', 'off', 'off'])
  })

  it('is not one character typed beside another', () => {
    render(<OtpInput length={2} value="12" />)
    fillIn(inputs()[0], '91')
    expect(cellValues()).toEqual(['9', '2'])
  })
})

describe('OtpInput (React) interaction - controlled value contract', () => {
  it('external value changes replace the cell values', () => {
    render(<OtpInput length={4} value="12" />)
    expect(cellValues()).toEqual(['1', '2', '', ''])
    act(() => {
      root.render(<OtpInput length={4} value="99" />)
    })
    expect(cellValues()).toEqual(['9', '9', '', ''])
  })

  it('external value overflow is masked to the cell count', () => {
    render(<OtpInput length={3} value="12345" />)
    expect(cellValues()).toEqual(['1', '2', '3'])
  })

  it('typed digits persist without a parent update (internal state)', () => {
    const onChange = vi.fn()
    render(<OtpInput length={4} value="" onChange={onChange} />)
    typeInto(inputs()[0], '7')
    expect(onChange).toHaveBeenCalledWith('7')
    // The parent never re-rendered with a new value, so the digit stays.
    expect(cellValues()).toEqual(['7', '', '', ''])
  })
})

describe('OtpInput (React) interaction - focus and disabled', () => {
  it('autoFocus focuses the first cell on mount', () => {
    render(<OtpInput length={3} autoFocus />)
    expect(document.activeElement).toBe(inputs()[0])
    expect(inputs()[0].hasAttribute('data-focused')).toBe(true)
  })

  it('moving focus between cells updates data-focused', () => {
    render(<OtpInput length={3} />)
    focus(inputs()[2])
    expect(inputs()[2].hasAttribute('data-focused')).toBe(true)
    focus(inputs()[0])
    expect(inputs()[0].hasAttribute('data-focused')).toBe(true)
    expect(inputs()[2].hasAttribute('data-focused')).toBe(false)
  })

  it('blurring all cells clears data-focused', () => {
    render(<OtpInput length={3} />)
    focus(inputs()[0])
    expect(inputs()[0].hasAttribute('data-focused')).toBe(true)
    act(() => {
      inputs()[0].blur()
    })
    expect(inputs()[0].hasAttribute('data-focused')).toBe(false)
    expect(document.activeElement).not.toBe(inputs()[0])
  })

  it('disabled renders every cell disabled', () => {
    render(<OtpInput length={3} disabled />)
    for (const input of inputs()) {
      expect(input.disabled).toBe(true)
    }
  })

  it('forwards the ref to the container div', () => {
    const ref = React.createRef<HTMLDivElement>()
    render(<OtpInput ref={ref} length={2} />)
    expect(ref.current).toBeInstanceOf(HTMLDivElement)
    expect(ref.current!.getAttribute('role')).toBe('group')
  })
})

describe('OtpInput (React) interaction - a box that holds a character', () => {
  it('selects the character on focus and on a press, to be typed over', () => {
    render(<OtpInput length={2} value="12" />)
    const box = inputs()[1]
    focus(box)
    expect([box.selectionStart, box.selectionEnd]).toEqual([0, 1])
    box.setSelectionRange(1, 1)
    act(() => {
      box.click()
    })
    expect([box.selectionStart, box.selectionEnd]).toEqual([0, 1])
  })

  it('moves on when the same character is typed over itself', () => {
    render(<OtpInput length={2} value="12" />)
    focus(inputs()[0])
    keyDown(inputs()[0], '1')
    expect(cellValues()).toEqual(['1', '2'])
    expect(document.activeElement).toBe(inputs()[1])
  })

  it('keeps its digit when a letter is typed over it', () => {
    const onChange = vi.fn()
    render(<OtpInput length={2} value="12" onChange={onChange} />)
    focus(inputs()[0])
    typeInto(inputs()[0], 'a')
    expect(cellValues()).toEqual(['1', '2'])
    expect(onChange).not.toHaveBeenCalled()
  })
})

describe('OtpInput (React) interaction - a value the parent hands back', () => {
  it('leaves every character in its box when one before it is empty', () => {
    function Controlled() {
      const [code, setCode] = React.useState('123')
      return <OtpInput length={3} value={code} onChange={setCode} />
    }
    render(<Controlled />)
    focus(inputs()[1])
    keyDown(inputs()[1], 'Backspace')
    expect(cellValues()).toEqual(['1', '', '3'])
    typeInto(inputs()[1], '9')
    expect(cellValues()).toEqual(['1', '9', '3'])
  })
})

describe('OtpInput (React) interaction - a code that is not accepted', () => {
  it('marks every box, and not the group', () => {
    render(<OtpInput length={3} value="123" aria-invalid />)
    for (const box of inputs()) {
      expect(box.getAttribute('aria-invalid')).toBe('true')
      expect(box.className).toContain('border-[color:var(--rfr-otp-input-border-invalid,')
    }
    expect(inputs()[0].parentElement!.hasAttribute('aria-invalid')).toBe(false)
  })

  it('looks as usual with aria-invalid="false"', () => {
    render(<OtpInput length={1} aria-invalid="false" />)
    expect(inputs()[0].className).not.toContain('border-[color:var(--rfr-otp-input-border-invalid,')
  })
})

describe('OtpInput (React) interaction - focus from outside', () => {
  it('goes to the first empty box, or to the last when every one is full', () => {
    const ref = React.createRef<HTMLDivElement>()
    render(<OtpInput ref={ref} length={4} />)
    act(() => ref.current!.focus())
    expect(document.activeElement).toBe(inputs()[0])

    render(<OtpInput ref={ref} length={4} value="12" />)
    act(() => ref.current!.focus())
    expect(document.activeElement).toBe(inputs()[2])

    render(<OtpInput ref={ref} length={4} value="1234" />)
    act(() => ref.current!.focus())
    expect(document.activeElement).toBe(inputs()[3])
  })

  it('goes to the first box when the code is cleared with it', () => {
    const ref = React.createRef<HTMLDivElement>()
    let clear = () => {}
    function Controlled() {
      const [code, setCode] = React.useState('1234')
      clear = () => {
        setCode('')
        ref.current!.focus()
      }
      return <OtpInput ref={ref} length={4} value={code} onChange={setCode} />
    }
    render(<Controlled />)
    act(() => clear())
    expect(document.activeElement).toBe(inputs()[0])
    // Typing goes on from there as ever.
    typeInto(inputs()[0], '7')
    expect(document.activeElement).toBe(inputs()[1])
  })
})

describe('OtpInput, spaces and phones', () => {
  it('refuses a space in a text code', () => {
    render(<OtpInput type="text" length={3} />)
    typeInto(inputs()[0]!, ' ')
    expect(cellValues()).toEqual(['', '', ''])
  })

  it('lets go of the last box where the keyboard is on the screen', () => {
    window.matchMedia = vi.fn(() => ({ matches: true })) as unknown as typeof window.matchMedia
    render(<OtpInput length={2} />)
    act(() => inputs()[0]!.focus())
    typeInto(inputs()[0]!, '1')
    expect(document.activeElement).toBe(inputs()[1])
    typeInto(inputs()[1]!, '2')
    expect(document.activeElement).toBe(document.body)
    delete (window as { matchMedia?: unknown }).matchMedia
  })

  it('keeps the last box where a mouse points', () => {
    render(<OtpInput length={2} />)
    act(() => inputs()[0]!.focus())
    typeInto(inputs()[0]!, '1')
    typeInto(inputs()[1]!, '2')
    expect(document.activeElement).toBe(inputs()[1])
  })
})
