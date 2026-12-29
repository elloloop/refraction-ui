// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import {
  RefractionComposer,
  type ComposerAPI,
  type ComposerDraft,
  type ComposerDraftStore,
  type ComposerSubmission,
  type ComposerTrigger,
} from '../src/index.js'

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
  vi.useRealTimers()
})

function render(ui: React.ReactElement) {
  act(() => {
    root.render(ui)
  })
}

function textarea(): HTMLTextAreaElement {
  const el = container.querySelector('textarea')
  if (!el) throw new Error('textarea not rendered')
  return el
}

const nativeValueSetter = Object.getOwnPropertyDescriptor(
  HTMLTextAreaElement.prototype,
  'value',
)!.set!

/** Simulate a user edit: native value + caret + a bubbling input event. */
function setValue(el: HTMLTextAreaElement, next: string, caret: number = next.length) {
  act(() => {
    nativeValueSetter.call(el, next)
    el.setSelectionRange(caret, caret)
    el.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

/** Append text one character at a time (one input event per character). */
function typeText(el: HTMLTextAreaElement, text: string) {
  for (const ch of text) setValue(el, el.value + ch)
}

function keyDown(el: HTMLElement, key: string, init: KeyboardEventInit = {}): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function fireComposition(el: HTMLElement, type: 'compositionstart' | 'compositionend') {
  act(() => {
    el.dispatchEvent(new Event(type, { bubbles: true }))
  })
}

function firePaste(el: HTMLElement, data: { text?: string; files?: File[] }): Event {
  const event = new Event('paste', { bubbles: true, cancelable: true })
  Object.defineProperty(event, 'clipboardData', {
    value: {
      files: data.files ?? [],
      getData: (type: string) => (type === 'text/plain' ? (data.text ?? '') : ''),
      setData: () => undefined,
    },
  })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function fireDrag(
  el: HTMLElement,
  type: 'dragover' | 'dragleave' | 'drop',
  data: { text?: string; files?: File[] } = {},
): Event {
  const event = new Event(type, { bubbles: true, cancelable: true })
  Object.defineProperty(event, 'dataTransfer', {
    value: {
      files: data.files ?? [],
      types: data.files?.length ? ['Files'] : data.text !== undefined ? ['text/plain'] : [],
      getData: (t: string) => (t === 'text/plain' ? (data.text ?? '') : ''),
    },
  })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

const PEOPLE = [
  { id: 'u1', display: 'Alice Chen', subtitle: 'Design' },
  { id: 'u2', display: 'Alan Turing', subtitle: 'Engineering' },
  { id: 'u3', display: 'Bob Marley', subtitle: 'Support' },
]

const mentionTrigger: ComposerTrigger = {
  id: 'mention',
  symbol: '@',
  resolve: (query) =>
    PEOPLE.filter((p) => p.display.toLowerCase().startsWith(query.toLowerCase())),
}

const options = () => Array.from(container.querySelectorAll<HTMLElement>('[role="option"]'))

describe('RefractionComposer (interaction, jsdom)', () => {
  it('H1 typing updates the value and fires onChange once per input event', () => {
    const onChange = vi.fn()
    render(<RefractionComposer onChange={onChange} />)
    typeText(textarea(), 'ab')
    expect(textarea().value).toBe('ab')
    expect(onChange).toHaveBeenCalledTimes(2)
    expect(onChange).toHaveBeenNthCalledWith(1, 'a')
    expect(onChange).toHaveBeenNthCalledWith(2, 'ab')
  })

  it('submits the staged attachments when the host draws them (attachmentTray false)', () => {
    const onSubmit = vi.fn<(s: ComposerSubmission) => void>()
    render(
      <RefractionComposer
        attachmentTray={false}
        initialAttachments={[{ kind: 'file', name: 'report.pdf', sizeBytes: 1024 }]}
        onSubmit={onSubmit}
      />,
    )
    const el = textarea()
    typeText(el, 'see attached')
    keyDown(el, 'Enter')
    expect(onSubmit).toHaveBeenCalledTimes(1)
    expect(onSubmit.mock.calls[0][0].attachments.map((a) => a.name)).toEqual(['report.pdf'])
  })

  describe('preview links of pasted files when the host draws the chips', () => {
    let made: string[]
    let released: string[]
    const original = { create: URL.createObjectURL, revoke: URL.revokeObjectURL }

    beforeEach(() => {
      made = []
      released = []
      URL.createObjectURL = (() => {
        const link = `blob:preview-${made.length + 1}`
        made.push(link)
        return link
      }) as typeof URL.createObjectURL
      URL.revokeObjectURL = ((link: string) => {
        released.push(link)
      }) as typeof URL.revokeObjectURL
    })

    afterEach(() => {
      URL.createObjectURL = original.create
      URL.revokeObjectURL = original.revoke
    })

    function hostComposer(onSubmit?: (s: ComposerSubmission) => void) {
      const apiRef = React.createRef<ComposerAPI>()
      render(<RefractionComposer attachmentTray={false} apiRef={apiRef} onSubmit={onSubmit} />)
      firePaste(textarea(), {
        files: [
          new File(['a'], 'a.png', { type: 'image/png' }),
          new File(['b'], 'b.png', { type: 'image/png' }),
        ],
      })
      const api = apiRef.current
      if (api === null) throw new Error('apiRef not set')
      return api
    }

    it('releases the link of a file the host removes through apiRef, and only that one', () => {
      const api = hostComposer()
      const [first] = api.getState().attachments
      act(() => api.removeAttachment(first!.id))
      expect(released).toEqual(['blob:preview-1'])
      expect(api.getState().attachments.map((a) => a.name)).toEqual(['b.png'])
    })

    it('releases every staged link on reset, and a removed one only once', () => {
      const api = hostComposer()
      const [first] = api.getState().attachments
      act(() => api.removeAttachment(first!.id))
      act(() => api.reset())
      expect(released).toEqual(['blob:preview-1', 'blob:preview-2'])
    })

    it('releases staged links when the composer unmounts', () => {
      hostComposer()
      act(() => root.unmount())
      root = createRoot(container)
      expect(released.sort()).toEqual(['blob:preview-1', 'blob:preview-2'])
    })

    it('keeps the links of submitted files: they go to the host with the submission', () => {
      const onSubmit = vi.fn<(s: ComposerSubmission) => void>()
      hostComposer(onSubmit)
      typeText(textarea(), 'see attached')
      keyDown(textarea(), 'Enter')
      expect(onSubmit.mock.calls[0]![0].attachments.map((a) => a.previewUrl)).toEqual([
        'blob:preview-1',
        'blob:preview-2',
      ])
      act(() => root.unmount())
      root = createRoot(container)
      expect(released).toEqual([])
    })

    it('leaves a host’s own link alone: it added it, so it releases it', () => {
      const api = hostComposer()
      let id: string | null = null
      act(() => {
        id = api.addAttachment({ kind: 'image', name: 'mine.png', previewUrl: 'blob:host-own' })
      })
      act(() => api.removeAttachment(id!))
      expect(released).toEqual([])
    })
  })

  it('H2 Enter submits (payload + clear); Shift+Enter stays a newline; whitespace-only is a guarded no-op', () => {
    const onSubmit = vi.fn<(s: ComposerSubmission) => void>()
    render(<RefractionComposer onSubmit={onSubmit} />)
    const el = textarea()

    typeText(el, 'hi')
    const enter = keyDown(el, 'Enter')
    expect(enter.defaultPrevented).toBe(true)
    expect(onSubmit).toHaveBeenCalledTimes(1)
    expect(onSubmit.mock.calls[0][0].plainText).toBe('hi')
    expect(el.value).toBe('')

    typeText(el, 'line one')
    const shiftEnter = keyDown(el, 'Enter', { shiftKey: true })
    expect(shiftEnter.defaultPrevented).toBe(false)
    expect(onSubmit).toHaveBeenCalledTimes(1)

    setValue(el, '   ')
    const blankEnter = keyDown(el, 'Enter')
    expect(blankEnter.defaultPrevented).toBe(true)
    expect(onSubmit).toHaveBeenCalledTimes(1)
    expect(el.value).toBe('   ')
  })

  it('H3 Enter during IME composition never submits; compositionend restores it', () => {
    const onSubmit = vi.fn()
    render(<RefractionComposer onSubmit={onSubmit} />)
    const el = textarea()

    typeText(el, 'nihao')
    fireComposition(el, 'compositionstart')
    const composedEnter = keyDown(el, 'Enter')
    expect(composedEnter.defaultPrevented).toBe(false)
    expect(onSubmit).not.toHaveBeenCalled()

    fireComposition(el, 'compositionend')
    keyDown(el, 'Enter')
    expect(onSubmit).toHaveBeenCalledTimes(1)
  })

  it('H4 "@" opens the listbox, arrows track aria-activedescendant, Enter commits a token without submitting', () => {
    const onSubmit = vi.fn()
    render(<RefractionComposer id="cmp" triggers={[mentionTrigger]} onSubmit={onSubmit} />)
    const el = textarea()

    setValue(el, '@')
    expect(container.querySelector('[role="listbox"]')).not.toBeNull()
    expect(options().length).toBe(3)
    expect(el.getAttribute('aria-expanded')).toBe('true')
    expect(el.getAttribute('aria-activedescendant')).toBe('cmp-option-0')

    keyDown(el, 'ArrowDown')
    expect(el.getAttribute('aria-activedescendant')).toBe('cmp-option-1')
    keyDown(el, 'ArrowUp')
    expect(el.getAttribute('aria-activedescendant')).toBe('cmp-option-0')

    keyDown(el, 'ArrowDown')
    keyDown(el, 'Enter')
    expect(el.value).toBe('@Alan Turing')
    expect(container.querySelector('[data-token]')?.textContent).toBe('@Alan Turing')
    expect(container.querySelector('[role="listbox"]')).toBeNull()
    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('H5 Escape closes the menu keeping text; further typing does not reopen the occurrence', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} />)
    const el = textarea()

    setValue(el, '@a')
    expect(container.querySelector('[role="listbox"]')).not.toBeNull()
    keyDown(el, 'Escape')
    expect(container.querySelector('[role="listbox"]')).toBeNull()
    expect(el.value).toBe('@a')

    typeText(el, 'l')
    expect(el.value).toBe('@al')
    expect(container.querySelector('[role="listbox"]')).toBeNull()
  })

  it('H5b suggestion menu flips to the side of the pill with more viewport space', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} />)
    const form = container.querySelector('[role="form"]') as HTMLElement
    const rectFor = (top: number, bottom: number) =>
      ({
        top,
        bottom,
        left: 0,
        right: 320,
        width: 320,
        height: bottom - top,
        x: 0,
        y: top,
        toJSON: () => ({}),
      }) as DOMRect
    const spy = vi.spyOn(form, 'getBoundingClientRect')
    const el = textarea()

    // jsdom viewport is 768px tall: little room above → menu opens below.
    spy.mockReturnValue(rectFor(20, 60))
    setValue(el, '@')
    const below = container.querySelector('[role="listbox"]') as HTMLElement
    expect(below.className).toContain('top-full')
    expect(below.className).not.toContain('bottom-full')
    expect(below.style.maxHeight).not.toBe('')

    // Plenty of room above → menu opens above (fresh occurrence).
    keyDown(el, 'Escape')
    spy.mockReturnValue(rectFor(700, 740))
    setValue(el, '')
    setValue(el, '@a')
    const above = container.querySelector('[role="listbox"]') as HTMLElement
    expect(above.className).toContain('bottom-full')
    expect(above.className).not.toContain('top-full')

    spy.mockRestore()
  })

  it('every match is in the list, past the rows that show at once', () => {
    const many: ComposerTrigger = {
      ...mentionTrigger,
      maxVisibleResults: 2,
    }
    render(<RefractionComposer triggers={[many]} />)
    const el = textarea()
    act(() => el.focus())
    setValue(el, '@')
    expect(options()).toHaveLength(PEOPLE.length)
    const list = container.querySelector<HTMLElement>('[role="listbox"]')!
    expect(list.style.overflowY).toBe('auto')
  })

  it('H6 clicking an option commits it; row mousedown is prevented so the textarea keeps focus', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} />)
    const el = textarea()
    act(() => el.focus())

    setValue(el, '@')
    const row = options()[0]
    const mouseDown = new MouseEvent('mousedown', { bubbles: true, cancelable: true })
    act(() => {
      row.dispatchEvent(mouseDown)
    })
    expect(mouseDown.defaultPrevented).toBe(true)

    act(() => {
      row.dispatchEvent(new MouseEvent('click', { bubbles: true }))
    })
    expect(el.value).toBe('@Alice Chen')
    expect(container.querySelector('[role="listbox"]')).toBeNull()
    expect(document.activeElement).toBe(el)
  })

  it('H7 backspace after a committed token removes the whole token atomically', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} />)
    const el = textarea()

    setValue(el, '@')
    keyDown(el, 'Enter')
    expect(el.value).toBe('@Alice Chen')

    // A single backspace reports value minus one char; the core expands the
    // deletion over the whole token.
    setValue(el, '@Alice Che', 10)
    expect(el.value).toBe('')
    expect(container.querySelector('[data-token]')).toBeNull()
  })

  it('H8 over-limit paste clamps with a trimmed notice; pasted image files become attachments', () => {
    const onAttachmentAdd = vi.fn()
    render(<RefractionComposer maxLength={10} onAttachmentAdd={onAttachmentAdd} />)
    const el = textarea()

    firePaste(el, { text: 'this is far too long to fit' })
    expect(el.value).toBe('this is fa')
    expect(container.querySelector('[role="status"]')?.textContent).toContain('trimmed')

    const file = new File(['x'], 'pic.png', { type: 'image/png' })
    firePaste(el, { files: [file] })
    expect(onAttachmentAdd).toHaveBeenCalledTimes(1)
    expect(onAttachmentAdd.mock.calls[0][0]).toMatchObject({ kind: 'image', name: 'pic.png' })
    expect(container.textContent).toContain('pic.png')
    // An image-only paste leaves text and selection unchanged.
    expect(el.value).toBe('this is fa')
  })

  it('H9 drop adds an attachment chip; drag-over sets the highlight and drag-leave clears it', () => {
    render(<RefractionComposer />)
    const surface = () => container.querySelector<HTMLElement>('[role="form"] > div:last-of-type')
    const rootEl = container.querySelector<HTMLElement>('[role="form"]')!
    const file = new File(['x'], 'notes.txt', { type: 'text/plain' })

    const over = fireDrag(rootEl, 'dragover', { files: [file] })
    expect(over.defaultPrevented).toBe(true)
    expect(container.querySelector('[data-dragover]')).not.toBeNull()

    fireDrag(rootEl, 'dragleave')
    expect(container.querySelector('[data-dragover]')).toBeNull()

    fireDrag(rootEl, 'drop', { files: [file] })
    expect(container.querySelector('[data-dragover]')).toBeNull()
    expect(container.textContent).toContain('notes.txt')
    expect(surface()).not.toBeNull()
  })

  it('H10 auto-grow contract: rows=minLines, capped max-height, internal scroll (style-level — jsdom cannot measure)', () => {
    render(<RefractionComposer minLines={2} maxLines={5} />)
    const el = textarea()
    expect(el.rows).toBe(2)
    expect(el.style.maxHeight).toBe('calc(7.5em + 1.5rem)')
    expect(el.className).toContain('overflow-y-auto')

    const mirror = container.querySelector<HTMLElement>('[aria-hidden="true"].pointer-events-none')
    expect(mirror).not.toBeNull()
    expect(mirror!.style.minHeight).toBe('calc(3em + 1.5rem)')
    expect(mirror!.style.maxHeight).toBe('calc(7.5em + 1.5rem)')
  })

  it('H11 busy swaps send for stop, click fires onStop, and Enter does not submit', () => {
    const onStop = vi.fn()
    const onSubmit = vi.fn()
    render(<RefractionComposer busy onStop={onStop} onSubmit={onSubmit} />)
    const el = textarea()

    const stop = container.querySelector<HTMLButtonElement>('button[aria-label="Stop"]')
    expect(stop).not.toBeNull()
    expect(container.querySelector('button[aria-label="Send"]')).toBeNull()

    act(() => {
      stop!.dispatchEvent(new MouseEvent('click', { bubbles: true }))
    })
    expect(onStop).toHaveBeenCalledTimes(1)

    typeText(el, 'hello')
    const enter = keyDown(el, 'Enter')
    expect(enter.defaultPrevented).toBe(true)
    expect(onSubmit).not.toHaveBeenCalled()
    expect(el.value).toBe('hello')
  })

  it('H12 ArrowUp on empty requests edit-last; beginEdit populates and Escape cancels via onEditCancel', () => {
    const onEditLastRequested = vi.fn()
    const onEditCancel = vi.fn()
    const apiRef = React.createRef<ComposerAPI>()
    render(
      <RefractionComposer
        apiRef={apiRef}
        onEditLastRequested={onEditLastRequested}
        onEditCancel={onEditCancel}
      />,
    )
    const el = textarea()

    keyDown(el, 'ArrowUp')
    expect(onEditLastRequested).toHaveBeenCalledTimes(1)

    act(() => {
      apiRef.current!.beginEdit({ value: 'original message', messageId: 'm1' })
    })
    expect(el.value).toBe('original message')
    expect(container.textContent).toContain('Editing message')

    keyDown(el, 'Escape')
    expect(onEditCancel).toHaveBeenCalledTimes(1)
    expect(el.value).toBe('')
    expect(container.textContent).not.toContain('Editing message')
  })

  it('H13 focus stays in the field after send and after a menu commit', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} onSubmit={() => undefined} />)
    const el = textarea()
    act(() => el.focus())

    typeText(el, 'hi')
    keyDown(el, 'Enter')
    expect(document.activeElement).toBe(el)

    setValue(el, '@')
    keyDown(el, 'Enter')
    expect(el.value).toBe('@Alice Chen')
    expect(document.activeElement).toBe(el)
  })

  it('H14 counter appears at ≤20% remaining, flags over-limit, and over-budget disables send', () => {
    render(<RefractionComposer maxLength={10} />)
    const el = textarea()
    const counter = () => container.querySelector<HTMLElement>('[class*="tabular-nums"]')

    typeText(el, 'abcdefg')
    expect(counter()).toBeNull()

    typeText(el, 'h')
    expect(counter()).not.toBeNull()
    expect(counter()!.textContent).toBe('2 characters remaining')

    typeText(el, 'ij')
    expect(counter()!.textContent).toBe('0 characters remaining')
    expect(counter()!.className).toContain('text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]')

    // A prefilled value over the budget disables send outright.
    act(() => {
      root.unmount()
    })
    root = createRoot(container)
    render(<RefractionComposer maxLength={10} defaultValue="123456789012" />)
    const send = container.querySelector<HTMLButtonElement>('button[aria-label="Send"]')
    expect(send!.disabled).toBe(true)
    expect(container.querySelector('[class*="tabular-nums"]')!.textContent).toBe(
      '-2 characters remaining',
    )
  })

  it('H15 drafts: unmount/remount with the same store and key restores the text', () => {
    vi.useFakeTimers()
    const backing = new Map<string, ComposerDraft>()
    const draftStore: ComposerDraftStore = {
      read: (key) => backing.get(key) ?? null,
      write: (key, draft) => backing.set(key, draft),
      clear: (key) => backing.delete(key),
    }

    render(<RefractionComposer draftStore={draftStore} draftKey="room-1" />)
    typeText(textarea(), 'draft text')
    act(() => {
      vi.advanceTimersByTime(500)
    })
    expect(backing.get('room-1')?.value).toBe('draft text')

    act(() => {
      root.unmount()
    })
    root = createRoot(container)
    render(<RefractionComposer draftStore={draftStore} draftKey="room-1" />)
    expect(textarea().value).toBe('draft text')
  })

  it('H16 controlled value wins (snap-back when the parent ignores edits); uncontrolled defaultValue works', () => {
    // Echoing controlled parent
    const spy = vi.fn()
    function Controlled() {
      const [value, setValueState] = React.useState('start')
      return (
        <RefractionComposer
          value={value}
          onChange={(next) => {
            spy(next)
            setValueState(next)
          }}
        />
      )
    }
    render(<Controlled />)
    expect(textarea().value).toBe('start')
    setValue(textarea(), 'start!')
    expect(spy).toHaveBeenCalledWith('start!')
    expect(textarea().value).toBe('start!')

    // Fixed controlled value: edits are reported, then snapped back.
    act(() => {
      root.unmount()
    })
    root = createRoot(container)
    const fixedSpy = vi.fn()
    render(<RefractionComposer value="fixed" onChange={fixedSpy} />)
    setValue(textarea(), 'fixedX')
    expect(fixedSpy).toHaveBeenCalledWith('fixedX')
    expect(textarea().value).toBe('fixed')

    // Uncontrolled defaultValue
    act(() => {
      root.unmount()
    })
    root = createRoot(container)
    render(<RefractionComposer defaultValue="hello" />)
    expect(textarea().value).toBe('hello')
  })
})


