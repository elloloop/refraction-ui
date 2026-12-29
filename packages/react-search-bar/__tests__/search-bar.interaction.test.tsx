// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { SearchBar, SearchResults, SearchResultItem } from '../src/search-bar.js'

// React 19 expects this flag when running tests outside a browser bundler.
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
  vi.useRealTimers()
})

function render(ui: React.ReactElement) {
  act(() => {
    root.render(ui)
  })
}

function input(): HTMLInputElement {
  const el = container.querySelector('input')
  if (!el) throw new Error('input not rendered')
  return el
}

const nativeValueSetter = Object.getOwnPropertyDescriptor(
  HTMLInputElement.prototype,
  'value',
)!.set!

/** Simulate a user edit: native value + a bubbling input event. */
function setValue(next: string) {
  act(() => {
    nativeValueSetter.call(input(), next)
    input().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

/** Type text one character at a time (one input event per character). */
function typeText(text: string) {
  for (const ch of text) setValue(input().value + ch)
}

function keyDown(key: string) {
  act(() => {
    input().dispatchEvent(
      new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true }),
    )
  })
}

function click(el: Element) {
  act(() => {
    el.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))
  })
}

function clearButton(): HTMLButtonElement | null {
  return container.querySelector('button[aria-label="Clear search"]')
}

function spinner(): Element | null {
  return container.querySelector('[aria-label="Loading"]')
}

function listbox(): HTMLElement | null {
  return container.querySelector('[role="listbox"]')
}

describe('typing', () => {
  it('updates the input value as the user types (uncontrolled)', () => {
    render(React.createElement(SearchBar, null))
    typeText('hey')
    expect(input().value).toBe('hey')
  })

  it('starts from defaultValue when uncontrolled', () => {
    render(React.createElement(SearchBar, { defaultValue: 'seed' }))
    expect(input().value).toBe('seed')
    setValue('seedling')
    expect(input().value).toBe('seedling')
  })

  it('calls onValueChange for every keystroke', () => {
    const onValueChange = vi.fn()
    render(React.createElement(SearchBar, { onValueChange }))
    typeText('ab')
    expect(onValueChange).toHaveBeenCalledTimes(2)
    expect(onValueChange).toHaveBeenNthCalledWith(1, 'a')
    expect(onValueChange).toHaveBeenNthCalledWith(2, 'ab')
  })

  it('keeps the controlled value while reporting changes', () => {
    const onValueChange = vi.fn()
    render(
      React.createElement(SearchBar, { value: 'fixed', onValueChange }),
    )
    setValue('fixedx')
    expect(onValueChange).toHaveBeenCalledWith('fixedx')
    // Controlled: the rendered value does not move without a prop update
    expect(input().value).toBe('fixed')
  })
})

describe('debounce', () => {
  it('cancels a pending search when the component unmounts', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('pending')
    act(() => {
      root.render(null)
    })
    act(() => {
      vi.advanceTimersByTime(1000)
    })
    expect(onSearch).not.toHaveBeenCalled()
    expect(vi.getTimerCount()).toBe(0)
  })

  it('does not call onSearch synchronously while typing', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('query')
    expect(onSearch).not.toHaveBeenCalled()
  })

  it('calls onSearch once with the latest value after the debounce window', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('query')
    act(() => {
      vi.advanceTimersByTime(300)
    })
    expect(onSearch).toHaveBeenCalledTimes(1)
    expect(onSearch).toHaveBeenCalledWith('query')
  })

  it('resets the debounce timer on each keystroke', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('a')
    act(() => {
      vi.advanceTimersByTime(200)
    })
    typeText('b')
    act(() => {
      vi.advanceTimersByTime(299)
    })
    expect(onSearch).not.toHaveBeenCalled()
    act(() => {
      vi.advanceTimersByTime(1)
    })
    expect(onSearch).toHaveBeenCalledTimes(1)
    expect(onSearch).toHaveBeenCalledWith('ab')
  })

  it('honours a custom debounceMs', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch, debounceMs: 500 }))
    typeText('x')
    act(() => {
      vi.advanceTimersByTime(300)
    })
    expect(onSearch).not.toHaveBeenCalled()
    act(() => {
      vi.advanceTimersByTime(200)
    })
    expect(onSearch).toHaveBeenCalledTimes(1)
    expect(onSearch).toHaveBeenCalledWith('x')
  })

  it('does not schedule a search when the input is emptied', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('x')
    setValue('')
    act(() => {
      vi.advanceTimersByTime(1000)
    })
    expect(onSearch).not.toHaveBeenCalled()
  })
})

