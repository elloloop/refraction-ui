// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import ScheduleScreen from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
// A whole screen with every slot of a week takes seconds to draw on a busy machine.
vi.setConfig({ testTimeout: 30_000 })

let root: Root

async function show(props: React.ComponentProps<typeof ScheduleScreen> = {}, width = 1280) {
  vi.stubGlobal('innerWidth', width)
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: width <= Number(/max-width: (\d+)px/.exec(query)?.[1] ?? 0),
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<ScheduleScreen {...props} />))
}

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  vi.unstubAllGlobals()
})

/** What a control is called: its label, or else its text. */
const nameOf = (element: Element) => (element.getAttribute('aria-label') ?? element.textContent ?? '').trim()

function find(selector: string, name: string, within: ParentNode = document): HTMLElement {
  const found = [...within.querySelectorAll<HTMLElement>(selector)].find((element) => nameOf(element).startsWith(name))
  if (!found) throw new Error(`No ${selector} called "${name}"`)
  return found
}

/** A whole press: pointer down, up and the click, as a mouse sends them. */
async function press(element: HTMLElement) {
  await act(async () => {
    element.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true, cancelable: true, button: 0 }))
  })
  await act(async () => {
    element.dispatchEvent(new MouseEvent('pointerup', { bubbles: true, button: 0 }))
    element.click()
  })
}

/** Gives a field its value the way a person's change does. */
async function fill(field: HTMLInputElement | HTMLSelectElement, value: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(Object.getPrototypeOf(field), 'value')!.set!.call(field, value)
    field.dispatchEvent(new Event(field instanceof HTMLSelectElement ? 'change' : 'input', { bubbles: true }))
  })
}

/** The control that a visible label names. */
function field<T extends HTMLElement>(label: string, within: ParentNode = document): T {
  const named = [...within.querySelectorAll('label')].find((element) => element.textContent?.trim().startsWith(label))
  return document.getElementById(named?.htmlFor ?? '') as T
}

const headings = () => [...document.querySelectorAll('h1')].map((heading) => heading.textContent)
const period = () => document.querySelector('h2[aria-live]')?.textContent
const summary = () => document.querySelector('header [role="status"]')?.textContent
const eventsNamed = (name: string) => [...document.querySelectorAll('[data-event-id]')].filter((element) => nameOf(element).startsWith(name))
const dialog = () => document.querySelector<HTMLElement>('[role="dialog"]')!
/** The large calendar. The small month beside it is a grid too, and its days are buttons. */
const eventGrid = () => document.querySelector('[data-time-grid], [data-month-grid]')
const slot = (label: string) => find('div[role="gridcell"]', label)

