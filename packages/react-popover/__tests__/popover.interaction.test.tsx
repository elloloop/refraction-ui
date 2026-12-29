// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createPortal } from 'react-dom'
import { createRoot, type Root } from 'react-dom/client'
import { resetIdCounter } from '@refraction-ui/shared'
import { Popover, PopoverTrigger, PopoverContent, PopoverClose } from '../src/popover.js'

// Interaction suite for the react-popover adapter. Content is portaled to
// document.body, so queries span the whole document — complementing the SSR
// suite in popover.test.tsx, which covers structure/ARIA only.
//
// The adapter implements trigger click toggle, Escape-to-close inside the
// content, PopoverClose, closing on a press outside, and moving the focus in
// on opening and back on closing. It does not trap the focus or close on blur.

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  resetIdCounter()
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

function click(el: HTMLElement) {
  act(() => {
    el.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))
  })
}

function keyDown(el: HTMLElement, key: string): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function trigger(): HTMLButtonElement {
  const el = container.querySelector<HTMLButtonElement>('button[aria-haspopup="dialog"]')
  if (!el) throw new Error('trigger not rendered')
  return el
}

/** Popover content is portaled to document.body. */
function dialog(): HTMLElement | null {
  return document.body.querySelector<HTMLElement>('[role="dialog"]')
}

function BasicPopover(props: React.ComponentProps<typeof Popover> = {}) {
  return React.createElement(
    Popover,
    props,
    React.createElement(PopoverTrigger, null, 'Open popover'),
    React.createElement(
      PopoverContent,
      null,
      React.createElement('p', null, 'Popover body'),
      React.createElement(PopoverClose, null, 'Dismiss'),
    ),
  )
}

describe('Popover interaction — open/close state transitions', () => {
  it('starts closed: no dialog in the document', () => {
    render(React.createElement(BasicPopover))
    expect(dialog()).toBeNull()
    expect(trigger().getAttribute('aria-expanded')).toBe('false')
  })

  it('clicking the trigger opens the popover', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    expect(dialog()).toBeTruthy()
    expect(dialog()!.textContent).toContain('Popover body')
    expect(trigger().getAttribute('aria-expanded')).toBe('true')
  })

  it('clicking the trigger again closes the popover', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    click(trigger())
    expect(dialog()).toBeNull()
    expect(trigger().getAttribute('aria-expanded')).toBe('false')
  })

  it('fires onOpenChange with the open state sequence', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { onOpenChange }))
    click(trigger())
    click(trigger())
    expect(onOpenChange.mock.calls).toEqual([[true], [false]])
  })

  it('defaultOpen starts open (uncontrolled)', () => {
    render(React.createElement(BasicPopover, { defaultOpen: true }))
    expect(dialog()).toBeTruthy()
    expect(trigger().getAttribute('aria-expanded')).toBe('true')
  })
})

describe('Popover interaction — keyboard', () => {
  it('Escape inside the content closes the popover', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { onOpenChange }))
    click(trigger())
    const event = keyDown(dialog()!, 'Escape')
    expect(dialog()).toBeNull()
    expect(onOpenChange).toHaveBeenLastCalledWith(false)
    expect(event.key).toBe('Escape')
  })

  it('Escape bubbles from a nested child of the content', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    const close = Array.from(dialog()!.querySelectorAll('button')).find(
      (b) => b.textContent === 'Dismiss',
    )!
    keyDown(close, 'Escape')
    expect(dialog()).toBeNull()
  })

  it('consumer onKeyDown on PopoverContent still fires alongside Escape handling', () => {
    const onKeyDown = vi.fn()
    render(
      React.createElement(
        Popover,
        null,
        React.createElement(PopoverTrigger, null, 'Open'),
        React.createElement(PopoverContent, { onKeyDown }, 'Body'),
      ),
    )
    click(trigger())
    keyDown(dialog()!, 'Escape')
    expect(onKeyDown).toHaveBeenCalledTimes(1)
    expect(dialog()).toBeNull()
  })

  it('non-Escape keys do not close the popover', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    keyDown(dialog()!, 'Enter')
    keyDown(dialog()!, 'Tab')
    keyDown(dialog()!, 'a')
    expect(dialog()).toBeTruthy()
  })
})