describe('loading spinner', () => {
  it('shows the spinner while a search is pending and hides it after', () => {
    vi.useFakeTimers()
    render(React.createElement(SearchBar, { onSearch: () => {} }))
    expect(spinner()).toBeNull()
    typeText('a')
    expect(spinner()).not.toBeNull()
    act(() => {
      vi.advanceTimersByTime(300)
    })
    expect(spinner()).toBeNull()
  })

  it('shows the clear button and no spinner while typing without `onSearch`', () => {
    render(<SearchBar onValueChange={() => {}} />)
    typeText('ab')
    expect(spinner()).toBeNull()
    expect(clearButton()).not.toBeNull()
  })

  it('renders the spinner immediately when loading is set', () => {
    render(React.createElement(SearchBar, { loading: true }))
    expect(spinner()).not.toBeNull()
  })
})

describe('clear button', () => {
  it('is hidden while a search is pending and appears once settled', () => {
    vi.useFakeTimers()
    render(React.createElement(SearchBar, { onSearch: () => {} }))
    typeText('a')
    expect(clearButton()).toBeNull()
    act(() => {
      vi.advanceTimersByTime(300)
    })
    expect(clearButton()).not.toBeNull()
  })

  it('clicking it empties the input and notifies onValueChange', () => {
    vi.useFakeTimers()
    const onValueChange = vi.fn()
    render(React.createElement(SearchBar, { onValueChange }))
    typeText('abc')
    act(() => {
      vi.advanceTimersByTime(300)
    })
    click(clearButton()!)
    expect(input().value).toBe('')
    expect(onValueChange).toHaveBeenLastCalledWith('')
  })

  it.each(['disabled', 'readOnly'])('is not there while the bar is %s', (state) => {
    render(React.createElement(SearchBar, { defaultValue: 'abc', [state]: true }))
    expect(clearButton()).toBeNull()
  })

  it('makes way for the spinner while `loading` is on, whenever that starts', () => {
    render(React.createElement(SearchBar, { defaultValue: 'abc' }))
    expect(clearButton()).not.toBeNull()
    render(React.createElement(SearchBar, { defaultValue: 'abc', loading: true }))
    expect(clearButton()).toBeNull()
    expect(document.querySelector('[aria-label="Loading"]')).not.toBeNull()
    render(React.createElement(SearchBar, { defaultValue: 'abc' }))
    expect(clearButton()).not.toBeNull()
  })

  it('clicking it puts the focus back into the input', () => {
    render(React.createElement(SearchBar, { defaultValue: 'abc' }))
    act(() => clearButton()!.focus())
    click(clearButton()!)
    expect(document.activeElement).toBe(input())
  })

  it('clicking it hides the clear button again', () => {
    vi.useFakeTimers()
    render(React.createElement(SearchBar, null))
    typeText('abc')
    act(() => {
      vi.advanceTimersByTime(300)
    })
    click(clearButton()!)
    expect(clearButton()).toBeNull()
  })
})

