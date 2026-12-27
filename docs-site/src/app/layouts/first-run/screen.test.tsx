// @vitest-environment jsdom
import * as React from 'react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'
import FirstRunScreen from './screen'

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const button = (name: string | RegExp) => screen.getByRole('button', { name })
const press = (name: string | RegExp) => fireEvent.click(button(name))
const dialog = () => within(screen.getByRole('dialog'))
const pressInDialog = (name: string | RegExp) => fireEvent.click(dialog().getByRole('button', { name }))
const write = (label: string, value: string) => fireEvent.change(dialog().getByLabelText(label), { target: { value } })
/** What is in a list, row by row. */
const rows = (name: string) =>
  within(screen.getByRole('list', { name }))
    .getAllByRole('listitem')
    .map((row) => row.textContent)
/** The tasks that are still to do. */
const toDo = () => screen.getAllByText('To do:', { exact: false }).map((mark) => mark.parentElement!.textContent)

afterEach(cleanup)

describe('first run layout', () => {
  it.each(STATES)('has one main heading when %s, and the product around it', (state) => {
    render(<FirstRunScreen state={state} />)
    const headings = screen.getAllByRole('heading', { level: 1 })
    expect(headings.map((heading) => heading.textContent)).toEqual(['Jobs'])
    const areas = within(screen.getByRole('navigation', { name: 'Main' })).getAllByRole('button')
    expect(areas.map((area) => area.textContent)).toEqual(['Jobs', 'Customers', 'Team'])
  })

  it('starts with everything to do and nothing on top of the page', () => {
    render(<FirstRunScreen state="empty" />)
    screen.getByRole('heading', { name: 'No jobs yet' })
    screen.getByText('0 of 4 done')
    expect(toDo()).toHaveLength(4)
    expect(screen.queryByRole('dialog')).toBeNull()
  })

  it('creates the first job, and the task marks itself done', () => {
    render(<FirstRunScreen state="empty" />)
    // One in the list and one in the empty area: both open the same dialog.
    fireEvent.click(screen.getAllByRole('button', { name: 'New job' })[1])

    pressInDialog('Create job')
    dialog().getByText('Enter what you repair')
    expect(document.activeElement).toBe(dialog().getByLabelText('Repair'))

    write('Repair', 'Folding bike, new chain')
    expect(dialog().queryByText('Enter what you repair')).toBeNull()
    write('Customer (optional)', 'Noor Haddad')
    pressInDialog('Create job')

    expect(screen.queryByRole('dialog')).toBeNull()
    expect(rows('Jobs')).toEqual([expect.stringContaining('Folding bike, new chain')])
    screen.getByText('1 of 4 done')
    screen.getByText('Done:', { exact: false })
    expect(screen.queryByText('No jobs yet')).toBeNull()

    // The customer of the job is in the area for customers, without counting as an import.
    press('Customers')
    expect(rows('Customers')).toEqual([expect.stringContaining('Noor Haddad')])
    press('Finish set-up, 3 left')
    expect(toDo()[0]).toContain('Import your customers')
  })

  it('shows samples that count for nothing, and takes them away', () => {
    render(<FirstRunScreen state="empty" />)
    press('Show sample jobs')
    expect(rows('Sample jobs')).toHaveLength(3)
    for (const row of rows('Sample jobs')) expect(row).toContain('Sample · ')
    screen.getByText('0 of 4 done')

    press('Remove samples')
    screen.getByRole('heading', { name: 'No jobs yet' })
    press('Undo')
    expect(rows('Sample jobs')).toHaveLength(3)
  })

  it('says how many customers it read before it imports them, and takes the import back', () => {
    render(<FirstRunScreen />)
    press('Import customers')
    pressInDialog('Import customers')
    dialog().getByText('Paste at least one name')

    write('Customers', 'Elena Marsh, elena@example.com\nTom Okafor\t020 7946 0018\n\n')
    dialog().getByText('2 customers found')
    pressInDialog('Import 2 customers')
    screen.getByText('2 of 4 done')

    press('Customers')
    expect(rows('Customers')).toHaveLength(3)
    press('Undo')
    expect(rows('Customers')).toEqual([expect.stringContaining('Ines Park')])
    button('Finish set-up, 3 left')
  })

  it('invites several people at once, and names the address that is not one', () => {
    render(<FirstRunScreen />)
    press('Team')
    screen.getByRole('heading', { name: 'Only you so far' })
    press('Invite people')
    write('Email addresses', 'sam@example.com, kit')
    pressInDialog('Send invitations')
    dialog().getByText('Write kit as a full address, like sam@example.com')

    write('Email addresses', 'sam@example.com, kit@example.com, sam@example.com')
    pressInDialog('Send invitations')
    screen.getByText('2 invitations sent')
    expect(rows('Team')).toHaveLength(3)
  })

  it('explains notifications before the browser asks, and lets the person wait', async () => {
    const askPermission = vi.fn(async () => 'granted' as const)
    render(<FirstRunScreen askPermission={askPermission} />)
    press('Turn on notifications')
    dialog().getByText('Your browser asks next. Choose “Allow”.')
    pressInDialog('Not now')
    expect(askPermission).not.toHaveBeenCalled()
    screen.getByText('1 of 4 done')

    press('Turn on notifications')
    await act(async () => pressInDialog('Turn on notifications'))
    expect(askPermission).toHaveBeenCalledTimes(1)
    expect(screen.queryByRole('dialog')).toBeNull()
    screen.getByText('2 of 4 done')
  })

  it('offers email when the browser blocks notifications', async () => {
    render(<FirstRunScreen askPermission={async () => 'denied'} />)
    press('Turn on notifications')
    await act(async () => pressInDialog('Turn on notifications'))
    expect(dialog().getByRole('alert').textContent).toContain('Your browser blocks notifications')
    screen.getByText('1 of 4 done')

    await act(async () => pressInDialog('Email me instead'))
    screen.getByText('2 of 4 done')
  })

  it('hides the list, and brings it back from any area', () => {
    render(<FirstRunScreen />)
    press('Hide')
    expect(screen.queryByText('1 of 4 done')).toBeNull()
    expect(document.activeElement).toBe(screen.getByRole('main'))
    press('Undo')
    screen.getByText('1 of 4 done')

    press('Hide')
    press('Team')
    press('Finish set-up, 3 left')
    screen.getByRole('heading', { level: 1, name: 'Jobs' })
    screen.getByText('1 of 4 done')
  })

  it('says once that all is done, and then leaves for good', async () => {
    render(<FirstRunScreen />)
    press('Import customers')
    write('Customers', 'Elena Marsh')
    pressInDialog('Import 1 customer')
    press('Invite people')
    write('Email addresses', 'sam@example.com')
    pressInDialog('Send invitation')
    press('Turn on notifications')
    await act(async () => pressInDialog('Turn on notifications'))

    screen.getByRole('heading', { name: 'Northside Repairs is set up' })
    press('Close')
    expect(screen.queryByText(/is set up/)).toBeNull()
    expect(screen.queryByRole('button', { name: /Finish set-up/ })).toBeNull()
  })

  it('counts nothing while loading', () => {
    render(<FirstRunScreen state="loading" />)
    expect(screen.getByRole('status').textContent).toBe('Loading jobs')
    expect(screen.queryByText(/of 4 done|No jobs yet|Finish set-up/)).toBeNull()
  })

  it('does not take a failure for an empty account, and tries again', () => {
    render(<FirstRunScreen state="error" />)
    expect(screen.getByRole('alert').textContent).toContain('Jobs could not be loaded')
    expect(screen.queryByText(/of 4 done|No jobs yet|Finish set-up/)).toBeNull()
    press('Try again')
    expect(rows('Jobs')).toHaveLength(1)
    screen.getByText('1 of 4 done')
  })
})
