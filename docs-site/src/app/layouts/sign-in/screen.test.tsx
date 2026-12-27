// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import SignInScreen from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root

async function show(props: React.ComponentProps<typeof SignInScreen> = {}) {
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<SignInScreen {...props} />))
}

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  vi.useRealTimers()
})

const headings = () => [...document.querySelectorAll('h1')].map((heading) => heading.textContent)
const text = () => document.body.textContent ?? ''

function field(label: string): HTMLInputElement {
  const found = [...document.querySelectorAll('label')].find((each) => each.textContent === label)
  if (!found) throw new Error(`No field called "${label}"`)
  return document.getElementById(found.htmlFor) as HTMLInputElement
}

/** What a field is described by: its error, or else its hint. */
const descriptionOf = (input: Element) =>
  document.getElementById(input.getAttribute('aria-describedby') ?? '')?.textContent ?? null

function control(name: string): HTMLButtonElement {
  const found = [...document.querySelectorAll<HTMLButtonElement>('button, a')].find(
    (each) => each.textContent!.trim() === name,
  )
  if (!found) throw new Error(`No button or link called "${name}"`)
  return found
}

const press = (name: string) => act(async () => control(name).click())
/** Lets the time pass that the sample service takes to answer. */
const pass = (seconds: number) => act(async () => vi.advanceTimersByTime(seconds * 1000))

