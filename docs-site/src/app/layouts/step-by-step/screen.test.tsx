// @vitest-environment jsdom
import * as React from 'react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import StepByStepScreen from './screen'

const TITLES = {
  ready: 'What are you sending back?',
  loading: 'Opening your return',
  empty: 'Nothing on this order can be returned',
  error: 'Check your return',
} as const

const title = () => screen.getByRole('heading', { level: 1 }).textContent
const button = (name: string | RegExp) => screen.getByRole('button', { name })
const press = (name: string | RegExp) => fireEvent.click(button(name))
const tick = (name: RegExp) => fireEvent.click(screen.getByRole('checkbox', { name }))
const choose = (name: RegExp) => fireEvent.click(screen.getByRole('radio', { name }))
const type = (label: string, value: string) => fireEvent.change(screen.getByLabelText(label), { target: { value } })
const isOn = (role: 'checkbox' | 'radio', name: RegExp) => screen.getByRole(role, { name }).getAttribute('aria-checked') === 'true'
const messages = () => screen.queryAllByRole('alert').map((alert) => alert.textContent)
const steps = () => within(screen.getByRole('navigation', { name: 'Steps', hidden: true }))

/** From the first step to the review, with a pickup. */
function answerAll(reason = /no longer need/, offer = /Refund to my card/) {
  tick(/Trail backpack/)
  tick(/Enamel mugs/)
  press('Continue')
  choose(reason)
  press('Continue')
  choose(offer)
  press('Continue')
  choose(/picked up/)
  type('Pickup time', 'Tuesday 17 March, 13:00 to 17:00')
  type('Phone number', '555 010 4477')
  press('Continue')
}

