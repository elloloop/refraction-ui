// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { resetIdCounter } from '@refraction-ui/shared'
import { Tabs, TabsList, TabsTrigger, TabsContent } from '../src/tabs.js'

// Interaction suite for the react-tabs adapter. Asserts real DOM behaviour
// (selection, roving tabindex, ARIA wiring) — complementing the SSR suite in
// tabs.test.tsx, which covers structure only.
//
// Keyboard: TabsList implements WAI-ARIA roving focus — Arrow keys (per
// orientation, wrapping) and Home/End move focus AND select (automatic
// activation); disabled tabs are skipped.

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

function tabs(): HTMLElement[] {
  return Array.from(container.querySelectorAll<HTMLElement>('[role="tab"]'))
}

function panel(): HTMLElement | null {
  return container.querySelector<HTMLElement>('[role="tabpanel"]')
}

function BasicTabs(props: React.ComponentProps<typeof Tabs> = {}) {
  return React.createElement(
    Tabs,
    { defaultValue: 'a', ...props },
    React.createElement(
      TabsList,
      null,
      React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
      React.createElement(TabsTrigger, { value: 'b' }, 'Tab B'),
      React.createElement(TabsTrigger, { value: 'c' }, 'Tab C'),
    ),
    React.createElement(TabsContent, { value: 'a' }, 'Panel A'),
    React.createElement(TabsContent, { value: 'b' }, 'Panel B'),
    React.createElement(TabsContent, { value: 'c' }, 'Panel C'),
  )
}

describe('Tabs interaction — uncontrolled selection', () => {
  it('starts on defaultValue with only its panel rendered', () => {
    render(React.createElement(BasicTabs))
    expect(panel()?.textContent).toBe('Panel A')
    const [a, b, c] = tabs()
    expect(a.getAttribute('aria-selected')).toBe('true')
    expect(b.getAttribute('aria-selected')).toBe('false')
    expect(c.getAttribute('aria-selected')).toBe('false')
  })

  it('clicking a tab selects it and swaps the panel', () => {
    render(React.createElement(BasicTabs))
    click(tabs()[1])
    expect(panel()?.textContent).toBe('Panel B')
    expect(container.textContent).not.toContain('Panel A')
    expect(tabs()[1].getAttribute('aria-selected')).toBe('true')
    expect(tabs()[0].getAttribute('aria-selected')).toBe('false')
    expect(tabs()[1].getAttribute('data-state')).toBe('active')
    expect(tabs()[0].getAttribute('data-state')).toBe('inactive')
  })

  it('clicking again switches back (open/close state transitions)', () => {
    render(React.createElement(BasicTabs))
    click(tabs()[1])
    click(tabs()[2])
    click(tabs()[0])
    expect(panel()?.textContent).toBe('Panel A')
    expect(tabs()[0].getAttribute('aria-selected')).toBe('true')
  })

  it('clicking the already-active tab keeps the selection', () => {
    const onValueChange = vi.fn()
    render(React.createElement(BasicTabs, { onValueChange }))
    click(tabs()[0])
    expect(panel()?.textContent).toBe('Panel A')
    expect(onValueChange).toHaveBeenCalledWith('a')
  })

  it('calls onValueChange with the clicked value', () => {
    const onValueChange = vi.fn()
    render(React.createElement(BasicTabs, { onValueChange }))
    click(tabs()[2])
    expect(onValueChange).toHaveBeenCalledTimes(1)
    expect(onValueChange).toHaveBeenCalledWith('c')
  })
})

describe("Tabs interaction — the caller's own onClick", () => {
  /** Clicks the second tab, whose own handler is `onClick`, and gives the steps that followed. */
  function steps(onClick: (event: React.MouseEvent) => void): string[] {
    const found: string[] = []
    render(
      <Tabs defaultValue="a" onValueChange={(value) => found.push(`select ${value}`)}>
        <TabsList>
          <TabsTrigger value="a">Tab A</TabsTrigger>
          <TabsTrigger
            value="b"
            onClick={(event) => {
              found.push('click')
              onClick(event)
            }}
          >
            Tab B
          </TabsTrigger>
        </TabsList>
      </Tabs>,
    )
    click(tabs()[1])
    return found
  }

  it('runs first, and the tab is selected all the same', () => {
    expect(steps(() => {})).toEqual(['click', 'select b'])
  })

  it('keeps the selection when it prevents the default', () => {
    expect(steps((event) => event.preventDefault())).toEqual(['click'])
    expect(tabs()[0].getAttribute('aria-selected')).toBe('true')
  })
})

