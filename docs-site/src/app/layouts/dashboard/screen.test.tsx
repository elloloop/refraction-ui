// @vitest-environment jsdom
import * as React from 'react'
import { fireEvent, render, screen, within } from '@testing-library/react'
import { describe, expect, it } from 'vitest'
import DashboardScreen from './screen'

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const region = (name: string) => within(screen.getByRole('region', { name }))
const keyNumbers = () => within(screen.getByRole('list', { name: 'Key numbers' }))
/** One key number with its label, value and change, as it reads. */
const keyNumber = (label: string) =>
  keyNumbers().getByRole('link', { name: label }).closest('[role=listitem]')!.textContent

describe('dashboard layout', () => {
  it.each(STATES)('has one main heading when %s', (state) => {
    render(<DashboardScreen state={state} />)
    const headings = screen.getAllByRole('heading', { level: 1 })
    expect(headings.map((heading) => heading.textContent)).toEqual(['Overview'])
  })

  it('leads from what needs attention to where it is settled', () => {
    render(<DashboardScreen />)
    const links = region('Needs attention').getAllByRole('link')
    expect(links[0].textContent).toContain('3 orders are past their dispatch date')
    expect(links.map((link) => link.getAttribute('href'))).toEqual([
      '#orders?show=late',
      '#payouts',
      '#order-4796',
      '#product-olive-serving-bowl',
    ])
  })

  it('compares every key number with the period before, in words', () => {
    render(<DashboardScreen />)
    expect(keyNumber('Net sales')).toBe('Net sales£24,486Up 12% from £21,898')
    expect(keyNumber('Orders')).toBe('Orders474Up 9% from 436')
    expect(keyNumber('Average order')).toBe('Average order£51.66Up 3% from £50.22')
    // Few of something: how many more, not a percentage.
    expect(keyNumber('Returns')).toBe('Returns26Up 5 from 21')
  })

  it('changes everything that depends on the period at once', () => {
    render(<DashboardScreen />)
    fireEvent.click(screen.getByRole('radio', { name: '7 days' }))

    expect(screen.getByText(/18 to 24 June, compared with 11 to 17 June/)).toBeTruthy()
    expect(keyNumber('Net sales')).toBe('Net sales£6,800Up 14% from £5,982')
    expect(keyNumber('Average order')).toBe('Average order£51.91Down 1% from £52.47')
    expect(screen.getByLabelText('Net sales by day, 18 to 24 June and 11 to 17 June')).toBeTruthy()
    expect(region('Net sales by day').getByText(/Best: Sat 20, £1,380/)).toBeTruthy()
    expect(screen.getByRole('link', { name: 'See all 131 orders' }).getAttribute('href')).toBe('#orders?period=7d')

    fireEvent.click(screen.getByRole('radio', { name: '12 weeks' }))
    expect(region('Net sales by week').getByText(/Best: the week of 18 June, £6,800/)).toBeTruthy()
    expect(keyNumber('Returns')).toBe('Returns63Up 9% from 58')
  })

  it('links every latest order to its own page', () => {
    render(<DashboardScreen />)
    const rows = region('Latest orders').getAllByRole('row').slice(1)
    expect(rows).toHaveLength(5)
    expect(within(rows[0]).getByRole('link', { name: /Amara Diallo/ }).getAttribute('href')).toBe('#order-4821')
  })

  it('keeps labels and period control while loading, and shows no figure', () => {
    render(<DashboardScreen state="loading" />)
    expect(screen.getByText('Loading the figures').getAttribute('role')).toBe('status')
    expect(screen.getByRole('radiogroup', { name: 'Period' })).toBeTruthy()
    expect(keyNumber('Net sales')).toBe('Net sales')
    expect(region('Needs attention').queryAllByRole('link')).toHaveLength(0)
  })

  it('offers one step instead of zeros before the first order', () => {
    render(<DashboardScreen state="empty" />)
    expect(screen.getByRole('heading', { name: 'No orders yet' })).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Add a product' }).getAttribute('href')).toBe('#products/new')
    expect(screen.queryByRole('radiogroup')).toBeNull()
    expect(screen.queryByRole('list', { name: 'Key numbers' })).toBeNull()
  })

  it('keeps what did load when sales fail, and loads them again on request', () => {
    render(<DashboardScreen state="error" />)
    expect(screen.getByRole('alert').textContent).toContain('Sales could not be loaded')
    expect(keyNumber('Net sales')).toBe('Net sales–Could not be loaded')
    expect(keyNumber('Orders')).toBe('Orders474Up 9% from 436')
    expect(region('Latest orders').getAllByRole('row')).toHaveLength(6)

    fireEvent.click(screen.getByRole('button', { name: 'Try again' }))
    expect(screen.queryByRole('alert')).toBeNull()
    expect(keyNumber('Net sales')).toBe('Net sales£24,486Up 12% from £21,898')
    expect(document.activeElement?.textContent).toBe('Net sales by day')
  })
})