describe('keyboard Unicode artwork mirror', () => {
  it('keeps canonical UTF-16 value and selection, including unsupported graphemes', () => {
    const value = 'A🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣ 👍🏽 ✈︎'
    render(<RefractionComposer defaultValue={value} emojiArtwork />)
    const field = textarea()
    expect(field.value).toBe(value)
    expect(field.style.webkitTextFillColor).toBe('transparent')
    expect(container.querySelectorAll('[data-rfr-composer-mirror] img')).toHaveLength(4)
    act(() => field.setSelectionRange(1, 3))
    expect(field.value.slice(field.selectionStart, field.selectionEnd)).toBe('🔥')
  })
  it('returns the whole field to native rendering during IME composition', () => {
    render(<RefractionComposer defaultValue="Typing 🔥" emojiArtwork />)
    const field = textarea()
    fireComposition(field, 'compositionstart')
    expect(field.style.webkitTextFillColor).toBe('')
    expect(container.querySelectorAll('[data-rfr-composer-mirror] img')).toHaveLength(0)
    setValue(field, 'Typing 🔥 日本')
    fireComposition(field, 'compositionend')
    expect(field.value).toBe('Typing 🔥 日本')
    expect(field.style.webkitTextFillColor).toBe('transparent')
    expect(container.querySelectorAll('[data-rfr-composer-mirror] img')).toHaveLength(1)
  })
  it('keeps native text when artwork is disabled or the whole sequence is unsupported', () => {
    render(<RefractionComposer defaultValue="🔥" emojiArtwork={false} />)
    expect(textarea().style.webkitTextFillColor).toBe('')
    expect(container.querySelector('img')).toBeNull()
    render(<RefractionComposer value="👍🏽 ✈︎ 🔥‍🦄" />)
    expect(textarea().value).toBe('👍🏽 ✈︎ 🔥‍🦄')
    expect(textarea().style.webkitTextFillColor).toBe('')
  })
})