beforeEach(() => {
  vi.useFakeTimers()
  // jsdom has no media queries, and some components ask for reduced motion.
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: false,
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

describe('step by step layout', () => {
  it.each(['ready', 'loading', 'empty', 'error'] as const)('has one main heading when %s', (state) => {
    render(<StepByStepScreen state={state} />)
    expect(screen.getAllByRole('heading', { level: 1 })).toHaveLength(1)
    expect(title()).toBe(TITLES[state])
  })

  it('goes through the steps, books the return and says what happens next', async () => {
    render(<StepByStepScreen />)
    answerAll()

    expect(title()).toBe('Check your return')
    const total = screen.getByText('You get back').parentElement
    expect(total?.textContent).toContain('$101.50')

    press('Book the return')
    expect(button('Book the return').getAttribute('aria-busy')).toBe('true')
    press('Book the return')
    await act(() => vi.advanceTimersByTimeAsync(900))

    expect(title()).toBe('Your return is booked')
    screen.getByText('R-20418')
    expect(screen.getAllByRole('listitem').map((item) => item.querySelector('p')?.textContent)).toEqual([
      'Pack the 2 items in one parcel',
      'Hand it to the driver',
      'Get $101.50 back',
    ])
    screen.getByRole('link', { name: 'Open the return label' })
    screen.getByRole('link', { name: 'Back to your orders' })
  })

  it('says which step it is, and starts each one at its question', () => {
    render(<StepByStepScreen />)
    const progress = () => screen.getByRole('progressbar').getAttribute('aria-valuetext')
    expect(progress()).toBe('Step 1 of 5: Items')
    expect(screen.queryByRole('button', { name: 'Back' })).toBeNull()

    tick(/Wool socks/)
    press('Continue')
    expect(progress()).toBe('Step 2 of 5: Reason')
    expect(document.activeElement).toBe(screen.getByRole('heading', { level: 1 }))
  })

  it('checks a step when it is left, and goes to the first field that is wrong', () => {
    render(<StepByStepScreen />)
    expect(messages()).toEqual([])
    press('Continue')
    expect(title()).toBe('What are you sending back?')
    expect(messages()).toEqual(['Choose at least one item.'])
    expect(document.activeElement).toBe(screen.getByRole('checkbox', { name: /Trail backpack/ }))

    tick(/Trail backpack/)
    expect(messages()).toEqual([])
    press('Continue')
    choose(/damaged or faulty/)
    press('Continue')
    expect(messages()).toEqual(['Say what is wrong with it. One sentence is enough.'])
    const damage = screen.getByLabelText('What is wrong with it?')
    expect(document.activeElement).toBe(damage)
    expect(damage.getAttribute('aria-invalid')).toBe('true')
  })

  it('goes back without losing answers or asking for the ones that are missing', () => {
    render(<StepByStepScreen />)
    tick(/Enamel mugs/)
    press('Continue')
    choose(/not what I ordered/)
    press('Continue')
    press('Back')
    expect(isOn('radio', /not what I ordered/)).toBe(true)
    press('Back')
    expect(isOn('checkbox', /Enamel mugs/)).toBe(true)
    expect(isOn('checkbox', /Trail backpack/)).toBe(false)
    expect(messages()).toEqual([])
  })

  it('offers only what fits the reason', () => {
    render(<StepByStepScreen />)
    tick(/Trail backpack/)
    press('Continue')
    choose(/no longer need/)
    press('Continue')
    expect(screen.queryByRole('radio', { name: /same again/ })).toBeNull()
    screen.getByRole('radio', { name: /\$79\.50 .* after \$4\.50 for return postage/ })

    press('Back')
    choose(/not what I ordered/)
    press('Continue')
    screen.getByRole('radio', { name: /same again/ })
    screen.getByRole('radio', { name: /\$84\.00 to the card .* We pay the return postage/ })
  })

  it('goes from a changed answer back to the review', () => {
    render(<StepByStepScreen />)
    answerAll()
    press('Change items')
    expect(title()).toBe('What are you sending back?')
    tick(/Enamel mugs/)
    press('Save and review')
    expect(title()).toBe('Check your return')
    expect(screen.getByText('You get back').parentElement?.textContent).toContain('$79.50')
  })

  it('asks again when a changed answer takes a later one away', () => {
    render(<StepByStepScreen />)
    answerAll(/not what I ordered/, /same again/)
    press('Change reason')
    choose(/no longer need/)
    press('Continue')
    expect(title()).toBe('What would you like instead?')
    screen.getByText(/You had chosen a replacement/)

    choose(/Store credit/)
    expect(screen.queryByText(/You had chosen a replacement/)).toBeNull()
    press('Save and review')
    expect(title()).toBe('Check your return')
  })

  it('opens a finished step from the list, and none that comes later', () => {
    render(<StepByStepScreen />)
    expect(steps().queryAllByRole('button', { hidden: true })).toHaveLength(0)
    tick(/Trail backpack/)
    press('Continue')
    const open = steps().getAllByRole('button', { hidden: true })
    expect(open.map((step) => step.textContent)).toEqual(['Items, done'])
    fireEvent.click(open[0])
    expect(title()).toBe('What are you sending back?')
  })

  it('is left and resumed at the same step with the same answers', () => {
    render(<StepByStepScreen />)
    tick(/Trail backpack/)
    press('Continue')
    choose(/fit or suit/)
    press('Save and exit')
    expect(title()).toBe('Your return is saved')
    screen.getByText(/step 2 of 5, Reason/)

    press('Continue your return')
    expect(title()).toBe('What is the reason for the return?')
    expect(isOn('radio', /fit or suit/)).toBe(true)
  })

  it('keeps every answer when booking fails, and tries again', async () => {
    render(<StepByStepScreen state="error" />)
    expect(messages()[0]).toContain('We couldn’t book the return')
    screen.getByText('Tuesday 17 March, 9:00 to 13:00, 14 Linden Row, Flat 3. Phone 555 010 4477')

    press('Try again')
    expect(messages()).toEqual([])
    await act(() => vi.advanceTimersByTimeAsync(900))
    expect(title()).toBe('Your return is booked')
  })
})