describe('Escape key', () => {
  it('clears the input and cancels the pending search', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('abc')
    keyDown('Escape')
    expect(input().value).toBe('')
    act(() => {
      vi.advanceTimersByTime(1000)
    })
    expect(onSearch).not.toHaveBeenCalled()
  })

  it('leaves a text that can only be read', () => {
    const onValueChange = vi.fn()
    render(<SearchBar defaultValue="refund" readOnly onValueChange={onValueChange} />)
    keyDown('Escape')
    expect(input().value).toBe('refund')
    expect(onValueChange).not.toHaveBeenCalled()
  })
})

describe('Enter submit', () => {
  it('submits the current value immediately without waiting for the debounce', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('hello')
    keyDown('Enter')
    expect(onSearch).toHaveBeenCalledTimes(1)
    expect(onSearch).toHaveBeenCalledWith('hello')
  })

  it('cancels the pending debounced search on Enter', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('hello')
    keyDown('Enter')
    act(() => {
      vi.advanceTimersByTime(1000)
    })
    expect(onSearch).toHaveBeenCalledTimes(1)
  })

  it('hides the spinner after an Enter submit', () => {
    vi.useFakeTimers()
    const onSearch = vi.fn()
    render(React.createElement(SearchBar, { onSearch }))
    typeText('hello')
    expect(spinner()).not.toBeNull()
    keyDown('Enter')
    expect(spinner()).toBeNull()
  })
})

