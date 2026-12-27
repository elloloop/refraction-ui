// @vitest-environment jsdom
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import Settings, { type SettingsProps } from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

/** Longer than the screen's own stand-in for a request takes. */
const ANSWERED = 1000

let root: Root
let online = true

beforeEach(() => {
  vi.useFakeTimers()
  online = true
  vi.spyOn(navigator, 'onLine', 'get').mockImplementation(() => online)
  vi.spyOn(console, 'error')
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  vi.useRealTimers()
  // React reports elements that a browser would move, a missing key and the like here.
  const reported = [...vi.mocked(console.error).mock.calls]
  vi.restoreAllMocks()
  expect(reported).toEqual([])
})

async function show(props: SettingsProps = {}) {
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<Settings {...props} />))
}

const text = () => document.body.textContent ?? ''
const nameOf = (element: Element) => (element.getAttribute('aria-label') ?? element.textContent ?? '').trim()

function find<T extends HTMLElement = HTMLButtonElement>(selector: string, name: string): T {
  const found = [...document.querySelectorAll<T>(selector)].find((element) => nameOf(element).startsWith(name))
  if (!found) throw new Error(`No ${selector} called "${name}"`)
  return found
}

function labelled<T extends HTMLElement = HTMLInputElement>(label: string): T {
  const control = document.getElementById(find<HTMLLabelElement>('label', label).htmlFor)
  if (!control) throw new Error(`Nothing is labelled "${label}"`)
  return control as T
}

const press = (element: HTMLElement) => act(async () => element.click())
const answer = () => act(async () => vi.advanceTimersByTimeAsync(ANSWERED))
const open = (section: string) => press(find('nav button', section))
const dialog = () => document.querySelector<HTMLElement>('[role="dialog"], [role="alertdialog"]')

async function fill(control: HTMLInputElement | HTMLSelectElement, value: string) {
  const isSelect = control instanceof HTMLSelectElement
  const prototype = isSelect ? HTMLSelectElement.prototype : HTMLInputElement.prototype
  await act(async () => {
    Object.getOwnPropertyDescriptor(prototype, 'value')!.set!.call(control, value)
    control.dispatchEvent(new Event(isSelect ? 'change' : 'input', { bubbles: true }))
  })
}

it.each(['ready', 'loading', 'empty', 'error'] as const)('has one main heading when it is %s', async (state) => {
  await show({ state })
  expect([...document.querySelectorAll('h1')].map(nameOf)).toEqual(['Settings'])
})

it('keeps the navigation and says so while it loads', async () => {
  await show({ state: 'loading' })
  expect(document.querySelector('[aria-busy="true"]')).not.toBeNull()
  expect(find('nav button', 'Members')).toBeTruthy()
  expect(document.querySelector('input')).toBeNull()
})

it('loads again after an error', async () => {
  await show({ state: 'error' })
  await press(find('button', 'Try again'))
  await answer()
  expect(labelled('Name').value).toBe('Ines Moreau')
})

it('offers to invite when nobody else is here, in one place', async () => {
  await show({ state: 'empty' })
  expect(text()).toContain('Nobody else is here yet')
  expect([...document.querySelectorAll('button')].filter((button) => nameOf(button) === 'Invite people')).toHaveLength(1)
})

it('saves typed settings with the button, after checking them', async () => {
  await show()
  await open('General')
  await fill(labelled('Address'), 'Lark Field')
  await press(find('button', 'Save changes'))
  expect(text()).toContain('Use 3 to 30 small letters')
  expect(document.activeElement).toBe(labelled('Address'))
  await fill(labelled('Address'), 'lark-field')
  await press(find('button', 'Save changes'))
  await answer()
  expect(find('[role="status"]', 'Saved')).toBeTruthy()
  await open('Members')
  expect(dialog()).toBeNull()
})

it('asks before typed text is lost', async () => {
  await show()
  await fill(labelled('Name'), 'Ines M.')
  await open('Members')
  expect(nameOf(dialog()!)).toContain('Leave without saving?')
  await press(find('button', 'Keep editing'))
  expect(labelled('Name').value).toBe('Ines M.')
  await open('Members')
  await press(find('button', 'Discard changes'))
  expect(find('h2', 'Members')).toBeTruthy()
  await open('Profile')
  expect(labelled('Name').value).toBe('Ines Moreau')
})