it('keeps private draft artwork opt-in', () => {
  render(<RefractionComposer defaultValue="Private 🔥" />)
  expect(textarea().value).toBe('Private 🔥')
  expect(textarea().style.webkitTextFillColor).toBe('')
  expect(container.querySelector('img')).toBeNull()
})

describe('clipboard image handoff', () => {
  it('delivers original PNG/JPEG files in order, replaces selected mixed text once, and never submits', () => {
    const images = vi.fn()
    const submit = vi.fn()
    const change = vi.fn()
    render(<RefractionComposer defaultValue="before selected after" onImagesPasted={images} onSubmit={submit} onChange={change} />)
    const el = textarea()
    act(() => { el.focus(); el.setSelectionRange(7, 15) })
    const png = new File(['png'], 'fixture.png', { type: 'image/png' })
    const jpeg = new File(['jpeg'], 'fixture.jpg', { type: 'image/jpeg' })
    firePaste(el, { text: 'mixed', files: [png, new File(['gif'], 'skip.gif', { type: 'image/gif' }), jpeg] })
    expect(el.value).toBe('before mixed after')
    expect(el.selectionStart).toBe(12)
    expect(el.selectionEnd).toBe(12)
    expect(change).toHaveBeenCalledExactlyOnceWith('before mixed after')
    expect(images).toHaveBeenCalledExactlyOnceWith([png, jpeg])
    expect(images.mock.calls[0][0][0]).toBe(png)
    expect(submit).not.toHaveBeenCalled()
    expect(container.textContent).not.toContain('fixture.png')
  })

  it('preserves selection for image-only paste and ignores unsupported images', () => {
    const images = vi.fn()
    render(<RefractionComposer defaultValue="draft" onImagesPasted={images} />)
    const el = textarea()
    act(() => { el.focus(); el.setSelectionRange(1, 4) })
    firePaste(el, { files: [new File(['png'], 'fixture.png', { type: 'image/png' })] })
    expect(el.value).toBe('draft')
    expect([el.selectionStart, el.selectionEnd]).toEqual([1, 4])
    firePaste(el, { files: [new File(['gif'], 'skip.gif', { type: 'image/gif' })] })
    expect(images).toHaveBeenCalledTimes(1)
  })

  it('rejects invalid batches atomically with visible, localized feedback', () => {
    const images = vi.fn()
    const error = vi.fn()
    render(<RefractionComposer defaultValue="draft" onImagesPasted={images} maxAttachmentSizeBytes={3} onPasteError={error} strings={{ pasteFailedNotice: 'Fixture paste failed' }} />)
    const el = textarea()
    act(() => { el.focus(); el.setSelectionRange(1, 4) })
    firePaste(el, { text: 'replacement', files: [new File(['ok'], 'ok.png', { type: 'image/png' }), new File(['large'], 'large.png', { type: 'image/png' })] })
    expect(el.value).toBe('draft')
    expect([el.selectionStart, el.selectionEnd]).toEqual([1, 4])
    expect(images).not.toHaveBeenCalled()
    expect(error).toHaveBeenCalledTimes(1)
    expect(container.querySelector('[role="alert"]')?.textContent).toBe('Fixture paste failed')
  })

  it.each(['disabled', 'readOnly'] as const)('does not process clipboard while %s', flag => {
    const images = vi.fn()
    render(<RefractionComposer defaultValue="draft" {...{ [flag]: true }} onImagesPasted={images} />)
    firePaste(textarea(), { text: 'replacement', files: [new File(['png'], 'fixture.png', { type: 'image/png' })] })
    expect(textarea().value).toBe('draft')
    expect(images).not.toHaveBeenCalled()
  })

  it('busy still allows plain-text paste while preventing submit', () => {
    const submit = vi.fn()
    render(<RefractionComposer busy onSubmit={submit} />)
    firePaste(textarea(), { text: 'next prompt' })
    expect(textarea().value).toBe('next prompt')
    keyDown(textarea(), 'Enter')
    expect(submit).not.toHaveBeenCalled()
  })

  it('busy permits opted-in mixed image paste without submitting', () => {
    const images = vi.fn()
    const submit = vi.fn()
    render(<RefractionComposer busy onImagesPasted={images} onSubmit={submit} />)
    const file = new File(['png'], 'fixture.png', { type: 'image/png' })
    firePaste(textarea(), { text: 'next prompt', files: [file] })
    expect(textarea().value).toBe('next prompt')
    expect(images).toHaveBeenCalledExactlyOnceWith([file])
    expect(submit).not.toHaveBeenCalled()
  })

  it('legacy file staging preserves the draft and exposes the raw file to uploaders', () => {
    const add = vi.fn()
    render(<RefractionComposer defaultValue="draft" onAttachmentAdd={add} />)
    const file = new File(['png'], 'fixture.png', { type: 'image/png' })
    firePaste(textarea(), { text: 'fixture.png', files: [file] })
    expect(textarea().value).toBe('draft')
    expect(add.mock.calls[0][1]).toBe(file)
    expect(container.textContent).toContain('fixture.png')
  })
})

