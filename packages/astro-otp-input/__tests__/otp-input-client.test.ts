// @vitest-environment jsdom
import { afterEach, describe, expect, it } from 'vitest'
import { initOtpInputs } from '../src/otp-input-client.js'

// The script of the boxes, on the markup that `OtpInput.astro` writes.

interface Options {
  value?: string
  type?: 'number' | 'text'
  disabled?: boolean
  autoFocus?: boolean
}

let reports: [string, string][] = []

function show(length: number, { value = '', type = 'number', disabled = false, autoFocus = false }: Options = {}) {
  const slots = Array.from(
    { length },
    (_, i) =>
      `<input data-rfr-otp-slot="${i}" value="${value.charAt(i)}" ${i === 0 ? 'autocomplete="one-time-code"' : 'maxlength="1" autocomplete="off"'} ${disabled ? 'disabled' : ''}>`,
  )
  document.body.innerHTML = `
    <div data-rfr-otp data-rfr-otp-length="${length}" data-rfr-otp-type="${type}" data-rfr-otp-disabled="${disabled}"
      data-rfr-otp-size="default" data-rfr-otp-autofocus="${autoFocus}">
      ${slots.join('')}<input type="hidden" data-rfr-otp-hidden name="code" value="${value}">
    </div>`
  reports = []
  for (const name of ['change', 'complete']) {
    document.body.firstElementChild!.addEventListener(`rfr-otp-${name}`, (event) => {
      reports.push([name, (event as CustomEvent<{ value: string }>).detail.value])
    })
  }
  initOtpInputs()
}

afterEach(() => document.body.replaceChildren())

const boxes = () => [...document.querySelectorAll<HTMLInputElement>('[data-rfr-otp-slot]')]
const values = () => boxes().map((box) => box.value)
const sent = () => document.querySelector<HTMLInputElement>('[type="hidden"]')!.value
const focused = () => boxes().indexOf(document.activeElement as HTMLInputElement)

/** Leaves `text` in a box, as typing, a keyboard's suggestion and autofill do. */
function enter(index: number, text: string) {
  boxes()[index].focus()
  boxes()[index].value = text
  boxes()[index].dispatchEvent(new InputEvent('input', { bubbles: true }))
}

function key(index: number, name: string) {
  boxes()[index].focus()
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true })
  boxes()[index].dispatchEvent(event)
  return event
}

function paste(index: number, text: string) {
  const event = new Event('paste', { bubbles: true, cancelable: true })
  Object.assign(event, { clipboardData: { getData: () => text } })
  boxes()[index].dispatchEvent(event)
  return event
}

describe('typing', () => {
  it('fills a box, reports it and goes on to the next', () => {
    show(2)
    enter(0, '5')
    expect([values(), sent(), focused()]).toEqual([['5', ''], '5', 1])
    enter(1, '7')
    expect(focused()).toBe(1)
    expect(reports).toEqual([['change', '5'], ['change', '57'], ['complete', '57']])
    expect(boxes()[1].hasAttribute('data-filled')).toBe(true)
  })

  it('puts a character typed beside another in its place', () => {
    show(2, { value: '12' })
    enter(0, '19')
    expect(values()).toEqual(['9', '2'])
    enter(0, '49')
    expect(values()).toEqual(['4', '2'])
  })

  it('refuses a letter where only digits go', () => {
    show(2)
    const event = new InputEvent('beforeinput', { data: 'a', cancelable: true })
    boxes()[0].dispatchEvent(event)
    expect(event.defaultPrevented).toBe(true)
  })
})

describe('a code that arrives at once', () => {
  it('goes from the first box into every box, as one change', () => {
    show(6)
    enter(0, '604318')
    expect(values()).toEqual(['6', '0', '4', '3', '1', '8'])
    expect(sent()).toBe('604318')
    expect(reports).toEqual([['change', '604318'], ['complete', '604318']])
    expect(focused()).toBe(5)
  })

  it('is pasted into any box, over what was there', () => {
    show(6, { value: '12' })
    expect(paste(3, 'Code: 604 31').defaultPrevented).toBe(true)
    expect(values()).toEqual(['6', '0', '4', '3', '1', ''])
    expect(reports).toEqual([['change', '60431']])
    expect(focused()).toBe(5)
  })

  it('changes nothing when it holds nothing for the boxes', () => {
    show(3, { value: '12' })
    boxes()[1].focus()
    paste(1, 'none')
    enter(0, 'none')
    expect([values(), sent(), reports]).toEqual([['1', '2', ''], '12', []])
  })

  it('keeps its letters where they may go', () => {
    show(4, { type: 'text' })
    paste(0, 'K7 Q4')
    expect(values()).toEqual(['K', '7', 'Q', '4'])
  })
})

describe('keys', () => {
  it('Backspace empties the box, and then the one before', () => {
    show(3, { value: '12' })
    key(2, 'Backspace')
    expect([values(), focused()]).toEqual([['1', '', ''], 1])
    key(0, 'Backspace')
    expect([values(), focused()]).toEqual([['', '', ''], 0])
    expect(reports).toEqual([['change', '1'], ['change', '']])
    key(0, 'Backspace')
    expect(reports).toHaveLength(2)
  })

  it('the same character typed over itself moves on', () => {
    show(2, { value: '1' })
    expect(key(0, '1').defaultPrevented).toBe(true)
    expect([values(), focused(), reports]).toEqual([['1', ''], 1, []])
    expect(key(1, '1').defaultPrevented).toBe(false)
  })

  it('the arrows go to the box beside it', () => {
    show(2)
    expect(key(0, 'ArrowRight').defaultPrevented).toBe(true)
    expect(focused()).toBe(1)
    key(1, 'ArrowLeft')
    expect(focused()).toBe(0)
    expect(key(0, 'ArrowLeft').defaultPrevented).toBe(false)
  })
})

describe('setting up', () => {
  it('happens once for each row of boxes', () => {
    show(2)
    initOtpInputs()
    enter(0, '5')
    expect(reports).toHaveLength(1)
  })

  it('focuses the first box when it should, but not one that is disabled', () => {
    show(2, { autoFocus: true })
    expect(focused()).toBe(0)
    expect(boxes()[0].hasAttribute('data-focused')).toBe(true)
    show(2, { autoFocus: true, disabled: true })
    expect(focused()).toBe(-1)
  })
})

describe('spaces and keyboards on the screen', () => {
  afterEach(() => {
    delete (window as { matchMedia?: unknown }).matchMedia
  })

  it('refuses a space in a text code', () => {
    show(2, { type: 'text' })
    enter(0, ' ')
    expect(values()).toEqual(['', ''])
    expect(focused()).toBe(0)
    expect(reports).toEqual([])
  })

  it('lets go of the last box when it is filled where a finger points', () => {
    window.matchMedia = (() => ({ matches: true })) as unknown as typeof window.matchMedia
    show(2)
    enter(0, '1')
    enter(1, '2')
    expect(focused()).toBe(-1)
  })

  it('does the same for a pasted code', () => {
    window.matchMedia = (() => ({ matches: true })) as unknown as typeof window.matchMedia
    show(2)
    boxes()[0].focus()
    paste(0, '12')
    expect(values()).toEqual(['1', '2'])
    expect(focused()).toBe(-1)
  })
})
