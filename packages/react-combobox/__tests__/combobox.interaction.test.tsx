// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, hydrateRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import {
  Combobox,
  ComboboxContent,
  ComboboxEmpty,
  ComboboxField,
  ComboboxInput,
  ComboboxItem,
  ComboboxList,
  ComboboxMatch,
  ComboboxTrigger,
  useComboboxQuery,
  type ComboboxProps,
} from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const topics = [
  { value: 'astronomy', label: 'Astronomy', books: 96 },
  { value: 'botany', label: 'Botany', books: 57, disabled: true },
  { value: 'cooking', label: 'Cooking', books: 318 },
  { value: 'marine biology', label: 'Marine biology', books: 38 },
]

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  vi.useFakeTimers()
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
  vi.restoreAllMocks()
})

const settle = () => act(() => vi.runAllTimers())
const draw = (node: React.ReactNode) => {
  act(() => root.render(node))
  settle()
}

const listbox = () => document.querySelector<HTMLElement>('[role="listbox"]')
const popup = () => listbox()!.parentElement!
const options = () => [...document.querySelectorAll<HTMLElement>('[role="option"]')]
const optionNamed = (label: string) =>
  options().find((option) => option.textContent!.startsWith(label))!
const labels = () => options().map((option) => option.getAttribute('data-value'))
const highlighted = () =>
  document.querySelector('[role="option"][data-highlighted]')?.getAttribute('data-value')
const comboboxes = () => [...document.querySelectorAll<HTMLElement>('[role="combobox"]')]
const field = () => container.querySelector<HTMLInputElement>('input[role="combobox"]')!
const fieldBox = () => field().parentElement!

const press = (key: string, target: Element = document.activeElement!, init: KeyboardEventInit = {}) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => void target.dispatchEvent(event))
  settle()
  return event
}