describe('Tabs interaction — roving tabindex', () => {
  it('only the selected tab is tabbable', () => {
    render(React.createElement(BasicTabs))
    const [a, b, c] = tabs()
    expect(a.tabIndex).toBe(0)
    expect(b.tabIndex).toBe(-1)
    expect(c.tabIndex).toBe(-1)
  })

  it('tabindex follows the selection', () => {
    render(React.createElement(BasicTabs))
    click(tabs()[1])
    expect(tabs()[0].tabIndex).toBe(-1)
    expect(tabs()[1].tabIndex).toBe(0)
    expect(tabs()[2].tabIndex).toBe(-1)
  })
})

describe('Tabs interaction — ARIA wiring after selection', () => {
  it('tab aria-controls points at the newly rendered panel id', () => {
    render(React.createElement(BasicTabs))
    click(tabs()[1])
    const activeTab = tabs()[1]
    const activePanel = panel()
    expect(activePanel).toBeTruthy()
    expect(activeTab.getAttribute('aria-controls')).toBe(activePanel!.id)
    expect(activePanel!.getAttribute('aria-labelledby')).toBe(activeTab.id)
  })

  it('only the selected tab references a panel, and that panel exists', () => {
    render(React.createElement(BasicTabs))
    const [a, b] = tabs()
    expect(document.getElementById(a.getAttribute('aria-controls')!)).not.toBeNull()
    expect(b.hasAttribute('aria-controls')).toBe(false)
  })

  it('tabs without any TabsContent (navigation use) reference nothing', () => {
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(TabsList, null, React.createElement(TabsTrigger, { value: 'a' }, 'A')),
      ),
    )
    expect(tabs()[0].hasAttribute('aria-controls')).toBe(false)
  })
})

describe('Tabs interaction — controlled value', () => {
  it('selection follows the value prop, not internal state', () => {
    const onValueChange = vi.fn()
    render(React.createElement(BasicTabs, { value: 'a', onValueChange }))
    click(tabs()[1])
    // Controlled: the parent did not re-render with a new value, so the
    // selection stays on "a" — but the callback still fires.
    expect(onValueChange).toHaveBeenCalledWith('b')
    expect(panel()?.textContent).toBe('Panel A')
    expect(tabs()[0].getAttribute('aria-selected')).toBe('true')
    expect(tabs()[1].getAttribute('aria-selected')).toBe('false')
  })

  it('re-rendering with a new value moves the selection', () => {
    render(React.createElement(BasicTabs, { value: 'a' }))
    expect(panel()?.textContent).toBe('Panel A')
    render(React.createElement(BasicTabs, { value: 'b' }))
    expect(panel()?.textContent).toBe('Panel B')
    expect(tabs()[1].tabIndex).toBe(0)
  })
})

describe('Tabs interaction — disabled tab', () => {
  function DisabledTabs() {
    return React.createElement(
      Tabs,
      { defaultValue: 'a' },
      React.createElement(
        TabsList,
        null,
        React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
        React.createElement(TabsTrigger, { value: 'b', disabled: true }, 'Tab B'),
      ),
      React.createElement(TabsContent, { value: 'a' }, 'Panel A'),
      React.createElement(TabsContent, { value: 'b' }, 'Panel B'),
    )
  }

  it('renders the disabled attribute on the trigger', () => {
    render(React.createElement(DisabledTabs))
    expect((tabs()[1] as HTMLButtonElement).disabled).toBe(true)
  })

  it('programmatic click on a disabled tab does not select it', () => {
    const onValueChange = vi.fn()
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a', onValueChange },
        React.createElement(
          TabsList,
          null,
          React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
          React.createElement(TabsTrigger, { value: 'b', disabled: true }, 'Tab B'),
        ),
        React.createElement(TabsContent, { value: 'a' }, 'Panel A'),
        React.createElement(TabsContent, { value: 'b' }, 'Panel B'),
      ),
    )
    // jsdom honours the HTML disabled contract: click() on a disabled
    // button is a no-op, so no click event is dispatched at all.
    act(() => {
      ;(tabs()[1] as HTMLButtonElement).click()
    })
    expect(onValueChange).not.toHaveBeenCalled()
    expect(panel()?.textContent).toBe('Panel A')
  })
})

