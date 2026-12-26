// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import { computeListPlacement, openList } from '../src/index.js'

const viewport = { width: 1000, height: 600 }
const at = (top: number, left = 100) => ({ top, bottom: top + 40, left, right: left + 200 })

describe('computeListPlacement', () => {
  it('goes under the trigger while it fits there', () => {
    expect(computeListPlacement(at(100), { width: 200, height: 300 }, viewport)).toEqual({
      side: 'bottom',
      align: 'start',
      room: 448,
    })
  })

  it('goes above when it does not fit below and there is more room above', () => {
    expect(computeListPlacement(at(500), { width: 200, height: 300 }, viewport)).toMatchObject({ side: 'top', room: 488 })
  })

  it('stays below, and scrolls, when neither side holds it but below has more room', () => {
    expect(computeListPlacement(at(200), { width: 200, height: 900 }, viewport)).toMatchObject({ side: 'bottom', room: 348 })
  })

  it('starts from the right edge when it would leave the window', () => {
    expect(computeListPlacement(at(100, 780), { width: 320, height: 100 }, viewport).align).toBe('end')
  })

  it('keeps to the left edge when the other one would leave the window too', () => {
    expect(computeListPlacement(at(100, 10), { width: 320, height: 100 }, { width: 300, height: 600 }).align).toBe('start')
  })

  it('starts from the right edge where text does, unless it would leave the window on the left', () => {
    expect(computeListPlacement(at(100), { width: 280, height: 100 }, viewport, true).align).toBe('start')
    expect(computeListPlacement(at(100, 10), { width: 320, height: 100 }, viewport, true).align).toBe('end')
    expect(computeListPlacement(at(100, 10), { width: 320, height: 100 }, { width: 300, height: 600 }, true).align).toBe('start')
  })

  it('never offers less than no room', () => {
    expect(computeListPlacement(at(700), { width: 200, height: 100 }, viewport).room).toBeGreaterThanOrEqual(0)
    expect(computeListPlacement(at(-80), { width: 200, height: 900 }, { width: 1000, height: 20 }).room).toBeGreaterThanOrEqual(0)
  })
})

