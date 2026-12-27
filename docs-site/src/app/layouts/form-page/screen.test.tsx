// @vitest-environment jsdom
import * as React from 'react'
import { act, fireEvent, render, screen, within } from '@testing-library/react'
import { beforeEach, describe, expect, it, vi } from 'vitest'
import FormPageScreen, { type FormErrors } from './screen'

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const button = (name: string) => screen.getByRole('button', { name })
const field = (label: string) => screen.getByLabelText(label) as HTMLInputElement
const type = (label: string, value: string) => fireEvent.change(field(label), { target: { value } })
const choose = (name: RegExp) => fireEvent.click(screen.getByRole('radio', { name }))
/** What is written under a field: its hint, or what is wrong with it. */
const under = (label: string) => {
  const ids = field(label).getAttribute('aria-describedby')?.split(' ') ?? []
  return ids.map((id) => document.getElementById(id)?.textContent).join('')
}
const summary = (name: string) => screen.getByRole('group', { name })
const press = async (name: string) => {
  await act(async () => {
    fireEvent.click(button(name))
  })
}

/** A server that answers with these, one for each save. */
function server(...answers: (FormErrors | Error | undefined)[]) {
  return vi.fn(async () => {
    const answer = answers.shift()
    if (answer instanceof Error) throw answer
    return answer
  })
}

beforeEach(() => {
  window.location.hash = ''
})