const type = (text: string, input = document.activeElement as HTMLInputElement) => {
  const setValue = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!
  act(() => {
    setValue.call(input, text)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
  settle()
}

/** What a mouse does: press, move the focus unless prevented, then click. */
const click = (target: HTMLElement) => {
  const down = new MouseEvent('mousedown', { bubbles: true, cancelable: true })
  act(() => void target.dispatchEvent(down))
  if (!down.defaultPrevented) {
    const focusable = target.closest<HTMLElement>('input, button')
    act(() => (focusable ? focusable.focus() : (document.activeElement as HTMLElement).blur()))
  }
  act(() => target.click())
  settle()
}

const rect = (left: number, top: number, width: number, height: number) =>
  ({ left, top, width, height, right: left + width, bottom: top + height }) as DOMRect

function TopicField({ onQuery, ...props }: Partial<ComboboxProps> & { onQuery?: (query: string) => void }) {
  return (
    <Combobox options={topics} {...props}>
      <ComboboxField
        aria-label="Topic"
        placeholder="Search topics"
        onChange={(event) => onQuery?.(event.target.value)}
      />
      <ComboboxContent>
        <ComboboxList>
          {topics.map((topic) => (
            <ComboboxItem key={topic.value} value={topic.value} label={topic.label} disabled={topic.disabled}>
              <ComboboxMatch text={topic.label} />
              <span>{topic.books}</span>
            </ComboboxItem>
          ))}
        </ComboboxList>
        <ComboboxEmpty>No topic matches.</ComboboxEmpty>
      </ComboboxContent>
    </Combobox>
  )
}

describe('ComboboxField', () => {
  it('shows the selected label while closed, and the placeholder without one', () => {
    draw(<TopicField value="cooking" />)
    expect(field().value).toBe('Cooking')
    expect(field().placeholder).toBe('Search topics')
    draw(<TopicField key="other" />)
    expect(field().value).toBe('')
  })

  it('opens and empties once, whether it is clicked or focused', () => {
    const onOpenChange = vi.fn()
    draw(<TopicField value="cooking" onOpenChange={onOpenChange} />)
    click(field())
    expect(field().value).toBe('')
    expect(listbox()).not.toBeNull()
    expect(highlighted()).toBe('cooking')
    expect(document.activeElement).toBe(field())
    press('Escape')
    act(() => field().blur())
    act(() => field().focus())
    expect(listbox()).not.toBeNull()
    expect(onOpenChange.mock.calls).toEqual([[true], [false], [true]])
  })

  it('has the roles and states of an editable combobox with a list', () => {
    draw(<TopicField />)
    expect(comboboxes()).toEqual([field()])
    expect(field().getAttribute('aria-label')).toBe('Topic')
    expect(field().getAttribute('aria-autocomplete')).toBe('list')
    expect(field().getAttribute('aria-expanded')).toBe('false')
    expect(field().hasAttribute('aria-controls')).toBe(false)
    expect(field().hasAttribute('aria-activedescendant')).toBe(false)

    click(field())
    expect(field().getAttribute('aria-expanded')).toBe('true')
    expect(document.getElementById(field().getAttribute('aria-controls')!)).toBe(listbox())
    expect(document.getElementById(listbox()!.getAttribute('aria-labelledby')!)).toBe(field())
    expect(document.getElementById(field().getAttribute('aria-activedescendant')!)).toBe(
      optionNamed('Astronomy'),
    )
    // A value with a space still makes an id that can be referred to.
    press('End')
    expect(field().getAttribute('aria-activedescendant')).not.toMatch(/\s/)
    expect(document.getElementById(field().getAttribute('aria-activedescendant')!)).toBe(
      optionNamed('Marine biology'),
    )
  })

  it('filters by label as you type, and tells the consumer what is typed', () => {
    const onQuery = vi.fn()
    draw(<TopicField onQuery={onQuery} />)
    click(field())
    type('OO')
    expect(field().value).toBe('OO')
    expect(labels()).toEqual(['cooking'])
    expect(highlighted()).toBe('cooking')
    expect(onQuery).toHaveBeenLastCalledWith('OO')
    type('57') // The count on the right is not part of the label.
    expect(labels()).toEqual([])
    expect(popup().textContent).toBe('No topic matches.')
  })

  it('moves with the arrows, Home and End, past what is disabled', () => {
    draw(<TopicField />)
    click(field())
    press('ArrowDown')
    expect(highlighted()).toBe('cooking')
    press('ArrowUp')
    expect(highlighted()).toBe('astronomy')
    press('ArrowUp')
    expect(highlighted()).toBe('marine biology')
    press('ArrowDown')
    expect(highlighted()).toBe('astronomy')
    press('End')
    expect(highlighted()).toBe('marine biology')
    press('Home')
    expect(highlighted()).toBe('astronomy')
    type('zzz')
    press('ArrowDown')
    expect(highlighted()).toBeUndefined()
  })

  it.each(['shiftKey', 'ctrlKey', 'metaKey', 'altKey'])('leaves the arrows, Home and End to the text with %s', (held) => {
    draw(<TopicField />)
    click(field())
    for (const key of ['ArrowDown', 'ArrowUp', 'Home', 'End']) {
      expect(press(key, field(), { [held]: true }).defaultPrevented).toBe(false)
      expect(highlighted()).toBe('astronomy')
    }
    press('Escape')
    // Alt and an arrow open a list everywhere.
    press('ArrowDown', field(), { [held]: true })
    expect(listbox() !== null).toBe(held === 'altKey')
  })

  it('finds an option whatever spaces are around what is typed', () => {
    draw(<TopicField />)
    click(field())
    type(' marine ')
    expect(labels()).toEqual(['marine biology'])
    type('  ')
    expect(labels()).toHaveLength(topics.length)
  })

  it('chooses with Enter, closes, keeps the focus and starts a new search on typing', () => {
    const onValueChange = vi.fn()
    draw(<TopicField onValueChange={onValueChange} />)
    click(field())
    type('cook')
    press('Enter')
    expect(onValueChange.mock.calls).toEqual([['cooking']])
    expect(listbox()).toBeNull()
    expect(document.activeElement).toBe(field())
    expect(field().value).toBe('Cooking')
    // The label is selected, so that the next letter replaces it.
    expect([field().selectionStart, field().selectionEnd]).toEqual([0, 'Cooking'.length])
    type('a')
    expect(field().value).toBe('a')
    expect(labels()).toEqual(['astronomy', 'botany', 'marine biology'])
  })

  it('chooses with a click, without losing the focus', () => {
    const onValueChange = vi.fn()
    const onOpenChange = vi.fn()
    draw(<TopicField onValueChange={onValueChange} onOpenChange={onOpenChange} />)
    click(field())
    click(optionNamed('Botany'))
    expect(onValueChange).not.toHaveBeenCalled()
    expect(listbox()).not.toBeNull()
    click(optionNamed('Astronomy'))
    expect(onValueChange.mock.calls).toEqual([['astronomy']])
    expect(onOpenChange.mock.calls).toEqual([[true], [false]])
    expect(document.activeElement).toBe(field())
    expect(field().value).toBe('Astronomy')
  })

  it.each([
    ['Escape', () => press('Escape')],
    ['Tab', () => press('Tab')],
    ['a press elsewhere', () => click(document.body)],
    ['the focus moving elsewhere', () => act(() => field().blur())],
  ])('brings the label back without changing the value on %s', (_, leave) => {
    const onValueChange = vi.fn()
    const onOpenChange = vi.fn()
    draw(<TopicField value="cooking" onValueChange={onValueChange} onOpenChange={onOpenChange} />)
    click(field())
    type('astro')
    leave()
    expect(listbox()).toBeNull()
    expect(field().value).toBe('Cooking')
    expect(onValueChange).not.toHaveBeenCalled()
    expect(onOpenChange.mock.calls).toEqual([[true], [false]])
    act(() => field().blur())
    click(field())
    expect(field().value).toBe('')
    expect(labels()).toHaveLength(topics.length)
  })

  it('leaves Escape, Enter, Home and End alone while closed, and opens with an arrow', () => {
    draw(<TopicField value="cooking" />)
    click(field())
    expect(press('Escape').defaultPrevented).toBe(true)
    for (const key of ['Escape', 'Enter', 'Home', 'End']) {
      expect(press(key).defaultPrevented).toBe(false)
      expect(listbox()).toBeNull()
    }
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(listbox()).not.toBeNull()
  })

  it('does not submit its form with Enter while the list is open', () => {
    draw(<TopicField />)
    click(field())
    type('zzz')
    expect(press('Enter').defaultPrevented).toBe(true)
    expect(listbox()).not.toBeNull()
  })

  it('leaves the keys to an input method while it composes a word', () => {
    draw(<TopicField />)
    click(field())
    const event = new KeyboardEvent('keydown', { key: 'Enter', bubbles: true, cancelable: true, isComposing: true })
    act(() => void field().dispatchEvent(event))
    expect(event.defaultPrevented).toBe(false)
    expect(listbox()).not.toBeNull()
  })

  it('stays as it was when the window loses the focus and gets it back', () => {
    draw(<TopicField />)
    click(field())
    // The input is still the active element when only the window lost the focus.
    act(() => void field().dispatchEvent(new FocusEvent('focusout', { bubbles: true })))
    expect(listbox()).not.toBeNull()
    press('Escape')
    act(() => void field().dispatchEvent(new FocusEvent('focusout', { bubbles: true })))
    act(() => void field().dispatchEvent(new FocusEvent('focusin', { bubbles: true })))
    expect(listbox()).toBeNull()
  })

  it('stays open when the focus moves into the popup, and does not reopen on the way back', () => {
    draw(
      <Combobox options={topics}>
        <ComboboxField aria-label="Topic" />
        <ComboboxContent>
          <ComboboxList />
          <button type="button">Clear</button>
        </ComboboxContent>
      </Combobox>,
    )
    click(field())
    click(popup().querySelector('button')!)
    expect(document.activeElement!.textContent).toBe('Clear')
    expect(listbox()).not.toBeNull()
    click(optionNamed('Cooking'))
    expect(document.activeElement).toBe(field())
    expect(listbox()).toBeNull()
  })

  it('opens and closes from its chevron', () => {
    draw(<TopicField />)
    const chevron = () => fieldBox().querySelector('svg')! as unknown as HTMLElement
    const pressChevron = () => {
      const down = new MouseEvent('mousedown', { bubbles: true, cancelable: true })
      act(() => void chevron().dispatchEvent(down))
      settle()
      expect(down.defaultPrevented).toBe(true)
    }
    pressChevron()
    expect(document.activeElement).toBe(field())
    expect(listbox()).not.toBeNull()
    pressChevron()
    expect(listbox()).toBeNull()
    expect(document.activeElement).toBe(field())
    pressChevron()
    expect(listbox()).not.toBeNull()
  })

  it('has the sizes of the trigger, and takes a class, an id and a ref', () => {
    const ref = React.createRef<HTMLInputElement>()
    const heights = {
      sm: 'h-[var(--rfr-combobox-height-sm,calc(var(--input-height,2.5rem)-0.5rem))]',
      default: 'h-[var(--rfr-combobox-height,var(--input-height,2.5rem))]',
      lg: 'h-[var(--rfr-combobox-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]',
    } as const
    for (const size of ['sm', 'default', 'lg'] as const) {
      draw(
        <Combobox options={topics}>
          <label htmlFor="topic">Topic</label>
          <ComboboxField ref={ref} id="topic" size={size} className="max-w-xs" />
          <ComboboxContent />
        </Combobox>,
      )
      expect(fieldBox().className).toContain(heights[size])
    }
    expect(fieldBox().className).toContain('max-w-xs')
    expect(ref.current).toBe(field())
    expect(field().labels![0].textContent).toBe('Topic')
    click(field())
    expect(listbox()!.getAttribute('aria-labelledby')).toBe('topic')
    // The field takes the typing, so the default content has no second input.
    expect(comboboxes()).toEqual([field()])
    expect(labels()).toHaveLength(topics.length)
  })

  it.each([
    ['the combobox', <Combobox disabled options={topics}><ComboboxField aria-label="Topic" /><ComboboxContent /></Combobox>],
    ['the field', <Combobox options={topics}><ComboboxField aria-label="Topic" disabled /><ComboboxContent /></Combobox>],
  ])('cannot be opened when %s is disabled', (_, ui) => {
    draw(ui)
    expect(field().disabled).toBe(true)
    expect(fieldBox().hasAttribute('data-disabled')).toBe(true)
    act(() => void fieldBox().dispatchEvent(new MouseEvent('mousedown', { bubbles: true, cancelable: true })))
    settle()
    expect(listbox()).toBeNull()
  })

  it('runs the handlers of the consumer too', () => {
    const calls: string[] = []
    const log = (event: React.SyntheticEvent) => calls.push(event.type)
    draw(
      <Combobox options={topics}>
        <ComboboxField aria-label="Topic" onFocus={log} onClick={log} onKeyDown={log} onChange={log} onBlur={log} />
        <ComboboxContent />
      </Combobox>,
    )
    click(field())
    press('ArrowDown')
    type('a')
    act(() => field().blur())
    expect(calls).toEqual(['focus', 'click', 'keydown', 'change', 'blur'])
  })
})

describe('ComboboxMatch and useComboboxQuery', () => {
  it('marks the letters that match, whatever their case', () => {
    draw(<TopicField />)
    click(field())
    expect(document.querySelector('mark')).toBeNull()
    type('BIO')
    expect([...document.querySelectorAll('mark')].map((mark) => mark.textContent)).toEqual(['bio'])
    expect(optionNamed('Marine biology').textContent).toBe('Marine biology38')
  })

  it('makes them heavier and no more, as the fill belongs to the highlighted row', () => {
    draw(<TopicField />)
    click(field())
    type('bio')
    const row = optionNamed('Marine biology').className
    expect(row).toContain('[--rfr-highlight-text-bg:var(--rfr-menu-match-bg,transparent)]')
    expect(row).toContain('[--rfr-highlight-text-fg:var(--rfr-menu-match-fg,currentColor)]')
    expect(row).toContain('[--rfr-highlight-text-font-weight:var(--rfr-menu-match-font-weight,600)]')
  })

  it('gives what is typed to any part of the combobox', () => {
    const Heading = () => <h3>Results for “{useComboboxQuery()}”</h3>
    draw(
      <Combobox options={topics}>
        <ComboboxField aria-label="Topic" />
        <ComboboxContent><Heading /><ComboboxList /></ComboboxContent>
      </Combobox>,
    )
    click(field())
    type('cook')
    expect(popup().querySelector('h3')!.textContent).toBe('Results for “cook”')
  })
})

describe('Combobox with a trigger', () => {
  const Composed = (props: Partial<ComboboxProps>) => (
    <Combobox {...props}>
      <ComboboxTrigger placeholder="Pick a topic" />
      <ComboboxContent>
        <ComboboxInput placeholder="Search" />
        <ComboboxList>
          <ComboboxItem value="astronomy" label="Astronomy">Astronomy</ComboboxItem>
          <ComboboxItem value="cooking" label="Cooking">Cooking</ComboboxItem>
        </ComboboxList>
        <ComboboxEmpty>Nothing.</ComboboxEmpty>
      </ComboboxContent>
    </Combobox>
  )
  const trigger = () => container.querySelector('button')!

  it('moves the focus to its input, and back to the trigger after a choice or Escape', () => {
    draw(<Composed />)
    click(trigger())
    expect(document.activeElement).toBe(popup().querySelector('input'))
    type('coo')
    expect(labels()).toEqual(['cooking'])
    press('Enter')
    expect(document.activeElement).toBe(trigger())
    click(trigger())
    press('Escape')
    expect(document.activeElement).toBe(trigger())
    expect(listbox()).toBeNull()
  })

  it('chooses once with a key that is held, and does not open again', () => {
    const onValueChange = vi.fn()
    const onOpenChange = vi.fn()
    draw(<Composed onValueChange={onValueChange} onOpenChange={onOpenChange} />)
    act(() => trigger().focus())
    press('Enter')
    expect(press('Enter', document.activeElement!, { repeat: true }).defaultPrevented).toBe(true)
    expect(onValueChange).not.toHaveBeenCalled()
    press('Enter')
    expect(document.activeElement).toBe(trigger())
    expect(press('Enter', trigger(), { repeat: true }).defaultPrevented).toBe(true)
    expect(onValueChange.mock.calls).toEqual([['astronomy']])
    expect(onOpenChange.mock.calls).toEqual([[true], [false]])
  })

  it('keeps showing the chosen label once composed items are gone', () => {
    draw(<Composed />)
    expect(trigger().textContent).toBe('Pick a topic')
    click(trigger())
    click(optionNamed('Cooking'))
    expect(listbox()).toBeNull()
    expect(trigger().textContent).toBe('Cooking')
  })

  it('lists the options in a list without children', () => {
    draw(
      <Combobox options={topics}>
        <ComboboxTrigger />
        <ComboboxContent><ComboboxInput /><ComboboxList /></ComboboxContent>
      </Combobox>,
    )
    click(trigger())
    expect(options().map((option) => option.textContent)).toEqual(topics.map((topic) => topic.label))
    expect(optionNamed('Botany').getAttribute('aria-disabled')).toBe('true')
  })

  it('takes over the markup of the server, open or closed', async () => {
    const ui = (
      <>
        <Composed defaultOpen />
        <TopicField value="cooking" />
      </>
    )
    renderToString(<Composed />) // The server has handled an earlier request.
    const page = document.createElement('div')
    page.innerHTML = renderToString(ui)
    document.body.appendChild(page)
    expect(page.querySelector('[role="listbox"]')).not.toBeNull()
    const errors = vi.spyOn(console, 'error').mockImplementation(() => {})
    const recoverable: unknown[] = []
    let hydrated!: Root
    await act(async () => {
      hydrated = hydrateRoot(page, ui, { onRecoverableError: (error) => recoverable.push(error) })
    })
    expect(errors.mock.calls).toEqual([])
    expect(recoverable).toEqual([])
    // From then on the list hangs from its trigger, out of the page's layout.
    expect(page.querySelector('[role="listbox"]')).toBeNull()
    expect(popup().style.position).toBe('fixed')
    await act(async () => hydrated.unmount())
    page.remove()
  })
})

describe('placement of the list', () => {
  let anchorBox: DOMRect
  let height: number

  /** jsdom has no layout: give the anchor, the frame and the list their boxes. */
  beforeEach(() => {
    anchorBox = rect(100, 50, 200, 36)
    height = 300
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this.style.visibility === 'hidden') return rect(0, 0, window.innerWidth, window.innerHeight)
      return anchorBox
    })
    vi.spyOn(HTMLElement.prototype, 'offsetWidth', 'get').mockReturnValue(120)
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockImplementation(function (this: HTMLElement) {
      const room = parseFloat(this.style.getPropertyValue('--combobox-available-height'))
      return Math.min(height, Number.isNaN(room) ? Infinity : room)
    })
  })

  const Picker = ({ children, ...props }: React.ComponentProps<typeof ComboboxContent>) => (
    <Combobox options={topics}>
      <ComboboxTrigger />
      <ComboboxContent {...props}>{children}</ComboboxContent>
    </Combobox>
  )
  const open = (ui: React.ReactElement) => {
    draw(ui)
    click(container.querySelector<HTMLElement>('[role="combobox"]')!)
  }

  it.each([true, false])('hangs from the trigger with portal=%s', (portal) => {
    open(<Picker portal={portal} align="end" sideOffset={10} />)
    expect(container.contains(popup())).toBe(!portal)
    expect(popup().dataset.side).toBe('bottom')
    expect(popup().style).toMatchObject({
      position: 'fixed',
      top: '96px',
      left: '100px',
      minWidth: '200px',
    })
  })

  it('hangs from the whole box of a field, not from its input', () => {
    draw(<TopicField />)
    vi.mocked(HTMLElement.prototype.getBoundingClientRect).mockImplementation(function (this: HTMLElement) {
      if (this === fieldBox()) return anchorBox
      return rect(0, 0, window.innerWidth, window.innerHeight)
    })
    click(field())
    expect(popup().style).toMatchObject({ top: '90px', left: '100px', minWidth: '200px' })
  })

  it('follows a scroll of the page and a resize, but not a scroll of the list', () => {
    open(<Picker />)
    anchorBox = rect(100, 20, 200, 36)
    act(() => void listbox()!.dispatchEvent(new Event('scroll')))
    expect(popup().style.top).toBe('90px')
    act(() => void document.dispatchEvent(new Event('scroll')))
    expect(popup().style.top).toBe('60px')
    anchorBox = rect(100, 0, 260, 36)
    act(() => void window.dispatchEvent(new Event('resize')))
    expect(popup().style).toMatchObject({ top: '40px', minWidth: '260px' })
  })

  it('follows its anchor when the layout of the page changes', () => {
    const observed = new Map<Element, () => void>()
    vi.stubGlobal('ResizeObserver', class {
      constructor(private readonly callback: () => void) {}
      observe = (element: Element) => observed.set(element, this.callback)
      disconnect = () => observed.clear()
    })
    open(<Picker />)
    expect([...observed.keys()]).toEqual([container.querySelector('button'), popup(), document.body])
    anchorBox = rect(100, 80, 200, 36)
    act(() => observed.get(document.body)!())
    expect(popup().style.top).toBe('120px')
    press('Escape')
    expect(observed.size).toBe(0)
    vi.unstubAllGlobals()
  })

  it('opens above when there is no room below, and stays there while typing makes it shorter', () => {
    anchorBox = rect(100, 600, 200, 36)
    open(<Picker />)
    expect(popup().dataset.side).toBe('top')
    expect(popup().style).toMatchObject({ top: 'auto', bottom: `${window.innerHeight - 596}px` })
    height = 40
    type('cook')
    expect(popup().dataset.side).toBe('top')
    press('Escape')
    click(container.querySelector('button')!)
    expect(popup().dataset.side).toBe('bottom')
  })

  it('stays clear of an on-screen keyboard', () => {
    anchorBox = rect(100, 320, 200, 36)
    const view = Object.assign(new EventTarget(), {
      offsetTop: 0,
      offsetLeft: 0,
      width: window.innerWidth,
      height: window.innerHeight,
    })
    vi.stubGlobal('visualViewport', view)
    open(<Picker />)
    expect(popup().dataset.side).toBe('bottom')
    view.height = 400
    act(() => void view.dispatchEvent(new Event('resize')))
    expect(popup().dataset.side).toBe('top')
    vi.unstubAllGlobals()
  })

  it('moves above when options that arrive later no longer fit below', () => {
    anchorBox = rect(100, 600, 200, 36)
    height = 40
    open(<Picker><p>Loading</p><ComboboxList /></Picker>)
    expect(popup().dataset.side).toBe('bottom')
    height = 300
    draw(<Picker><ComboboxList /></Picker>)
    draw(<Picker><ComboboxList className="p-2" /></Picker>)
    expect(popup().dataset.side).toBe('top')
  })

  it('lets a style of the consumer win', () => {
    open(<Picker style={{ minWidth: 320 }} />)
    expect(popup().style).toMatchObject({ position: 'fixed', minWidth: '320px' })
  })

  it('stays where it is written without a trigger or a field', () => {
    draw(
      <Combobox options={topics} defaultOpen>
        <ComboboxContent portal={false} />
      </Combobox>,
    )
    expect(popup().style.cssText).toBe('')
    expect(popup().hasAttribute('data-side')).toBe(false)
  })
})