describe('suggestions', () => {
  function renderWithSuggestions(extraProps: Record<string, unknown> = {}) {
    return render(
      React.createElement(
        SearchBar,
        extraProps,
        React.createElement(
          SearchResults,
          null,
          React.createElement(SearchResultItem, null, 'Apple'),
          React.createElement(SearchResultItem, null, 'Apricot'),
        ),
      ),
    )
  }

  it('renders the results list only once a value is present', () => {
    renderWithSuggestions()
    expect(listbox()).toBeNull()
    typeText('a')
    expect(listbox()).not.toBeNull()
    expect(listbox()!.textContent).toContain('Apple')
    expect(listbox()!.textContent).toContain('Apricot')
  })

  it('opens the results from the bar itself, so they lie right below it', () => {
    renderWithSuggestions({ defaultValue: 'a', className: 'my-search' })
    expect(listbox()!.parentElement).toBe(input().parentElement)
    expect(listbox()!.parentElement!.classList).toContain('my-search')
  })

  it('removes the results list after clearing', () => {
    renderWithSuggestions()
    typeText('a')
    expect(listbox()).not.toBeNull()
    keyDown('Escape')
    expect(listbox()).toBeNull()
  })

  it('suggestion items receive click handlers', () => {
    const onPick = vi.fn()
    render(
      React.createElement(
        SearchBar,
        { defaultValue: 'a' },
        React.createElement(
          SearchResults,
          null,
          React.createElement(SearchResultItem, { onClick: onPick }, 'Apple'),
        ),
      ),
    )
    const item = container.querySelector('[role="option"]')
    expect(item).not.toBeNull()
    click(item!)
    expect(onPick).toHaveBeenCalledTimes(1)
  })

  describe('with the keyboard', () => {
    const highlighted = () => container.querySelector('[role="option"][aria-selected="true"]')
    const named = () => document.getElementById(input().getAttribute('aria-activedescendant') ?? '')

    it('the arrows go through the rows that can be chosen, and the focus stays in the field', () => {
      render(
        React.createElement(
          SearchBar,
          { defaultValue: 'a' },
          React.createElement(
            SearchResults,
            null,
            React.createElement(SearchResultItem, null, 'Apple'),
            React.createElement(SearchResultItem, { 'aria-disabled': true }, 'Avocado'),
            React.createElement(SearchResultItem, { id: 'mine' }, 'Apricot'),
          ),
        ),
      )
      input().focus()
      expect(highlighted()).toBeNull()
      keyDown('ArrowDown')
      expect(highlighted()?.textContent).toBe('Apple')
      expect(highlighted()?.hasAttribute('data-highlighted')).toBe(true)
      expect(named()).toBe(highlighted())
      keyDown('ArrowDown')
      expect(highlighted()?.textContent).toBe('Apricot')
      expect(input().getAttribute('aria-activedescendant')).toBe('mine')
      keyDown('ArrowDown')
      expect(highlighted()?.textContent).toBe('Apple')
      keyDown('ArrowUp')
      expect(highlighted()?.textContent).toBe('Apricot')
      expect(container.querySelectorAll('[aria-selected="true"]')).toHaveLength(1)
      expect(document.activeElement).toBe(input())
    })

    it('Enter picks the highlighted row, and searches when there is none', () => {
      const onSearch = vi.fn()
      const onPick = vi.fn()
      render(
        React.createElement(
          SearchBar,
          { defaultValue: 'a', onSearch },
          React.createElement(
            SearchResults,
            null,
            React.createElement(SearchResultItem, { onClick: onPick }, 'Apple'),
          ),
        ),
      )
      keyDown('ArrowDown')
      keyDown('Enter')
      expect(onPick).toHaveBeenCalledTimes(1)
      expect(onSearch).not.toHaveBeenCalled()
      expect(highlighted()).toBeNull()
      expect(input().hasAttribute('aria-activedescendant')).toBe(false)
      keyDown('Enter')
      expect(onPick).toHaveBeenCalledTimes(1)
      expect(onSearch).toHaveBeenCalledWith('a')
    })

    it('typing on takes the highlight away', () => {
      renderWithSuggestions({ defaultValue: 'a' })
      keyDown('ArrowDown')
      expect(highlighted()).not.toBeNull()
      setValue('ap')
      expect(highlighted()).toBeNull()
      expect(input().hasAttribute('aria-activedescendant')).toBe(false)
    })

    it('leaves a hidden list alone, and a row that hides its list keeps no highlight', () => {
      const onPick = vi.fn(() => {
        listbox()!.hidden = true
      })
      render(
        React.createElement(
          SearchBar,
          { defaultValue: 'a' },
          React.createElement(
            SearchResults,
            null,
            React.createElement(SearchResultItem, { onClick: onPick }, 'Apple'),
          ),
        ),
      )
      keyDown('ArrowDown')
      keyDown('Enter')
      expect(onPick).toHaveBeenCalledTimes(1)
      expect(highlighted()).toBeNull()
      keyDown('ArrowDown')
      expect(highlighted()).toBeNull()
    })

    it("tells the page's own handler first, which can keep a key", () => {
      const onKeyDown = vi.fn((event: React.KeyboardEvent) => event.preventDefault())
      renderWithSuggestions({ defaultValue: 'a', onKeyDown })
      keyDown('ArrowDown')
      expect(onKeyDown).toHaveBeenCalledTimes(1)
      expect(highlighted()).toBeNull()
    })
  })

  it('input aria-controls points at the rendered list id', () => {
    renderWithSuggestions({ defaultValue: 'a' })
    const controls = input().getAttribute('aria-controls')
    expect(controls).toBeTruthy()
    expect(listbox()!.id).toBe(controls)
  })
})