describe('Popover interaction — PopoverClose', () => {
  it('clicking PopoverClose closes the popover', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { onOpenChange }))
    click(trigger())
    const close = Array.from(dialog()!.querySelectorAll('button')).find(
      (b) => b.textContent === 'Dismiss',
    )!
    click(close)
    expect(dialog()).toBeNull()
    expect(onOpenChange).toHaveBeenLastCalledWith(false)
  })

  it('consumer onClick on PopoverClose still fires', () => {
    const onClick = vi.fn()
    render(
      React.createElement(
        Popover,
        { defaultOpen: true },
        React.createElement(PopoverTrigger, null, 'Open'),
        React.createElement(
          PopoverContent,
          null,
          React.createElement(PopoverClose, { onClick }, 'Dismiss'),
        ),
      ),
    )
    const close = Array.from(dialog()!.querySelectorAll('button')).find(
      (b) => b.textContent === 'Dismiss',
    )!
    click(close)
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(dialog()).toBeNull()
  })
})

describe('Popover interaction — controlled open', () => {
  it('open=true keeps the popover open regardless of trigger clicks', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { open: true, onOpenChange }))
    expect(dialog()).toBeTruthy()
    click(trigger())
    // Callback fires, but the parent controls state — still open.
    expect(onOpenChange).toHaveBeenCalledWith(false)
    expect(dialog()).toBeTruthy()
    expect(trigger().getAttribute('aria-expanded')).toBe('true')
  })

  it('open=false keeps the popover closed regardless of trigger clicks', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { open: false, onOpenChange }))
    click(trigger())
    expect(onOpenChange).toHaveBeenCalledWith(true)
    expect(dialog()).toBeNull()
    expect(trigger().getAttribute('aria-expanded')).toBe('false')
  })

  it('controlled: Escape reports the close intent but state stays with the parent', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { open: true, onOpenChange }))
    keyDown(dialog()!, 'Escape')
    expect(onOpenChange).toHaveBeenCalledWith(false)
    expect(dialog()).toBeTruthy()
  })

  it('re-rendering with a toggled open prop shows/hides the content', () => {
    render(React.createElement(BasicPopover, { open: false }))
    expect(dialog()).toBeNull()
    render(React.createElement(BasicPopover, { open: true }))
    expect(dialog()).toBeTruthy()
    render(React.createElement(BasicPopover, { open: false }))
    expect(dialog()).toBeNull()
  })
})

describe('Popover interaction — ARIA and portal wiring', () => {
  it('content is portaled outside the trigger container into document.body', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    expect(container.querySelector('[role="dialog"]')).toBeNull()
    expect(dialog()!.parentElement).toBe(document.body)
  })

  it('trigger aria-controls matches the portaled content id', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    expect(trigger().getAttribute('aria-controls')).toBe(dialog()!.id)
  })

  it('unmounting removes the portaled content', () => {
    render(React.createElement(BasicPopover, { defaultOpen: true }))
    expect(dialog()).toBeTruthy()
    act(() => {
      root.unmount()
    })
    expect(document.body.querySelector('[role="dialog"]')).toBeNull()
    // Re-mount for afterEach cleanup symmetry.
    root = createRoot(container)
  })
})