describe('Schedule', () => {
  it('has one main heading and opens on the week of today', async () => {
    await show()
    expect(headings()).toEqual(['Calendar'])
    expect(period()).toBe('Oct 12 – 18, 2026')
    expect(nameOf(eventsNamed('Pricing page review')[0])).toBe(
      'Pricing page review, 10:00 AM – 11:30 AM, Wednesday, October 14, 2026, Product team',
    )
  })

  it('moves between periods and views, and back to today', async () => {
    await show()
    await press(find('button', 'Next week'))
    expect(period()).toBe('Oct 19 – 25, 2026')
    expect(eventsNamed('Elena away')).toHaveLength(1)
    await press(find('[role="radio"]', 'Month'))
    expect(period()).toBe('October 2026')
    await press(find('[role="radio"]', 'Day'))
    await press(find('button', 'Today'))
    expect(period()).toBe('Wednesday, October 14, 2026')
  })

  it('goes to a day chosen in the small month', async () => {
    await show()
    await press(find('aside button', 'Thursday, October 22'))
    expect(period()).toBe('Oct 19 – 25, 2026')
  })

  it('creates an event from an empty time', async () => {
    await show()
    await press(slot('Thursday, October 15, 2026, 9:00 AM'))
    expect(field<HTMLInputElement>('Start', dialog()).value).toBe('9:00 AM')
    expect(field<HTMLInputElement>('End', dialog()).value).toBe('9:30 AM')
    await fill(field('Title', dialog()), 'Check the help pages')
    await press(find('button', 'Create event', dialog()))
    expect(dialog()).toBeNull()
    expect(nameOf(eventsNamed('Check the help pages')[0])).toBe(
      'Check the help pages, 9:00 AM – 9:30 AM, Thursday, October 15, 2026, My calendar',
    )
  })

  it('creates an all-day event from a day of the month', async () => {
    await show()
    await press(find('[role="radio"]', 'Month'))
    await press(slot('Friday, October 23, 2026'))
    expect(field('All day', dialog()).getAttribute('aria-checked')).toBe('true')
    await press(find('button', 'Create event', dialog()))
    expect(nameOf(eventsNamed('Untitled event')[0])).toBe('Untitled event, All day, Friday, October 23, 2026, My calendar')
  })

  it('offers the next half hour with the main action, and says what it overlaps', async () => {
    await show()
    await press(find('header button', 'New event'))
    expect(field<HTMLInputElement>('Start', dialog()).value).toBe('11:00 AM')
    expect(dialog().textContent).toContain('Overlaps Pricing page review, 10:00 AM – 11:30 AM, and 2 more.')
  })

  it('shows the details beside the event, then on a page, and comes back', async () => {
    await show()
    await press(eventsNamed('Call with Juniper Bakery')[0] as HTMLElement)
    expect(dialog().textContent).toContain('Wednesday, October 14, 2026, 11:00 AM – 12:00 PM')
    await press(find('button', 'Open event', dialog()))
    expect(headings()).toEqual(['Call with Juniper Bakery'])
    expect(document.querySelector('main')!.textContent).toContain('Dana Whitfield')
    await press(find('button', 'Back to calendar'))
    expect(headings()).toEqual(['Calendar'])
    expect(document.activeElement).toBe(eventsNamed('Call with Juniper Bakery')[0])
  })

  it('closes the details with a press on an empty time and creates nothing', async () => {
    await show()
    await press(eventsNamed('Release rehearsal')[0] as HTMLElement)
    await press(slot('Friday, October 16, 2026, 1:00 PM'))
    expect(dialog()).toBeNull()
  })

  it('says only that somebody is busy where they share no more', async () => {
    await show()
    await press(eventsNamed('Busy')[0] as HTMLElement)
    expect(dialog().textContent).toContain('Leah Osei shares only the times when they are busy.')
    expect([...dialog().querySelectorAll('button')].map(nameOf)).toEqual(['Close'])
  })

  it('edits an event and keeps its guests', async () => {
    await show()
    await press(eventsNamed('Pricing page review')[0] as HTMLElement)
    await press(find('button', 'Open event', dialog()))
    await press(find('button', 'Edit event'))
    await fill(field('Title', dialog()), 'Pricing page decision')
    await press(find('button', 'Save changes', dialog()))
    expect(headings()).toEqual(['Pricing page decision'])
    expect(document.querySelector('main')!.textContent).toContain('Guests (4)')
  })

  it('deletes at once and offers to undo it', async () => {
    await show()
    await press(eventsNamed('Release rehearsal')[0] as HTMLElement)
    await press(find('button', 'Open event', dialog()))
    await press(find('button', 'Delete'))
    expect(eventsNamed('Release rehearsal')).toHaveLength(0)
    await press(find('button', 'Undo'))
    expect(eventsNamed('Release rehearsal')).toHaveLength(1)
  })

  it('hides a calendar, and shows all of them again', async () => {
    await show()
    await press(field('Customer calls'))
    expect(eventsNamed('Call with')).toHaveLength(0)
    for (const name of ['My calendar', 'Product team', 'Time away', 'Leah Osei']) await press(field(name))
    expect(summary()).toContain('All calendars are hidden.')
    await press(find('header button', 'Show all'))
    expect(eventsNamed('Call with')).toHaveLength(2)
  })

  it('shows the same moment on the clock of another time zone, and leaves all-day events alone', async () => {
    await show()
    await fill(field<HTMLSelectElement>('Time zone'), 'Europe/London')
    expect(nameOf(eventsNamed('Pricing page review')[0])).toContain('3:00 PM – 4:30 PM, Wednesday, October 14')
    expect(nameOf(eventsNamed('Mina away')[0])).toContain('All day, Oct 15 – 16')
    // 5 PM in New York is the next morning in Tokyo, which the grid then has to show.
    await fill(field<HTMLSelectElement>('Time zone'), 'Asia/Tokyo')
    expect(nameOf(eventsNamed('One-to-one with Omar')[0])).toContain('5:30 AM – 6:00 AM, Thursday, October 15')
  })

  it('keeps the time of a new event in the zone it was created in', async () => {
    await show()
    await fill(field<HTMLSelectElement>('Time zone'), 'Asia/Kolkata')
    await press(slot('Friday, October 16, 2026, 9:30 AM'))
    await press(find('button', 'Create event', dialog()))
    expect(nameOf(eventsNamed('Untitled event')[0])).toContain('9:30 AM – 10:00 AM, Friday, October 16')
    await fill(field<HTMLSelectElement>('Time zone'), 'America/New_York')
    expect(nameOf(eventsNamed('Untitled event')[0])).toContain('12:00 AM – 12:30 AM, Friday, October 16')
  })
})