it('saves a switch at once, and puts it back when that fails', async () => {
  await show()
  await open('Notifications')
  const mentions = labelled<HTMLButtonElement>('Somebody mentions me')
  await press(mentions)
  await answer()
  expect(mentions.getAttribute('aria-checked')).toBe('false')
  online = false
  await press(mentions)
  expect(mentions.getAttribute('aria-checked')).toBe('true')
  await answer()
  expect(mentions.getAttribute('aria-checked')).toBe('false')
  expect(text()).toContain('Not saved')
})

it('asks before a setting signs other people out', async () => {
  await show()
  await open('Permissions')
  const twoStep = labelled<HTMLButtonElement>('Everybody needs two-step sign-in')
  await press(twoStep)
  expect(twoStep.getAttribute('aria-checked')).toBe('false')
  expect(nameOf(dialog()!)).toContain('Owen Hart and Mei Tanaka')
  await press(find('[role="alertdialog"] button', 'Require two-step sign-in'))
  expect(twoStep.getAttribute('aria-checked')).toBe('true')
})

it('invites people', async () => {
  await show()
  await open('Members')
  await press(find('button', 'Invite people'))
  const invite = () => press(find('[role="dialog"] button', 'Invite people'))
  await fill(labelled('Email addresses'), 'noor@, tomas@larkfield.example')
  await invite()
  expect(text()).toContain('noor@ is not an email address.')
  await fill(labelled('Email addresses'), 'noor@larkfield.example, tomas@larkfield.example')
  await invite()
  expect(text()).toContain('tomas@larkfield.example is already here.')
  await fill(labelled('Email addresses'), 'noor@larkfield.example, juno@larkfield.example')
  await invite()
  await answer()
  expect(dialog()).toBeNull()
  expect(document.querySelectorAll('main li [aria-label^="Role of"]')).toHaveLength(7)
})

it('keeps the dialog and what was typed when the invitation fails', async () => {
  await show()
  await open('Members')
  await press(find('button', 'Invite people'))
  await fill(labelled('Email addresses'), 'noor@larkfield.example')
  online = false
  await press(find('[role="dialog"] button', 'Invite people'))
  await answer()
  expect(find('[role="alert"]', 'The invitations were not sent')).toBeTruthy()
  expect(labelled('Email addresses').value).toBe('noor@larkfield.example')
})

it('deletes the workspace only when its name is typed', async () => {
  await show()
  await open('General')
  await press(find('button', 'Delete workspace'))
  const confirm = () => press(find('[role="alertdialog"] button', 'Delete workspace'))
  await confirm()
  expect(text()).toContain('This has to be exactly Larkfield Studio.')
  await fill(labelled('Type Larkfield Studio'), 'Larkfield Studio')
  await confirm()
  await answer()
  expect([...document.querySelectorAll('h1')].map(nameOf)).toEqual(['Larkfield Studio is deleted'])
})

it('hands the workspace over, and then you are an admin', async () => {
  await show()
  await open('General')
  await press(find('button', 'Transfer workspace'))
  const confirm = () => press(find('[role="alertdialog"] button', 'Transfer workspace'))
  await confirm()
  expect(text()).toContain('Choose who becomes the owner.')
  await fill(labelled<HTMLSelectElement>('New owner'), 'priya@larkfield.example')
  await confirm()
  await answer()
  expect(text()).not.toContain('Transfer or delete')
  await open('Profile')
  expect(find('button', 'Delete account').disabled).toBe(false)
})

it('leaves out the settings that your role cannot change', async () => {
  await show({ yourRole: 'Admin' })
  await open('General')
  expect(text()).not.toContain('Transfer or delete')
  await act(async () => root.render(<Settings yourRole="Member" />))
  expect([...document.querySelectorAll('nav button')]).toHaveLength(3)
})

it('opens a section from the list on a phone and goes back to the same row', async () => {
  await show()
  await open('Preferences')
  expect(document.activeElement?.textContent).toContain('How the app looks')
  await press(find('section button', 'Settings'))
  expect(nameOf(document.activeElement!)).toContain('Preferences')
})