describe('scrolling the highlighted option into view', () => {
  const OPTION = 32
  const LIST = 100
  const many = Array.from({ length: 20 }, (_, index) => ({ value: `t${index}`, label: `Topic ${index}` }))
  let scrollIntoView: ReturnType<typeof vi.fn>

  /** Lay the options out one under the other in a list 100px high. */
  beforeEach(() => {
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(LIST)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const index = options().indexOf(this)
      if (index >= 0) return rect(0, index * OPTION - listbox()!.scrollTop, 200, OPTION)
      return rect(0, 0, 200, LIST)
    })
    scrollIntoView = vi.fn()
    HTMLElement.prototype.scrollIntoView = scrollIntoView
    draw(
      <Combobox options={many} defaultValue="t10">
        <ComboboxField aria-label="Topic" />
        <ComboboxContent />
      </Combobox>,
    )
    click(field())
  })

  it('shows the selected option on opening, and what the keys reach', () => {
    expect(listbox()!.scrollTop).toBe(11 * OPTION - LIST)
    press('ArrowDown')
    expect(listbox()!.scrollTop).toBe(12 * OPTION - LIST)
    press('ArrowUp') // Still in view: nothing moves.
    expect(listbox()!.scrollTop).toBe(12 * OPTION - LIST)
    press('Home')
    expect(listbox()!.scrollTop).toBe(0)
    press('End')
    expect(listbox()!.scrollTop).toBe(20 * OPTION - LIST)
  })

  it('scrolls only the list', () => {
    press('End')
    expect(scrollIntoView).not.toHaveBeenCalled()
    expect(document.documentElement.scrollTop).toBe(0)
    expect(popup().scrollTop).toBe(0)
  })

  it('keeps the highlighted option in view when the room gets smaller', () => {
    listbox()!.scrollTop = 0
    act(() => void window.dispatchEvent(new Event('resize')))
    expect(listbox()!.scrollTop).toBe(0)
    vi.stubGlobal('innerHeight', window.innerHeight - 100)
    act(() => void window.dispatchEvent(new Event('resize')))
    expect(listbox()!.scrollTop).toBe(11 * OPTION - LIST)
    vi.unstubAllGlobals()
  })

  /** The pointer is seen over an option, `y` px down the page. */
  const pointAt = (name: string, y: number) =>
    act(
      () =>
        void optionNamed(name).dispatchEvent(
          new MouseEvent('pointermove', { bubbles: true, clientX: 40, clientY: y }),
        ),
    )

  it('does not scroll under the pointer', () => {
    const before = listbox()!.scrollTop
    pointAt('Topic 11', 60)
    pointAt('Topic 11', 61)
    expect(highlighted()).toBe('t11')
    expect(listbox()!.scrollTop).toBe(before)
    press('ArrowDown')
    expect(highlighted()).toBe('t12')
    expect(listbox()!.scrollTop).toBe(13 * OPTION - LIST)
  })

  it('leaves the highlight to the keys while the pointer lies still', () => {
    // Safari repeats the event for a pointer at rest whenever the list moves.
    pointAt('Topic 8', 60)
    expect(highlighted()).toBe('t10')
    press('ArrowDown')
    pointAt('Topic 9', 60)
    expect(highlighted()).toBe('t11')
    pointAt('Topic 9', 61)
    expect(highlighted()).toBe('t9')
  })

  it('does not take a pointer that moved while the list was closed as moving', () => {
    pointAt('Topic 8', 60)
    press('Escape')
    click(field())
    pointAt('Topic 7', 90)
    expect(highlighted()).toBe('t10')
  })

  it('keeps the highlighted option in view while typing moves it', () => {
    press('End')
    type('Topic 1')
    expect(highlighted()).toBe('t19')
    const { top, bottom } = optionNamed('Topic 19').getBoundingClientRect()
    expect(top).toBeGreaterThanOrEqual(0)
    expect(bottom).toBeLessThanOrEqual(LIST)
  })
})