async function type(input: HTMLInputElement, value: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(input, value)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

const codeBoxes = () => [...document.querySelectorAll<HTMLInputElement>('[role="group"] input')]
/** A code that is pasted, or filled in by the phone, arrives in the first box. */
const enterCode = async (code: string) => {
  await type(codeBoxes()[0], code)
  await pass(1)
}

describe('Sign in', () => {
  it.each(['ready', 'loading', 'error'] as const)('has one main heading when %s', async (state) => {
    await show({ state })
    expect(headings()).toEqual(['Sign in to Larkmere'])
  })

  it.each([
    ['sign-in', 'Sign in to Larkmere'],
    ['create-account', 'Create your Larkmere account'],
    ['forgot-password', 'Reset your password'],
    ['code', 'Check your email'],
    ['new-password', 'Choose a new password'],
    ['done', 'You are signed in'],
  ] as const)('has one main heading in the view %s', async (view, heading) => {
    await show({ view })
    expect(headings()).toEqual([heading])
  })

  it('signs in and says where the person lands', async () => {
    await show()
    await type(field('Email'), 'sam@example.com')
    await type(field('Password'), 'a long enough secret')
    await press('Sign in')
    expect(control('Signing in…').disabled).toBe(true)
    await pass(1)
    expect(headings()).toEqual(['You are signed in'])
    expect(text()).toContain('Next you see Spring launch plan')
    expect(document.activeElement?.tagName).toBe('H1')
  })

  it('signs in with a provider', async () => {
    await show()
    await press('Continue with Microsoft')
    await pass(1)
    expect(headings()).toEqual(['You are signed in'])
  })

  it('says what is missing and goes to the first wrong field', async () => {
    await show()
    await press('Sign in')
    expect(descriptionOf(field('Email'))).toBe('Enter your email address')
    expect(descriptionOf(field('Password'))).toBe('Enter your password')
    expect(document.activeElement).toBe(field('Email'))

    await type(field('Email'), 'sam')
    expect(descriptionOf(field('Email'))).toBeNull()
    await press('Sign in')
    expect(descriptionOf(field('Email'))).toBe('Enter an email address, like name@example.com')
  })

  it('refuses without telling which of the two was wrong, and keeps the email', async () => {
    await show()
    await type(field('Email'), 'sam@example.com')
    await type(field('Password'), 'wrong')
    await press('Sign in')
    await pass(1)
    expect(document.querySelector('[role="alert"]')?.textContent).toContain('The email or password is not right')
    expect(field('Email').value).toBe('sam@example.com')
    expect(field('Password').value).toBe('')
    expect(document.activeElement).toBe(field('Password'))
  })

  it('waits for the answer in the loading state', async () => {
    await show({ state: 'loading' })
    expect(control('Signing in…').disabled).toBe(true)
    expect(control('Continue with Google').disabled).toBe(true)
    expect(field('Email').readOnly).toBe(true)
  })

  it('shows the refusal in the error state', async () => {
    await show({ state: 'error' })
    expect(document.querySelector('[role="alert"]')?.textContent).toContain('The email or password is not right')
  })
})

describe('Autocomplete', () => {
  it('tells password managers what each field is for', async () => {
    await show()
    expect(field('Email').autocomplete).toBe('username')
    expect(field('Password').autocomplete).toBe('current-password')
    await press('Create an account')
    expect(field('Email').autocomplete).toBe('email')
    expect(field('Password').autocomplete).toBe('new-password')
  })

  it('offers the code from the email in the first box', async () => {
    await show({ view: 'code' })
    expect(codeBoxes()[0].autocomplete).toBe('one-time-code')
  })

  it('names the account that a new password belongs to', async () => {
    await show({ view: 'new-password' })
    expect(document.querySelector<HTMLInputElement>('[autocomplete="username"]')?.value).toBe('maya@example.com')
    expect(field('New password').autocomplete).toBe('new-password')
  })
})

describe('Code from an email', () => {
  it('keeps the email, promises no account, and signs in at the last digit', async () => {
    await show()
    await type(field('Email'), 'sam@example.com')
    await press('Email me a code')
    await pass(1)
    expect(headings()).toEqual(['Check your email'])
    expect(text()).toContain('If sam@example.com has an account, a 6-digit code is on its way')
    expect(document.activeElement).toBe(codeBoxes()[0])

    await enterCode('482913')
    expect(headings()).toEqual(['You are signed in'])
  })

  it('needs an address first', async () => {
    await show()
    await press('Email me a code')
    expect(descriptionOf(field('Email'))).toBe('Enter your email address')
    expect(document.activeElement).toBe(field('Email'))
  })

  it('empties the boxes after a wrong code', async () => {
    await show({ view: 'code' })
    await enterCode('000000')
    expect(text()).toContain('That code is not right')
    expect(codeBoxes().map((box) => box.value).join('')).toBe('')
    expect(document.activeElement).toBe(codeBoxes()[0])
  })

  it('sends another code only after a wait, and waits longer the next time', async () => {
    await show({ view: 'code' })
    expect(control('Send a new code in 0:30').disabled).toBe(true)
    await pass(29)
    expect(control('Send a new code in 0:01').disabled).toBe(true)
    await pass(1)
    await press('Send a new code')
    await pass(1)
    expect(document.querySelector('[role="status"]')?.textContent).toBe(
      'New code sent. The earlier one no longer works.',
    )
    // The minute begins with the answer, part of a second ago.
    expect(control('Send a new code in 1:00').disabled).toBe(true)
  })

  it('goes back to change the address', async () => {
    await show({ view: 'code' })
    await press('Change email')
    expect(field('Email').value).toBe('maya@example.com')
    expect(document.activeElement).toBe(field('Email'))
  })
})

describe('Create an account', () => {
  it('asks for a code, then opens the new account', async () => {
    await show()
    await press('Create an account')
    await type(field('Email'), 'new@example.com')
    await type(field('Password'), 'short')
    await press('Create account')
    expect(descriptionOf(field('Password'))).toBe('Use at least 12 characters')

    await type(field('Password'), 'a long enough secret')
    await press('Create account')
    await pass(1)
    expect(text()).toContain('A 6-digit code is on its way to new@example.com')
    await enterCode('482913')
    expect(headings()).toEqual(['Your account is ready'])
  })
})

describe('Forgotten password', () => {
  it('goes from the email over the code to a new password', async () => {
    await show()
    await type(field('Email'), 'sam@example.com')
    await press('Forgot password?')
    expect(field('Email').value).toBe('sam@example.com')
    await press('Send code')
    await pass(1)
    expect(text()).toContain('If sam@example.com has an account')
    await enterCode('482913')
    expect(headings()).toEqual(['Choose a new password'])

    await type(field('New password'), 'a long enough secret')
    await press('Save and sign in')
    await pass(1)
    expect(headings()).toEqual(['You are signed in'])
    expect(text()).toContain('Next you see Spring launch plan')
  })
})