describe('Schedule on a phone', () => {
  it('lists the week by day in place of the grid', async () => {
    await show({}, 390)
    expect(headings()).toEqual(['Calendar'])
    expect(eventGrid()).toBeNull()
    expect(document.querySelectorAll('h3')).toHaveLength(7)
    expect(document.querySelector('[data-day="2026-10-17"]')!.textContent).toContain('Nothing planned')
    // An event of several days stands under each of them.
    expect(eventsNamed('Launch week')).toHaveLength(5)
  })

  it('opens an event as a page and adds one to a day', async () => {
    await show({}, 390)
    await press(eventsNamed('Pricing page review')[0] as HTMLElement)
    expect(headings()).toEqual(['Pricing page review'])
    await press(find('button', 'Back to calendar'))
    await press(find('button', 'New event on Saturday, October 17'))
    await press(find('button', 'Create event', dialog()))
    expect(document.querySelector('[data-day="2026-10-17"]')!.textContent).toContain('Untitled event9:00 AM – 9:30 AM')
  })

  it('moves by week and back to today', async () => {
    await show({}, 390)
    await press(find('button', 'Next week'))
    expect(period()).toBe('Oct 19 – 25, 2026')
    await press(find('button', 'Today'))
    expect(period()).toBe('Oct 12 – 18, 2026')
  })

  it('has the calendars and the time zone in a sheet', async () => {
    await show({}, 390)
    await press(find('section[aria-label="Agenda"] button', 'Calendars'))
    await press(field('Product team', dialog()))
    await press(find('button', 'Done', dialog()))
    expect(eventsNamed('Pricing page review')).toHaveLength(0)
  })
})

describe('Schedule states', () => {
  it.each([1280, 390])('says that it is loading, at %d px', async (width) => {
    await show({ state: 'loading' }, width)
    expect(headings()).toEqual(['Calendar'])
    expect(document.querySelector('[aria-busy="true"]')!.textContent).toContain('Loading events')
    expect(document.querySelectorAll('[data-event-id]')).toHaveLength(0)
    expect(find('header button', 'New event')).toHaveProperty('disabled', true)
  })

  it('keeps the grid where there is nothing yet, and says how to begin', async () => {
    await show({ state: 'empty' })
    expect(headings()).toEqual(['Calendar'])
    expect(summary()).toBe('No events in this week. Press an empty time to add one.')
    expect(eventGrid()).not.toBeNull()
  })

  it('does not show an empty week after an error, and loads again', async () => {
    await show({ state: 'error' })
    expect(headings()).toEqual(['Calendar'])
    expect(document.querySelector('[role="alert"]')!.textContent).toContain('Events could not be loaded')
    expect(eventGrid()).toBeNull()
    await press(find('button', 'Try again'))
    expect(eventsNamed('Pricing page review')).toHaveLength(1)
  })
})
