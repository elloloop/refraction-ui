// @vitest-environment jsdom
import * as React from 'react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import DataListScreen from './screen'

// Finding by role reads the style of every cell, which takes seconds on a busy machine.
vi.setConfig({ testTimeout: 30_000 })

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const button = (name: string | RegExp) => screen.getByRole('button', { name })
const press = (name: string | RegExp) => fireEvent.click(button(name))
/** The orders on show, by what they are for, from the first row down. */
const items = () => screen.getAllByRole('link').map((link) => link.textContent)
const search = (value: string) => fireEvent.change(screen.getByLabelText('Search orders'), { target: { value } })
const filter = (name: 'Status' | 'Supplier', value: string) => fireEvent.change(screen.getByLabelText(name), { target: { value } })
const tick = (name: string) => fireEvent.click(screen.getByRole('checkbox', { name }))
const range = (text: string) => screen.getByText(text)

beforeEach(() => {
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

describe('data list layout', () => {
  it.each(STATES)('has one main heading when %s', (state) => {
    render(<DataListScreen state={state} />)
    const headings = screen.getAllByRole('heading', { level: 1 })
    expect(headings).toHaveLength(1)
    expect(headings[0].textContent).toContain('Purchase orders')
  })

  it('counts the whole collection and shows its first page, newest first', () => {
    render(<DataListScreen />)
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Purchase orders 24')
    expect(items()).toHaveLength(10)
    expect(items()[0]).toBe('Meeting room chairs, 24')
    range('1–10 of 24')
  })

  it('makes a new order and shows it first', () => {
    render(<DataListScreen />)
    filter('Status', 'Late')
    press('New order')
    const dialog = within(screen.getByRole('dialog'))

    fireEvent.click(dialog.getByRole('button', { name: 'Save draft' }))
    dialog.getByText('Enter what you are ordering.')
    dialog.getByText('Choose a supplier.')
    expect(document.activeElement).toBe(dialog.getByLabelText('What are you ordering?'))

    fireEvent.change(dialog.getByLabelText('What are you ordering?'), { target: { value: 'Coat stands, 8' } })
    fireEvent.change(dialog.getByLabelText('Supplier'), { target: { value: 'Tidewell Seating' } })
    fireEvent.change(dialog.getByLabelText('Delivery due'), { target: { value: '2026-05-12' } })
    fireEvent.click(dialog.getByRole('button', { name: 'Save draft' }))

    expect(screen.queryByRole('dialog')).toBeNull()
    screen.getByText('PO-1049 saved as a draft')
    expect(items()[0]).toBe('Coat stands, 8')
    range('1–10 of 25')
  })

  it('searches, shows each filter that is on, and takes it away again', () => {
    render(<DataListScreen />)
    search('lumen')
    range('1–4 of 4')
    filter('Status', 'Received')
    range('1–3 of 3')

    press('Remove Status: Received')
    range('1–4 of 4')
    expect(screen.queryByRole('group', { name: 'Applied filters' })).toBeNull()
  })

  it('tells a search without a match from an empty collection', () => {
    render(<DataListScreen />)
    search('zebra')
    screen.getByRole('heading', { name: 'No orders match “zebra”' })
    expect(screen.queryByText('No purchase orders yet')).toBeNull()

    press('Clear search and filters')
    range('1–10 of 24')
  })

  it('sorts by a column, and the other way round on the next press', () => {
    render(<DataListScreen />)
    const heading = () => screen.getByRole('columnheader', { name: 'Total' })
    expect(heading().getAttribute('aria-sort')).toBe('none')

    press('Total')
    expect(heading().getAttribute('aria-sort')).toBe('descending')
    expect(items()[0]).toBe('Reception counter in ash')

    press('Total')
    expect(heading().getAttribute('aria-sort')).toBe('ascending')
    expect(items()[0]).toBe('Labels and packing tape')
  })

  it('goes to the next page, and back to the first when the rows change', () => {
    render(<DataListScreen />)
    press(/next/i)
    range('11–20 of 24')
    search('chairs')
    range('1–2 of 2')
  })

  it('approves the selected orders that wait for it, and undoes it', () => {
    render(<DataListScreen />)
    const approved = () => within(screen.getByRole('table')).queryAllByText('Awaiting approval').length
    const before = approved()
    expect(before).toBe(3)

    tick('Select PO-1048')
    tick('Select PO-1047')
    tick('Select PO-1046')
    const bar = within(screen.getByRole('region', { name: 'Selected orders' }))
    bar.getByText('3 selected')
    fireEvent.click(bar.getByRole('button', { name: 'Approve 2' }))

    screen.getByText('2 orders approved')
    expect(approved()).toBe(1)
    expect(screen.queryByRole('region', { name: 'Selected orders' })).toBeNull()

    press('Undo')
    expect(approved()).toBe(before)
  })

  it('selects the page, then every match, and lets go of both when the rows change', () => {
    render(<DataListScreen />)
    tick('Select PO-1048')
    expect(screen.getByRole('checkbox', { name: 'Select all orders on this page' }).getAttribute('aria-checked')).toBe('mixed')
    tick('Select all orders on this page')
    const bar = () => within(screen.getByRole('region', { name: 'Selected orders' }))
    bar().getByText('10 selected')
    fireEvent.click(bar().getByRole('button', { name: 'Select all 24' }))
    bar().getByText('24 selected')

    filter('Supplier', 'Quillmark Paper')
    expect(screen.queryByRole('region', { name: 'Selected orders' })).toBeNull()
  })

  it('offers on a row only what applies to it', () => {
    render(<DataListScreen />)
    const actions = () => screen.getAllByRole('menuitem').map((item) => item.textContent)
    press('Actions for PO-1048')
    expect(actions()).toEqual(['Approve', 'Duplicate', 'Export', 'Cancel order'])
    fireEvent.click(screen.getByRole('menuitem', { name: 'Cancel order' }))
    screen.getByText('PO-1048 cancelled')

    press('Actions for PO-1048')
    expect(actions()).toEqual(['Duplicate', 'Export'])
  })

  it('holds the place of the rows while loading', () => {
    render(<DataListScreen state="loading" />)
    expect(screen.getByRole('table').getAttribute('aria-busy')).toBe('true')
    screen.getByText('Loading orders')
    expect(screen.queryAllByRole('link')).toHaveLength(0)
  })

  it('offers the main action once when there is nothing yet, and shows the first order', () => {
    render(<DataListScreen state="empty" />)
    screen.getByRole('heading', { name: 'No purchase orders yet' })
    expect(screen.queryByLabelText('Search orders')).toBeNull()

    press('New order')
    const dialog = within(screen.getByRole('dialog'))
    fireEvent.change(dialog.getByLabelText('What are you ordering?'), { target: { value: 'Coat stands, 8' } })
    fireEvent.change(dialog.getByLabelText('Supplier'), { target: { value: 'Tidewell Seating' } })
    fireEvent.change(dialog.getByLabelText('Delivery due'), { target: { value: '2026-05-12' } })
    fireEvent.click(dialog.getByRole('button', { name: 'Save draft' }))
    expect(items()).toEqual(['Coat stands, 8'])
  })

  it('loads again after an error', () => {
    vi.useFakeTimers()
    render(<DataListScreen state="error" />)
    expect(screen.getByRole('alert').textContent).toContain('The orders did not load')

    press('Try again')
    expect(screen.getByRole('table').getAttribute('aria-busy')).toBe('true')
    act(() => {
      vi.advanceTimersByTime(1000)
    })
    expect(items()).toHaveLength(10)
  })
})