describe('the chosen option', () => {
  const checks = () => options().filter((option) => option.querySelector('svg[aria-hidden="true"]'))

  it('is the only one with a check, and has no fill of its own', () => {
    draw(<TopicField value="cooking" defaultOpen />)
    expect(checks().map((option) => option.getAttribute('data-value'))).toEqual(['cooking'])
    const other = optionNamed('Marine biology').className.split(' ')
    const added = optionNamed('Cooking').className.split(' ').filter((name) => !other.includes(name))
    expect(added).toEqual(['font-medium'])
  })

  it('keeps its accessible name: the check says nothing', () => {
    draw(<TopicField value="cooking" defaultOpen />)
    expect(optionNamed('Cooking').textContent).toBe('Cooking318')
  })
})

describe('combobox from right to left', () => {
  it.each([
    ['rtl', 'rtl'],
    ['ltr', null],
  ])('gives the portalled list the direction %s of its trigger', (direction, expected) => {
    draw(
      <Combobox options={topics} defaultOpen>
        <ComboboxTrigger aria-label="Topic" style={{ direction: direction as 'ltr' | 'rtl' }} />
        <ComboboxContent />
      </Combobox>,
    )
    expect(popup().getAttribute('dir')).toBe(expected)
  })
})

describe('an option too long for its row', () => {
  it('stays on one line, ending in an ellipsis', () => {
    draw(
      <Combobox defaultOpen>
        <ComboboxContent>
          <ComboboxList>
            <ComboboxItem value="long" label="A very long topic">A very long topic</ComboboxItem>
          </ComboboxList>
        </ComboboxContent>
      </Combobox>,
    )
    expect(optionNamed('A very long topic').querySelector('span.truncate')?.textContent).toBe('A very long topic')
  })
})