describe('Popover interaction — focus behaviour', () => {
  const dismiss = () => Array.from(dialog()!.querySelectorAll('button')).find((b) => b.textContent === 'Dismiss')!

  it('opening moves the focus to the first control in it', () => {
    render(React.createElement(BasicPopover))
    trigger().focus()
    click(trigger())
    expect(document.activeElement).toBe(dismiss())
  })

  it('without a control in it the popover itself takes the focus, so Escape reaches it', () => {
    render(
      <Popover defaultOpen>
        <PopoverTrigger>Open</PopoverTrigger>
        <PopoverContent>Only text</PopoverContent>
      </Popover>,
    )
    expect(document.activeElement).toBe(dialog())
  })

  it('leaves the focus where the content put it', () => {
    render(
      <Popover defaultOpen>
        <PopoverContent>
          <button type="button">First</button>
          <input autoFocus />
        </PopoverContent>
      </Popover>,
    )
    expect(document.activeElement).toBe(dialog()!.querySelector('input'))
  })

  it('focusOnOpen={false} leaves the focus on the trigger', () => {
    render(React.createElement(BasicPopover, { focusOnOpen: false }))
    trigger().focus()
    click(trigger())
    expect(document.activeElement).toBe(trigger())
  })

  it.each([
    ['Escape', () => keyDown(document.activeElement as HTMLElement, 'Escape')],
    ['PopoverClose', () => click(dismiss())],
  ])('closing with %s gives the focus back to the trigger, unless returnFocus={false}', (_, close) => {
    render(React.createElement(BasicPopover))
    click(trigger())
    close()
    expect(dialog()).toBeNull()
    expect(document.activeElement).toBe(trigger())

    render(React.createElement(BasicPopover, { returnFocus: false }))
    click(trigger())
    close()
    expect(dialog()).toBeNull()
    expect(document.activeElement).toBe(document.body)
  })

  it('does not take the focus from where the person moved it', () => {
    render(<><input /><BasicPopover open /></>)
    const input = container.querySelector('input')!
    act(() => input.focus())
    render(<><input /><BasicPopover open={false} /></>)
    expect(document.activeElement).toBe(input)
  })

  it('focus can move freely into and out of the content (no focus trap)', () => {
    render(React.createElement(BasicPopover))
    click(trigger())
    const close = Array.from(dialog()!.querySelectorAll('button')).find(
      (b) => b.textContent === 'Dismiss',
    )!
    close.focus()
    expect(document.activeElement).toBe(close)
    trigger().focus()
    expect(document.activeElement).toBe(trigger())
    // Popover stays open — the adapter does not dismiss on blur.
    expect(dialog()).toBeTruthy()
  })
})

describe('Popover interaction — a press outside', () => {
  function press(el: Element, type = 'pointerdown', pointerType = 'mouse') {
    const event = new MouseEvent(type, { bubbles: true, cancelable: true })
    act(() => {
      el.dispatchEvent(Object.assign(event, { pointerType }))
    })
  }

  it('closes it, unless closeOnPressOutside={false}', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { defaultOpen: true, onOpenChange, closeOnPressOutside: false }))
    press(document.body)
    expect(onOpenChange).not.toHaveBeenCalled()
    render(React.createElement(BasicPopover, { onOpenChange }))
    press(document.body)
    expect(dialog()).toBeNull()
    press(document.body)
    expect(onOpenChange.mock.calls).toEqual([[false]])
  })

  it('a press on the trigger is left to the trigger, one in the content does nothing', () => {
    const onOpenChange = vi.fn()
    render(React.createElement(BasicPopover, { defaultOpen: true, onOpenChange }))
    press(trigger())
    press(dialog()!.querySelector('p')!)
    expect(onOpenChange).not.toHaveBeenCalled()
  })

  it('what the content opens in a portal of its own counts as inside', () => {
    render(
      <Popover defaultOpen>
        <PopoverContent>{createPortal(<button type="button" id="nested">Row</button>, document.body)}</PopoverContent>
      </Popover>,
    )
    press(document.getElementById('nested')!)
    expect(dialog()).toBeTruthy()
  })

  it('a finger closes it when it lifts, not when it starts to scroll', () => {
    render(React.createElement(BasicPopover, { defaultOpen: true }))
    press(document.body, 'pointerdown', 'touch')
    expect(dialog()).toBeTruthy()
    // The browser takes the finger over to scroll: no pointerup follows.
    press(document.body, 'pointercancel', 'touch')
    press(dialog()!, 'pointerdown', 'touch')
    press(document.body, 'pointerup', 'touch')
    expect(dialog()).toBeTruthy()
    press(document.body, 'pointerdown', 'touch')
    press(document.body, 'pointerup', 'touch')
    expect(dialog()).toBeNull()
  })
})