describe('Tabs interaction — keyboard navigation', () => {
  it('forwards keydown events to a consumer-supplied onKeyDown', () => {
    const onKeyDown = vi.fn()
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(
          TabsList,
          null,
          React.createElement(TabsTrigger, { value: 'a', onKeyDown }, 'Tab A'),
        ),
      ),
    )
    const event = keyDown(tabs()[0], 'ArrowRight')
    expect(onKeyDown).toHaveBeenCalledTimes(1)
    expect(event.key).toBe('ArrowRight')
  })

  it('ArrowRight/ArrowLeft move focus and selection, wrapping at the ends', () => {
    render(React.createElement(BasicTabs))
    keyDown(tabs()[0], 'ArrowRight')
    expect(document.activeElement).toBe(tabs()[1])
    expect(panel()?.textContent).toBe('Panel B')
    expect(tabs()[1].tabIndex).toBe(0)
    expect(tabs()[0].tabIndex).toBe(-1)
    keyDown(tabs()[1], 'ArrowLeft')
    keyDown(tabs()[0], 'ArrowLeft')
    expect(document.activeElement).toBe(tabs()[2])
    expect(panel()?.textContent).toBe('Panel C')
  })

  it('Home/End jump to the first/last tab', () => {
    render(React.createElement(BasicTabs))
    keyDown(tabs()[0], 'End')
    expect(panel()?.textContent).toBe('Panel C')
    keyDown(tabs()[2], 'Home')
    expect(panel()?.textContent).toBe('Panel A')
  })

  it('uses ArrowUp/ArrowDown in vertical orientation and ignores ArrowRight', () => {
    render(React.createElement(BasicTabs, { orientation: 'vertical' }))
    keyDown(tabs()[0], 'ArrowRight')
    expect(panel()?.textContent).toBe('Panel A')
    keyDown(tabs()[0], 'ArrowDown')
    expect(panel()?.textContent).toBe('Panel B')
  })

  it('skips disabled tabs', () => {
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(
          TabsList,
          null,
          React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
          React.createElement(TabsTrigger, { value: 'b', disabled: true }, 'Tab B'),
          React.createElement(TabsTrigger, { value: 'c' }, 'Tab C'),
        ),
        React.createElement(TabsContent, { value: 'c' }, 'Panel C'),
      ),
    )
    keyDown(tabs()[0], 'ArrowRight')
    expect(document.activeElement).toBe(tabs()[2])
    expect(panel()?.textContent).toBe('Panel C')
  })

  it('a consumer onKeyDown can preventDefault to opt out', () => {
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(
          TabsList,
          { onKeyDown: (e: React.KeyboardEvent) => e.preventDefault() },
          React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
          React.createElement(TabsTrigger, { value: 'b' }, 'Tab B'),
        ),
        React.createElement(TabsContent, { value: 'a' }, 'Panel A'),
      ),
    )
    keyDown(tabs()[0], 'ArrowRight')
    expect(panel()?.textContent).toBe('Panel A')
  })
})

