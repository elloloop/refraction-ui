// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { SlotPicker, type SlotPickerProps, type SlotSelection } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

const days = [
  { id: 'mon', weekday: 'Mon', dayNum: 9 },
  { id: 'tue', weekday: 'Tue', dayNum: 10 },
  { id: 'wed', weekday: 'Wed', dayNum: 11 },
]
const slotsByDay = {
  mon: ['9:00 AM', '10:00 AM', '2:00 PM'],
  tue: ['10:00 AM', '3:00 PM'],
}

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const show = (props: Partial<SlotPickerProps> = {}) =>
  act(() => root.render(<SlotPicker days={days} slotsByDay={slotsByDay} {...props} />))

const group = (name: string) =>
  [...container.querySelectorAll<HTMLButtonElement>(`[aria-label="${name}"][role="radiogroup"] [role="radio"]`)]
const radio = (text: string) => {
  const found = [...container.querySelectorAll<HTMLButtonElement>('[role="radio"]')].find((el) => el.textContent === text)
  if (!found) throw new Error(`no ${text}`)
  return found
}
const press = (text: string) => act(() => radio(text).click())
const key = (name: string, init: KeyboardEventInit = {}) =>
  act(() => {
    document.activeElement!.dispatchEvent(
      new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init }),
    )
  })
const checked = () => [...container.querySelectorAll('[aria-checked="true"]')].map((el) => el.textContent)

/** Keeps the selection as an app does. */
function Controlled({ onChange }: { onChange: (selection: SlotSelection) => void }) {
  const [value, setValue] = React.useState<SlotSelection>()
  return (
    <SlotPicker
      days={days}
      slotsByDay={slotsByDay}
      value={value}
      onChange={(next) => {
        setValue(next)
        onChange(next)
      }}
    />
  )
}

describe('SlotPicker', () => {
  it.each(['by itself', 'by the app'])('shows the times of a day picked first, with the selection kept %s', (kept) => {
    const onChange = vi.fn()
    if (kept === 'by itself') show({ onChange })
    else act(() => root.render(<Controlled onChange={onChange} />))

    press('Mon9')
    expect(checked()).toEqual(['Mon9'])
    expect(group('Pick a time').map((el) => el.textContent)).toEqual(slotsByDay.mon)
    expect(onChange).not.toHaveBeenCalled()

    press('2:00 PM')
    expect(onChange.mock.calls).toEqual([[{ dayId: 'mon', slot: '2:00 PM' }]])
    expect(checked()).toEqual(['Mon9', '2:00 PM'])
  })

  it('moves the chosen time along to a day that has it', () => {
    const onChange = vi.fn()
    show({ onChange, defaultValue: { dayId: 'mon', slot: '10:00 AM' } })
    press('Tue10')
    expect(onChange).toHaveBeenLastCalledWith({ dayId: 'tue', slot: '10:00 AM' })
    expect(checked()).toEqual(['Tue10', '10:00 AM'])
  })

  it('moves no time along that is taken or missing on the new day', () => {
    const onChange = vi.fn()
    show({ onChange, defaultValue: { dayId: 'mon', slot: '10:00 AM' }, disabledSlots: ['10:00 AM'] })
    press('Tue10')
    expect(checked()).toEqual(['Tue10'])
    press('Wed11')
    expect(checked()).toEqual(['Wed11'])
    expect(onChange).not.toHaveBeenCalled()
  })

  it('says when a day has no times', () => {
    show()
    press('Wed11')
    expect(container.textContent).toContain('No times on this day.')
    expect(group('Pick a time')).toEqual([])
  })

  it('shows the day of a selection the app makes', () => {
    show({ value: { dayId: 'mon', slot: '9:00 AM' } })
    press('Wed11')
    show({ value: { dayId: 'tue', slot: '3:00 PM' } })
    expect(checked()).toEqual(['Tue10', '3:00 PM'])
  })

  it('does not choose a taken time', () => {
    const onChange = vi.fn()
    show({ onChange, defaultValue: { dayId: 'mon', slot: '' }, disabledSlots: ['9:00 AM'] })
    press('9:00 AM')
    expect(radio('9:00 AM').getAttribute('aria-disabled')).toBe('true')
    expect(onChange).not.toHaveBeenCalled()
  })

  it('is one Tab stop per group, and the arrow keys choose', () => {
    const onChange = vi.fn()
    show({ onChange, defaultValue: { dayId: 'mon', slot: '' }, disabledSlots: ['9:00 AM'] })
    const stops = () => [...container.querySelectorAll('[tabindex="0"]')].map((el) => el.textContent)
    expect(stops()).toEqual(['Mon9', '10:00 AM'])

    act(() => radio('10:00 AM').focus())
    key('ArrowRight')
    expect(document.activeElement!.textContent).toBe('2:00 PM')
    // Round to the first that is free.
    key('ArrowDown')
    expect(document.activeElement!.textContent).toBe('10:00 AM')
    expect(onChange).toHaveBeenLastCalledWith({ dayId: 'mon', slot: '10:00 AM' })

    act(() => radio('Mon9').focus())
    key('ArrowLeft')
    expect(document.activeElement!.textContent).toBe('Wed11')
    expect(stops()).toEqual(['Wed11'])
  })

  it('moves the way an arrow points in right-to-left text, and to the ends', () => {
    show({ defaultSelectedDayId: 'mon', style: { direction: 'rtl' } })
    act(() => radio('Mon9').focus())
    key('ArrowLeft')
    expect(document.activeElement!.textContent).toBe('Tue10')
    key('End')
    expect(document.activeElement!.textContent).toBe('Wed11')
    key('Home')
    expect(document.activeElement!.textContent).toBe('Mon9')
    // With Alt it goes back a page in the browser.
    key('ArrowLeft', { altKey: true })
    expect(checked()).toEqual(['Mon9'])
  })

  it('opens on a day of your choice, and tells which day is picked', () => {
    const onDaySelected = vi.fn()
    const onChange = vi.fn()
    show({ defaultSelectedDayId: 'tue', onDaySelected, onChange })
    expect(checked()).toEqual(['Tue10'])
    expect(group('Pick a time').map((el) => el.textContent)).toEqual(slotsByDay.tue)
    press('Mon9')
    press('Mon9')
    expect(onDaySelected.mock.calls).toEqual([['mon']])
    expect(onChange).not.toHaveBeenCalled()
  })

  it('shows the day that the app holds', () => {
    const onDaySelected = vi.fn()
    show({ selectedDayId: 'mon', onDaySelected })
    press('Wed11')
    expect(onDaySelected).toHaveBeenCalledExactlyOnceWith('wed')
    expect(checked()).toEqual(['Mon9'])
    show({ selectedDayId: 'wed', onDaySelected })
    expect(checked()).toEqual(['Wed11'])
  })

  it('speaks the language of the page', () => {
    show({
      defaultSelectedDayId: 'wed',
      labels: { day: 'Tag wählen', time: 'Uhrzeit wählen', empty: 'Keine Zeiten an diesem Tag.' },
    })
    expect(group('Tag wählen')).toHaveLength(3)
    expect(container.querySelector('[role="group"]')!.getAttribute('aria-label')).toBe('Uhrzeit wählen')
    expect(container.textContent).toContain('Uhrzeit wählenKeine Zeiten an diesem Tag.')
    show({ defaultSelectedDayId: 'wed', labels: { empty: 'Full' } })
    expect(container.textContent).toContain('Pick a timeFull')
  })
})