describe('Popover interaction — inside other layers', () => {
  it('Escape closes the popover and not what it stands in, and leaves a key that was used in it alone', () => {
    const outer = vi.fn()
    render(
      <div onKeyDown={(e) => !e.defaultPrevented && outer()}>
        <Popover defaultOpen>
          <PopoverContent>
            <button type="button" id="menu" onKeyDown={(e) => e.preventDefault()}>Menu</button>
          </PopoverContent>
        </Popover>
      </div>,
    )
    keyDown(document.getElementById('menu')!, 'Escape')
    expect(dialog()).toBeTruthy()
    keyDown(dialog()!, 'Escape')
    expect(dialog()).toBeNull()
    expect(outer).not.toHaveBeenCalled()
  })
})

describe('Popover interaction — a trigger that is its child', () => {
  it('makes the child the trigger, with the classes, handlers and refs of both', () => {
    const onClick = vi.fn()
    const onChildClick = vi.fn()
    const ref = React.createRef<HTMLButtonElement>()
    const childRef = React.createRef<HTMLButtonElement>()
    render(
      <Popover>
        <PopoverTrigger asChild ref={ref} className="outer" onClick={onClick}>
          <button ref={childRef} className="inner" onClick={onChildClick}>Filter</button>
        </PopoverTrigger>
        <PopoverContent>Body</PopoverContent>
      </Popover>,
    )
    expect(container.querySelectorAll('button')).toHaveLength(1)
    expect([...trigger().classList]).toEqual(expect.arrayContaining(['outer', 'inner']))
    expect(ref.current).toBe(trigger())
    expect(childRef.current).toBe(trigger())
    click(trigger())
    expect(trigger().getAttribute('aria-expanded')).toBe('true')
    expect(trigger().getAttribute('aria-controls')).toBe(dialog()!.id)
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(onChildClick).toHaveBeenCalledTimes(1)
    act(() => dialog()!.focus())
    keyDown(dialog()!, 'Escape')
    expect(document.activeElement).toBe(trigger())
  })

  it('stays closed when the child says so', () => {
    render(
      <Popover>
        <PopoverTrigger asChild>
          <button onClick={(e) => e.preventDefault()}>Filter</button>
        </PopoverTrigger>
        <PopoverContent>Body</PopoverContent>
      </Popover>,
    )
    click(trigger())
    expect(dialog()).toBeNull()
  })
})

describe('Popover interaction — edge cases', () => {
  it('renders empty content without crashing', () => {
    render(
      React.createElement(
        Popover,
        { defaultOpen: true },
        React.createElement(PopoverTrigger, null, 'Open'),
        React.createElement(PopoverContent, null),
      ),
    )
    expect(dialog()).toBeTruthy()
    expect(dialog()!.textContent).toBe('')
  })

  it('renders long content', () => {
    const longText = 'popover content '.repeat(300)
    render(
      React.createElement(
        Popover,
        { defaultOpen: true },
        React.createElement(PopoverTrigger, null, 'Open'),
        React.createElement(PopoverContent, null, longText),
      ),
    )
    expect(dialog()!.textContent).toBe(longText)
  })

  it('closed popover does not leak content text into the document', () => {
    render(React.createElement(BasicPopover))
    expect(document.body.textContent).not.toContain('Popover body')
  })

  it('consumer onClick on the trigger fires alongside the toggle', () => {
    const onClick = vi.fn()
    render(
      React.createElement(
        Popover,
        null,
        React.createElement(PopoverTrigger, { onClick }, 'Open'),
        React.createElement(PopoverContent, null, 'Body'),
      ),
    )
    click(trigger())
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(dialog()).toBeTruthy()
  })

  it('placement prop is accepted and content still renders', () => {
    render(React.createElement(BasicPopover, { defaultOpen: true, placement: 'bottom' }))
    expect(dialog()).toBeTruthy()
  })

  it('reads from right to left when the text around its trigger does', () => {
    render(
      React.createElement(
        Popover,
        { defaultOpen: true },
        React.createElement(PopoverTrigger, { style: { direction: 'rtl' } }, 'Open'),
        React.createElement(PopoverContent, null, 'Body'),
      ),
    )
    expect(dialog()!.getAttribute('dir')).toBe('rtl')
  })
})