describe('Enter with a modifier', () => {
  it('neither sends nor starts a line', () => {
    const onSubmit = vi.fn()
    render(<RefractionComposer onSubmit={onSubmit} />)
    typeText(textarea(), 'hi')
    for (const init of [{ ctrlKey: true }, { metaKey: true }]) {
      expect(keyDown(textarea(), 'Enter', init).defaultPrevented).toBe(true)
    }
    expect(onSubmit).not.toHaveBeenCalled()
  })
})

describe('RefractionComposer interaction - words above the suggestions', () => {
  it('shows them above the rows and names the group of rows with them', () => {
    render(
      <RefractionComposer
        triggers={[mentionTrigger]}
        suggestionsHeading={(trigger) => (trigger.id === 'mention' ? 'People' : null)}
      />,
    )
    setValue(textarea(), '@')
    const group = container.querySelector('[role="listbox"] [role="group"]') as HTMLElement
    const heading = document.getElementById(group.getAttribute('aria-labelledby') ?? '')
    expect(heading?.textContent).toBe('People')
    expect(group.querySelectorAll('[role="option"]').length).toBe(options().length)
  })

  it('has no group without them', () => {
    render(<RefractionComposer triggers={[mentionTrigger]} />)
    setValue(textarea(), '@')
    expect(container.querySelector('[role="listbox"] [role="group"]')).toBeNull()
  })
})