describe('recent searches', () => {
  const recentSearches = ['refund', 'invite']

  function focus() {
    act(() => input().focus())
  }

  const rows = () => Array.from(container.querySelectorAll<HTMLElement>('[role="option"]'))

  it('open while the empty field has the focus, and close with it', () => {
    render(<SearchBar recentSearches={recentSearches} />)
    expect(listbox()).toBeNull()
    focus()
    expect(listbox()!.getAttribute('aria-label')).toBe('Recent searches')
    expect(rows().map((row) => row.textContent)).toEqual(recentSearches)
    expect(input().getAttribute('aria-expanded')).toBe('true')
    expect(input().getAttribute('aria-controls')).toBe(listbox()!.id)
    act(() => input().blur())
    expect(listbox()).toBeNull()
    expect(input().getAttribute('aria-expanded')).toBe('false')
  })

  it('make room for the results once something is typed, and come back when it is gone', () => {
    render(
      <SearchBar recentSearches={recentSearches} recentLabel="Before">
        <SearchResults aria-label="Results">
          <SearchResultItem>Apple</SearchResultItem>
        </SearchResults>
      </SearchBar>,
    )
    focus()
    setValue('a')
    expect(container.querySelectorAll('[role="listbox"]')).toHaveLength(1)
    expect(listbox()!.getAttribute('aria-label')).toBe('Results')
    setValue('')
    expect(listbox()!.getAttribute('aria-label')).toBe('Before')
  })

  it('search again at once when one is chosen', () => {
    const onSearch = vi.fn()
    const onValueChange = vi.fn()
    render(<SearchBar recentSearches={recentSearches} onSearch={onSearch} onValueChange={onValueChange} />)
    focus()
    click(rows()[1])
    expect(input().value).toBe('invite')
    expect(onValueChange).toHaveBeenCalledWith('invite')
    expect(onSearch).toHaveBeenCalledExactlyOnceWith('invite')
    expect(listbox()).toBeNull()
    expect(spinner()).toBeNull()
  })

  it('go through with the arrow keys, and Escape closes them', () => {
    const onSearch = vi.fn()
    render(<SearchBar recentSearches={recentSearches} onSearch={onSearch} />)
    focus()
    keyDown('Escape')
    expect(listbox()).toBeNull()
    keyDown('ArrowDown')
    expect(listbox()).not.toBeNull()
    keyDown('ArrowDown')
    expect(input().getAttribute('aria-activedescendant')).toBe(rows()[0].id)
    keyDown('Enter')
    expect(input().value).toBe('refund')
    expect(onSearch).toHaveBeenCalledExactlyOnceWith('refund')
  })

  it('stay away from a field that cannot be changed', () => {
    render(<SearchBar recentSearches={recentSearches} readOnly />)
    focus()
    expect(listbox()).toBeNull()
  })

  it("leave the page's own handlers in place", () => {
    const onFocus = vi.fn()
    const onBlur = vi.fn()
    render(<SearchBar recentSearches={recentSearches} onFocus={onFocus} onBlur={onBlur} />)
    focus()
    act(() => input().blur())
    expect(onFocus).toHaveBeenCalledTimes(1)
    expect(onBlur).toHaveBeenCalledTimes(1)
  })
})

describe('what the field is to a screen reader', () => {
  const said = () => ['role', 'aria-expanded', 'aria-controls', 'aria-autocomplete'].map((name) => input().getAttribute(name))

  it('is a search field without a list, also once something is typed', () => {
    render(<SearchBar />)
    setValue('a')
    expect(said()).toEqual(['searchbox', null, null, null])
  })

  it('is a combobox as long as it has a list, however deep', () => {
    const List = () => (
      <SearchResults aria-label="Results">
        <SearchResultItem>Apple</SearchResultItem>
      </SearchResults>
    )
    render(<SearchBar defaultValue="a"><List /></SearchBar>)
    expect(said()).toEqual(['combobox', 'true', listbox()!.id, 'list'])
    render(<SearchBar defaultValue="a">{null}</SearchBar>)
    expect(said()).toEqual(['searchbox', null, null, null])
  })

  it('is a closed combobox while something is typed over its recent searches', () => {
    render(<SearchBar recentSearches={['refund']} />)
    setValue('a')
    expect(said()).toEqual(['combobox', 'false', null, 'list'])
  })

  it("can name a list of the page's own", () => {
    render(<SearchBar role="combobox" aria-expanded={false} aria-controls="places" />)
    expect(said()).toEqual(['combobox', 'false', 'places', null])
  })
})

describe('SearchBar without a placeholder', () => {
  it('has one, which names it', () => {
    render(<SearchBar />)
    expect(input().placeholder).toBe('Search...')
  })
})