describe('openList', () => {
  let trigger: HTMLButtonElement
  let list: HTMLUListElement
  let close: ReturnType<typeof vi.fn>
  let undo: () => void

  /** Lays out what jsdom does not: 40px rows in a list that shows three. */
  const layOut = (height = 300) => {
    Object.defineProperty(list, 'offsetWidth', { value: 200 })
    Object.defineProperty(list, 'offsetHeight', { value: height })
    Object.defineProperty(list, 'clientHeight', { value: 120 })
    options().forEach((option, i) => {
      Object.defineProperty(option, 'offsetTop', { value: i * 40 })
      Object.defineProperty(option, 'offsetHeight', { value: 40 })
    })
  }
  const options = () => Array.from(list.querySelectorAll<HTMLElement>('[role="option"]'))
  const show = (rows: string) => {
    list.innerHTML = rows
    layOut()
  }
  const open = () => {
    undo = openList(list, trigger, close as unknown as () => void)
  }
  const row = (name: string, attributes = '') => `<li role="option" tabindex="-1" ${attributes}><span>${name}</span></li>`
  const triggerAt = (top: number, left = 0) =>
    vi.spyOn(trigger, 'getBoundingClientRect').mockReturnValue(new DOMRect(left, top, 200, 40))
  const press = (key: string) => {
    const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
    document.activeElement!.dispatchEvent(event)
    return event
  }

  beforeEach(() => {
    trigger = document.body.appendChild(document.createElement('button'))
    list = document.body.appendChild(document.createElement('ul'))
    close = vi.fn()
    undo = () => {}
    show(row('One') + row('Two', 'aria-disabled="true"') + row('Three') + row('Four') + row('Five'))
  })
  afterEach(() => {
    undo()
    document.body.innerHTML = ''
    vi.restoreAllMocks()
  })

  it('starts at the first option when none is chosen', () => {
    open()
    expect(document.activeElement).toBe(options()[0])
    expect(list.scrollTop).toBeLessThanOrEqual(0)
  })

  it('starts at the last option from the end, or still at the chosen one', () => {
    undo = openList(list, trigger, close as unknown as () => void, { fromEnd: true })
    expect(document.activeElement).toBe(options()[4])
    undo()
    options()[2].setAttribute('aria-selected', 'true')
    undo = openList(list, trigger, close as unknown as () => void, { fromEnd: true })
    expect(document.activeElement).toBe(options()[2])
  })

  it('starts at the chosen option, in the middle of what the list shows', () => {
    options()[3].setAttribute('aria-selected', 'true')
    open()
    expect(document.activeElement).toBe(options()[3])
    expect(list.scrollTop).toBe(80)
  })

  it('goes round with the arrows, past what cannot be chosen, and to the ends', () => {
    open()
    const [one, , three, , five] = options()
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(three)
    press('ArrowUp')
    expect(document.activeElement).toBe(one)
    press('ArrowUp')
    expect(document.activeElement).toBe(five)
    press('ArrowDown')
    expect(document.activeElement).toBe(one)
    press('End')
    expect(document.activeElement).toBe(five)
    press('Home')
    expect(document.activeElement).toBe(one)
  })

  it('leaves other keys to the list', () => {
    open()
    expect(press('Enter').defaultPrevented).toBe(false)
    expect(document.activeElement).toBe(options()[0])
    expect(close).not.toHaveBeenCalled()
  })

  it('moves the highlight with the pointer, and never to what cannot be chosen', () => {
    open()
    const move = (el: Element) => el.dispatchEvent(new MouseEvent('pointermove', { bubbles: true }))
    move(options()[2].firstElementChild!)
    expect(document.activeElement).toBe(options()[2])
    move(options()[1].firstElementChild!)
    expect(document.activeElement).toBe(options()[2])
    move(list)
    expect(document.activeElement).toBe(options()[2])
  })

  it('closes on Escape and gives the focus back', () => {
    open()
    expect(press('Escape').defaultPrevented).toBe(true)
    expect(close).toHaveBeenCalledOnce()
    expect(document.activeElement).toBe(trigger)
  })

  it('closes on Tab and lets the focus go on from the trigger', () => {
    open()
    expect(press('Tab').defaultPrevented).toBe(false)
    expect(close).toHaveBeenCalledOnce()
    expect(document.activeElement).toBe(trigger)
  })

  it('says which side it took and how much room there is, and follows the window', () => {
    triggerAt(window.innerHeight - 60)
    open()
    expect(list.dataset).toMatchObject({ side: 'top', align: 'start' })
    expect(list.style.getPropertyValue('--list-available-height')).toBe(`${window.innerHeight - 72}px`)
    triggerAt(100, window.innerWidth - 150)
    window.dispatchEvent(new Event('scroll'))
    expect(list.dataset).toMatchObject({ side: 'bottom', align: 'end' })
    expect(list.style.getPropertyValue('--list-available-height')).toBe(`${window.innerHeight - 152}px`)
  })

  it('follows the direction of the text', () => {
    list.style.direction = 'rtl'
    triggerAt(100, -100)
    open()
    expect(list.dataset.align).toBe('end')
    triggerAt(100, window.innerWidth - 150)
    window.dispatchEvent(new Event('scroll'))
    expect(list.dataset.align).toBe('start')
  })

  it('stays where it is while the list itself scrolls', () => {
    triggerAt(100)
    open()
    triggerAt(window.innerHeight - 60)
    list.dispatchEvent(new Event('scroll'))
    expect(list.dataset.side).toBe('bottom')
  })

  it('lets go of everything when it is undone', () => {
    triggerAt(100)
    open()
    undo()
    triggerAt(window.innerHeight - 60)
    window.dispatchEvent(new Event('resize'))
    expect(list.dataset.side).toBe('bottom')
    press('End')
    press('Escape')
    expect(document.activeElement).toBe(options()[0])
    expect(close).not.toHaveBeenCalled()
  })

  it('opens without options and without a trigger', () => {
    show(row('One', 'aria-disabled="true"'))
    undo = openList(list, null, close as unknown as () => void)
    expect(list.dataset.side).toBeUndefined()
    list.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true }))
    list.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))
    expect(close).toHaveBeenCalledOnce()
  })
})