describe('form page layout', () => {
  it.each(STATES)('has one main heading when %s', (state) => {
    render(<FormPageScreen state={state} />)
    const headings = screen.getAllByRole('heading', { level: 1 })
    expect(headings.map((heading) => heading.textContent)).toEqual([state === 'empty' ? 'New workshop' : 'Edit workshop'])
  })

  it('saves what was changed, stays on the page and says so', async () => {
    const onSave = server()
    render(<FormPageScreen onSave={onSave} />)
    screen.getByText('No unsaved changes')

    type('Places', '10')
    type('Price per person', '48.50')
    screen.getByText('2 unsaved changes')
    screen.getByText('$485')

    await press('Save changes')
    expect(onSave).toHaveBeenCalledTimes(1)
    expect(onSave).toHaveBeenCalledWith(expect.objectContaining({ places: '10', price: '48.50', room: 'studio-a' }))
    expect(screen.getByRole('status').textContent).toMatch(/^Changes saved at \d/)
    expect(field('Places').value).toBe('10')

    type('Places', '11')
    expect(screen.getByRole('status').textContent).toBe('')
    screen.getByText('1 unsaved change')
  })

  it('saves nothing with an error, lists every one and moves the focus to the list', async () => {
    const onSave = server()
    render(<FormPageScreen onSave={onSave} />)
    type('Name', ' ')
    type('Places', '4')
    type('Price per person', 'free')
    await press('Save changes')

    expect(onSave).not.toHaveBeenCalled()
    const list = summary('Fix 3 fields to save')
    expect(document.activeElement).toBe(list)
    expect(within(list).getAllByRole('link').map((link) => link.textContent)).toEqual([
      'Enter a name for the workshop',
      '5 people have booked. Enter 5 or more.',
      'Enter an amount like 45 or 45.50',
    ])
    expect(field('Places').getAttribute('aria-invalid')).toBe('true')
    expect(under('Places')).toBe('5 people have booked. Enter 5 or more.')

    fireEvent.click(within(list).getByRole('link', { name: '5 people have booked. Enter 5 or more.' }))
    expect(document.activeElement).toBe(field('Places'))
  })

  it('marks a field as fixed while people type, and saves when all are', async () => {
    const onSave = server()
    render(<FormPageScreen onSave={onSave} />)
    type('Places', '')
    type('Price per person', '')
    await press('Save changes')

    type('Places', '8')
    within(summary('Fix 1 field to save')).getByText('Places: fixed')
    expect(under('Places')).toBe('5 are booked.')
    type('Price per person', '0')
    summary('All fixed. Save again.')

    await press('Save changes')
    expect(onSave).toHaveBeenCalledTimes(1)
    expect(screen.queryByRole('group', { name: /fix/i })).toBeNull()
  })

  it('checks a field when people leave it, not before', () => {
    render(<FormPageScreen />)
    type('Name', '')
    expect(field('Name').getAttribute('aria-invalid')).toBeNull()
    fireEvent.focusOut(field('Name'))
    expect(under('Name')).toBe('Enter a name for the workshop')
    screen.getByText('1 field to fix')
    type('Name', 'Bowls')
    expect(field('Name').getAttribute('aria-invalid')).toBeNull()
  })

  it('checks the places again when the room changes', () => {
    render(<FormPageScreen />)
    choose(/Kiln room/)
    expect(under('Places')).toBe('Kiln room has 8 seats. Enter 8 or fewer, or choose a larger room.')
    choose(/Courtyard/)
    expect(under('Places')).toBe('5 are booked.')
  })

  it('does not save a date it cannot read', async () => {
    const onSave = server()
    render(<FormPageScreen onSave={onSave} />)
    const date = field('Date')
    act(() => date.focus())
    type('Date', 'soon')
    act(() => date.blur())
    expect(under('Date')).toBe('Enter a date like 03/13/2027')

    await press('Save changes')
    expect(onSave).not.toHaveBeenCalled()
    within(summary('Fix 1 field to save')).getByRole('link', { name: 'Enter a date like 03/13/2027' })

    act(() => date.focus())
    type('Date', '03/20/2027')
    act(() => date.blur())
    summary('All fixed. Save again.')
    screen.getByText('Saturday, March 20, 10:00 AM to 12:30 PM')
  })

  it('shows a value the server refuses like any other error, until it changes', async () => {
    const taken = 'Courtyard is taken on March 13. Choose another room or date.'
    render(<FormPageScreen onSave={server({ room: taken })} />)
    choose(/Courtyard/)
    await press('Save changes')

    const list = summary('Fix 1 field to save')
    expect(document.activeElement).toBe(list)
    fireEvent.click(within(list).getByRole('link', { name: taken }))
    const courtyard = screen.getByRole('radio', { name: /Courtyard/ })
    expect(document.activeElement).toBe(courtyard)
    fireEvent.focusOut(courtyard)
    summary('Fix 1 field to save')
    type('Date', '03/14/2027')
    summary('All fixed. Save again.')
  })

  it('keeps every value when saving fails, and saves on the next try', async () => {
    const onSave = server(new Error('offline'), undefined)
    render(<FormPageScreen onSave={onSave} />)
    type('Places', '9')
    await press('Save changes')

    expect(screen.getByRole('alert').textContent).toContain('The changes were not saved')
    expect(field('Places').value).toBe('9')
    await press('Try again')
    expect(onSave).toHaveBeenCalledTimes(2)
    expect(screen.queryByRole('alert')).toBeNull()
    expect(screen.getByRole('status').textContent).toMatch(/^Changes saved/)
  })

  it('opens on a failed save with the changes still in the fields', () => {
    render(<FormPageScreen state="error" />)
    screen.getByRole('alert')
    button('Try again')
    expect(field('Places').value).toBe('10')
    screen.getByText('2 unsaved changes')
  })

  it('leaves at once with nothing changed', () => {
    render(<FormPageScreen />)
    expect(fireEvent.click(screen.getByRole('link', { name: 'Cancel' }))).toBe(true)
    expect(screen.queryByRole('alertdialog')).toBeNull()
    expect(window.dispatchEvent(new Event('beforeunload', { cancelable: true }))).toBe(true)
  })

  it('asks before unsaved changes are lost', async () => {
    render(<FormPageScreen />)
    type('Places', '9')
    expect(window.dispatchEvent(new Event('beforeunload', { cancelable: true }))).toBe(false)

    fireEvent.click(screen.getByRole('link', { name: 'Workshops' }))
    const dialog = within(screen.getByRole('alertdialog', { name: 'Leave without saving?' }))
    dialog.getByText('You have 1 unsaved change. It will be lost.')
    fireEvent.click(dialog.getByRole('button', { name: 'Keep editing' }))
    expect(screen.queryByRole('alertdialog')).toBeNull()
    expect(field('Places').value).toBe('9')
    expect(window.location.hash).toBe('')

    fireEvent.click(screen.getByRole('link', { name: 'Workshops' }))
    fireEvent.click(button('Discard changes'))
    // jsdom follows a link on the page in a later task.
    await vi.waitFor(() => expect(window.location.hash).toBe('#workshops'))
    expect(field('Places').value).toBe('12')
    screen.getByText('No unsaved changes')
  })

  it('creates a workshop from an empty form', async () => {
    const onSave = server()
    render(<FormPageScreen state="empty" onSave={onSave} />)
    expect(field('Name').value).toBe('')
    expect(document.querySelector('[aria-invalid=true]')).toBeNull()

    await press('Create workshop')
    expect(within(summary('Fix 7 fields to save')).getAllByRole('link')).toHaveLength(7)

    type('Name', 'Linocut cards')
    type('Category', 'printmaking')
    type('Date', '04/10/2027')
    act(() => field('Starts').focus())
    type('Starts', '2 pm')
    act(() => field('Starts').blur())
    choose(/Studio A/)
    type('Places', '6')
    type('Price per person', '30')
    summary('All fixed. Save again.')
    screen.getByText('Saturday, April 10, 2:00 PM to 4:00 PM')

    await press('Create workshop')
    expect(onSave).toHaveBeenCalledWith(expect.objectContaining({ name: 'Linocut cards', start: 14 * 60, places: '6' }))
    expect(screen.getByRole('status').textContent).toMatch(/^Workshop created at/)
  })

  it('shows the labels and no field or button while loading', () => {
    render(<FormPageScreen state="loading" />)
    expect(screen.getByRole('status').textContent).toBe('Loading the workshop')
    screen.getByRole('heading', { name: 'When and where' })
    screen.getByText('Price per person')
    expect(screen.queryByRole('textbox')).toBeNull()
    expect(screen.queryByRole('button')).toBeNull()
  })
})
