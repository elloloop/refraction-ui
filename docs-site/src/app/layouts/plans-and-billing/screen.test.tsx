import * as React from 'react'
import { act, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import PlansAndBillingScreen from './screen'

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const button = (name: string) => screen.getByRole<HTMLButtonElement>('button', { name })
const press = (name: string) => fireEvent.click(button(name))
const region = (name: string) => within(screen.getByRole('region', { name }))
const dialog = () => within(screen.getByRole('dialog'))
const textOf = (element: Element) => element.textContent!.replace(/\s+/g, ' ').trim()
const title = () => textOf(screen.getByRole('heading', { level: 1 }))
const rows = () => screen.getAllByRole('row').slice(1).map(textOf)
/** What the open dialog says about the money, line by line. */
const costs = () => screen.getAllByRole('term').map((term) => textOf(term.parentElement!))

/** Lets the sample server answer. */
const answer = () => act(() => void vi.runOnlyPendingTimers())

/** Presses the button that confirms, and returns what the screen says once the server has answered. */
function confirm(name: string) {
  fireEvent.click(dialog().getByRole('button', { name }))
  expect(screen.queryByRole('status')).toBeNull()
  answer()
  const notice = screen.getByRole('status')
  expect(screen.queryByRole('dialog')).toBeNull()
  expect(document.activeElement).toBe(notice)
  return textOf(notice)
}

beforeEach(() => void vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] }))
afterEach(() => void vi.useRealTimers())