describe('Tabs interaction — edge cases', () => {
  it('with no defaultValue chooses the first tab that can be chosen, telling nobody', () => {
    const onValueChange = vi.fn()
    render(
      React.createElement(
        Tabs,
        { onValueChange },
        React.createElement(
          TabsList,
          null,
          React.createElement(TabsTrigger, { value: 'a', disabled: true }, 'Tab A'),
          React.createElement(TabsTrigger, { value: 'b' }, 'Tab B'),
        ),
        React.createElement(TabsContent, { value: 'b' }, 'Panel B'),
      ),
    )
    expect(panel()?.textContent).toBe('Panel B')
    expect(tabs().map((tab) => tab.tabIndex)).toEqual([-1, 0])
    expect(onValueChange).not.toHaveBeenCalled()
  })

  it('chooses the first tab also where a component of the app draws the tabs', () => {
    const Triggers = () => React.createElement(TabsTrigger, { value: 'inner' }, 'Inner')
    render(
      React.createElement(
        Tabs,
        null,
        React.createElement(TabsList, null, React.createElement(Triggers)),
        React.createElement(TabsContent, { value: 'inner' }, 'Inner panel'),
      ),
    )
    expect(panel()?.textContent).toBe('Inner panel')
  })

  it('an empty defaultValue chooses none', () => {
    render(React.createElement(BasicTabs, { defaultValue: '' }))
    expect(panel()).toBeNull()
  })

  it('leaves arrows with a modifier to the browser', () => {
    render(React.createElement(BasicTabs))
    const event = new KeyboardEvent('keydown', { key: 'ArrowLeft', altKey: true, bubbles: true, cancelable: true })
    act(() => {
      tabs()[0].dispatchEvent(event)
    })
    expect(event.defaultPrevented).toBe(false)
    expect(panel()?.textContent).toBe('Panel A')
  })

  it('mirrors the arrows where the text runs right to left', () => {
    container.style.direction = 'rtl'
    render(React.createElement(BasicTabs))
    keyDown(tabs()[0], 'ArrowLeft')
    expect(panel()?.textContent).toBe('Panel B')
    keyDown(tabs()[1], 'ArrowRight')
    expect(panel()?.textContent).toBe('Panel A')
  })

  it('a vertical list stands beside its panel', () => {
    render(React.createElement(BasicTabs, { orientation: 'vertical' }))
    expect((container.firstElementChild as HTMLElement).className).toContain('flex')
  })

  it('renders an empty tablist without crashing', () => {
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(TabsList, null),
      ),
    )
    expect(container.querySelector('[role="tablist"]')).toBeTruthy()
    expect(tabs()).toHaveLength(0)
  })

  it('supports many tabs (long list) with independent selection', () => {
    const values = Array.from({ length: 30 }, (_, i) => `tab-${i}`)
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'tab-0' },
        React.createElement(
          TabsList,
          null,
          values.map((v) =>
            React.createElement(TabsTrigger, { key: v, value: v }, `Label ${v}`),
          ),
        ),
        values.map((v) =>
          React.createElement(TabsContent, { key: v, value: v }, `Panel ${v}`),
        ),
      ),
    )
    expect(tabs()).toHaveLength(30)
    click(tabs()[29])
    expect(panel()?.textContent).toBe('Panel tab-29')
    expect(tabs()[29].getAttribute('aria-selected')).toBe('true')
    expect(tabs()[0].getAttribute('aria-selected')).toBe('false')
  })

  it('renders long content in the active panel', () => {
    const longText = 'lorem ipsum '.repeat(200)
    render(
      React.createElement(
        Tabs,
        { defaultValue: 'a' },
        React.createElement(
          TabsList,
          null,
          React.createElement(TabsTrigger, { value: 'a' }, 'Tab A'),
        ),
        React.createElement(TabsContent, { value: 'a' }, longText),
      ),
    )
    expect(panel()?.textContent).toBe(longText)
  })

  it('vertical orientation is reflected on the tablist', () => {
    render(React.createElement(BasicTabs, { orientation: 'vertical' }))
    expect(
      container.querySelector('[role="tablist"]')!.getAttribute('aria-orientation'),
    ).toBe('vertical')
  })

  it('does not steal or trap focus on selection (no focus management in adapter)', () => {
    render(React.createElement(BasicTabs))
    click(tabs()[1])
    // The adapter never calls .focus(); focus stays wherever the browser put
    // it (body in jsdom, since synthetic click does not focus).
    expect(document.activeElement).toBe(document.body)
  })
})