describe('plans and billing layout', () => {
  it.each(STATES)('has one main heading when %s', (state) => {
    render(<PlansAndBillingScreen state={state} />)
    expect(screen.getAllByRole('heading', { level: 1 }).map(textOf)).toEqual(['Plan and billing'])
  })

  it('shows the plan, the next charge and the use of every limit', () => {
    render(<PlansAndBillingScreen />)
    expect(textOf(screen.getByRole('region', { name: 'Current plan' }))).toContain(
      'Team8 seats at $12 a month. Renews on 1 March 2027.',
    )
    expect(textOf(screen.getByRole('region', { name: 'Next charge' }))).toContain('$96.00On 1 March 2027')
    expect(screen.getAllByRole('progressbar').map((bar) => bar.getAttribute('aria-valuetext'))).toEqual([
      '7 of 8',
      '64 GB of 100 GB',
      '22 of 25',
    ])
    expect(region('Usage').getByText('Nearly full: 3 projects left')).toBeTruthy()
    expect(rows()).toHaveLength(6)
    expect(screen.getByRole('link', { name: 'Download INV-1042' }).getAttribute('download')).toBe('INV-1042.txt')
  })

  it('changes to a larger plan after saying what it costs today and from then on', () => {
    render(<PlansAndBillingScreen />)
    press('Change plan')
    expect(title()).toBe('Change plan')
    expect(document.activeElement?.textContent).toBe('Change plan')

    press('Switch to Business')
    expect(costs()).toEqual([
      'Today$48.00The difference in price until 1 March 2027',
      'From 1 March 2027$192.00 a month',
      'Paid withCard ending in 4242',
    ])
    expect(confirm('Pay $48.00 and switch')).toContain('$48.00 was charged to the card ending in 4242')

    expect(title()).toBe('Plan and billing')
    expect(region('Next charge').getByText('$192.00')).toBeTruthy()
    expect(region('Usage').getByText('No limit on Business')).toBeTruthy()
    expect(rows()[0]).toContain('INV-1043')
  })

  it('changes to a smaller plan at the renewal, and takes that back', () => {
    render(<PlansAndBillingScreen />)
    press('Change plan')
    press('Switch to Basic')
    expect(costs().slice(0, 2)).toEqual([
      'Today$0.00You have paid until 1 March 2027',
      'From 1 March 2027$48.00 a month',
    ])
    expect(dialog().getByText(/You use 64 GB and Basic includes 20 GB/)).toBeTruthy()
    confirm('Switch on 1 March 2027')

    expect(region('Current plan').getByText('Team')).toBeTruthy()
    expect(region('Next charge').getByText('$48.00')).toBeTruthy()
    press('Undo this change')
    expect(region('Next charge').getByText('$96.00')).toBeTruthy()
  })

  it('takes the days left off the price of a year', () => {
    render(<PlansAndBillingScreen />)
    press('Change plan')
    fireEvent.click(screen.getByRole('radio', { name: 'Yearly' }))
    press('Switch to yearly')
    expect(costs()[0]).toBe('Today$912.00$960.00 for the year, less $48.00 for the days left on monthly billing')
    expect(costs()[1]).toBe('From 15 February 2028$960.00 a year')
  })

  it('leaves everything as it was when a change is cancelled', () => {
    render(<PlansAndBillingScreen />)
    press('Change plan')
    press('Switch to Business')
    fireEvent.click(dialog().getByRole('button', { name: 'Cancel' }))
    expect(screen.queryByRole('dialog')).toBeNull()
    press('Keep Team')
    expect(region('Next charge').getByText('$96.00')).toBeTruthy()
    expect(rows()).toHaveLength(6)
  })

  it('adds seats now, and never sells fewer than are in use', () => {
    render(<PlansAndBillingScreen />)
    press('Change seats')
    const input = screen.getByRole<HTMLInputElement>('spinbutton', { name: 'Seats' })
    expect(dialog().getByRole('button', { name: 'Keep 8 seats' })).toBeTruthy()

    fireEvent.change(input, { target: { value: '6' } })
    // The same element, or the focus would be lost while typing.
    expect(screen.getByRole('spinbutton', { name: 'Seats' })).toBe(input)
    expect(input.getAttribute('aria-invalid')).toBe('true')
    expect(screen.getByRole('alert').textContent).toContain('7 members use a seat')
    fireEvent.click(dialog().getByRole('button', { name: 'Change seats' }))
    expect(document.activeElement).toBe(input)

    fireEvent.change(input, { target: { value: '7' } })
    expect(dialog().getByRole('button', { name: 'Remove 1 seat on 1 March 2027' })).toBeTruthy()

    press('One seat more')
    press('One seat more')
    expect(costs()[1]).toBe('From 1 March 2027$108.00 a month')
    confirm('Pay $6.00 and add 1 seat')
    expect(region('Usage').getByText('7 of 9')).toBeTruthy()
  })

  it('changes the card without charging it', () => {
    render(<PlansAndBillingScreen />)
    press('Change card')
    expect(dialog().queryByRole('textbox')).toBeNull()
    expect(confirm('Save card')).toContain('Nothing was charged today')
    expect(region('Next charge').getByText('Card ending in 1881')).toBeTruthy()
  })

  it('cancels in one step, and resumes', () => {
    render(<PlansAndBillingScreen />)
    press('Cancel plan')
    expect(dialog().getAllByRole('button').map(textOf)).toEqual(['Keep Team', 'Cancel plan'])
    confirm('Cancel plan')
    expect(region('Next charge').getByText('Nothing due')).toBeTruthy()
    expect(screen.queryByRole('button', { name: 'Cancel plan' })).toBeNull()

    press('Resume plan')
    expect(region('Next charge').getByText('$96.00')).toBeTruthy()
    expect(button('Cancel plan')).toBeTruthy()
  })

  it('keeps the headings while loading', () => {
    render(<PlansAndBillingScreen state="loading" />)
    expect(screen.getByRole('status').textContent).toBe('Loading your plan and invoices')
    expect(screen.getAllByRole('heading', { level: 2 }).map(textOf)).toEqual([
      'Current plan',
      'Next charge',
      'Usage',
      'Invoices',
    ])
    expect(screen.queryByRole('button')).toBeNull()
  })

  it('starts a plan from a trial that has no card', () => {
    render(<PlansAndBillingScreen state="empty" />)
    expect(screen.getByText('No invoices yet')).toBeTruthy()
    expect(screen.queryByRole('button', { name: 'Cancel plan' })).toBeNull()
    press('Choose a plan')
    press('Choose Team')
    expect(costs()[0]).toBe('Today$24.00The first month')
    confirm('Pay $24.00 and start')
    expect(region('Next charge').getByText('Card ending in 1881')).toBeTruthy()
    expect(rows()).toHaveLength(1)
  })

  describe('when a payment failed', () => {
    it('says so first, and why the plan waits', () => {
      render(<PlansAndBillingScreen state="error" />)
      expect(screen.getByRole('heading', { name: 'Your February payment did not go through' })).toBeTruthy()
      expect(button('Change plan').disabled).toBe(true)
      expect(screen.getByText('You can change plan once the February invoice is paid.')).toBeTruthy()
      // Nobody has to pay before they can leave.
      expect(button('Cancel plan').disabled).toBe(false)
    })

    it('says that the card was declined again', () => {
      render(<PlansAndBillingScreen state="error" />)
      press('Try this card again')
      answer()
      expect(screen.getByText(/declined the card ending in 4242 again/)).toBeTruthy()
    })

    it('is paid with another card', () => {
      render(<PlansAndBillingScreen state="error" />)
      press('Change card')
      expect(confirm('Save card and pay $96.00')).toContain('The February invoice is paid')
      expect(button('Change plan').disabled).toBe(false)
    })

    it('loads only the invoices again', () => {
      render(<PlansAndBillingScreen state="error" />)
      expect(region('Invoices').getByText('Invoices could not be loaded')).toBeTruthy()
      press('Try again')
      expect(screen.queryByText('Invoices could not be loaded')).toBeNull()
      answer()
      expect(screen.getByRole('link', { name: 'Download INV-1042' })).toBeTruthy()
      expect(rows()[0]).toContain('Unpaid')
    })
  })
})
