// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import LandingPage from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const EMAIL = 'studio@wrenstreet.example'

let root: Root

beforeEach(() => {
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
})

async function show(props: React.ComponentProps<typeof LandingPage> = {}) {
  await act(async () => root.render(<LandingPage {...props} />))
}

const nameOf = (element: Element) => (element.getAttribute('aria-label') ?? element.textContent ?? '').trim()

function button(name: string, within: ParentNode = document): HTMLButtonElement {
  const found = [...within.querySelectorAll('button')].find((element) => nameOf(element) === name)
  if (!found) throw new Error(`No button called "${name}"`)
  return found
}

const forms = () => [...document.querySelectorAll('form')]
const emailField = (form: ParentNode) => form.querySelector<HTMLInputElement>('input[type="email"]')!
const pageText = () => document.body.textContent ?? ''
const kilnFill = () => document.querySelector('[aria-label="How full the kiln is"]')!.getAttribute('aria-valuenow')

async function press(element: HTMLElement) {
  await act(async () => element.click())
}

async function type(input: HTMLInputElement, text: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(input, text)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

async function signUp(form: HTMLFormElement, email: string) {
  await type(emailField(form), email)
  await press(form.querySelector<HTMLButtonElement>('button[type="submit"]')!)
}

describe('LandingPage', () => {
  it('says once, in the only h1, what the product is and for whom', async () => {
    await show()
    const titles = document.querySelectorAll('h1')
    expect(titles).toHaveLength(1)
    expect(titles[0].textContent).toBe('The firing plan for shared pottery studios')
  })

  it('has a section for every link of the bar', async () => {
    await show()
    const links = [...document.querySelectorAll('nav ul a')].map((link) => link.getAttribute('href')!)
    expect(links).toEqual(['#how', '#price', '#questions'])
    for (const link of links) expect(document.querySelector(link)).not.toBeNull()
  })

  it('gives three reasons or fewer', async () => {
    await show()
    expect(document.querySelectorAll('article').length).toBeLessThanOrEqual(3)
  })
})

describe('the main action', () => {
  it('sends the email and the free plan, then says what comes next', async () => {
    const onStart = vi.fn(async () => {})
    await show({ onStart })
    await signUp(forms()[0], ` ${EMAIL} `)
    expect(onStart).toHaveBeenCalledExactlyOnceWith(EMAIL, 'one-kiln')
    expect(forms()).toHaveLength(0)
    expect(document.activeElement?.textContent).toContain(`We sent a link to ${EMAIL}`)
  })

  it('works from the form at the end of the page too', async () => {
    const onStart = vi.fn(async () => {})
    await show({ onStart })
    await signUp(forms()[1], EMAIL)
    expect(onStart).toHaveBeenCalledTimes(1)
    expect(document.activeElement?.closest('section')?.textContent).toContain('Plan your next firing')
  })

  it('asks for an email address that can work, and sends nothing', async () => {
    const onStart = vi.fn(async () => {})
    await show({ onStart })
    await signUp(forms()[0], 'studio')
    expect(onStart).not.toHaveBeenCalled()
    const field = emailField(forms()[0])
    expect(document.activeElement).toBe(field)
    expect(field.getAttribute('aria-invalid')).toBe('true')
    expect(document.getElementById(field.getAttribute('aria-describedby')!)?.textContent).toContain('Enter an email address')
    expect(document.querySelectorAll('[role="alert"]')).toHaveLength(1)
  })

  it('keeps the cursor in the field while a wrong address is put right', async () => {
    await show()
    await signUp(forms()[0], 'studio')
    await type(emailField(forms()[0]), EMAIL)
    expect(document.activeElement).toBe(emailField(forms()[0]))
    expect(document.querySelector('[role="alert"]')).toBeNull()
  })

  it('takes one press while it is sending', async () => {
    let finish = () => {}
    const onStart = vi.fn(() => new Promise<void>((resolve) => (finish = resolve)))
    await show({ onStart })
    await signUp(forms()[0], EMAIL)
    await act(async () => forms()[1].requestSubmit())
    expect(onStart).toHaveBeenCalledTimes(1)
    await act(async () => finish())
    expect(pageText()).toContain('Check your email')
  })

  it('goes back to the filled field to change the address', async () => {
    await show()
    await signUp(forms()[0], EMAIL)
    await press(button('Use another email'))
    expect(document.activeElement).toBe(emailField(forms()[0]))
    expect(emailField(forms()[0]).value).toBe(EMAIL)
  })

  it('keeps the email when the server does not answer, and tries again', async () => {
    const onStart = vi.fn(async () => {}).mockRejectedValueOnce(new Error('offline'))
    await show({ onStart })
    await signUp(forms()[0], EMAIL)
    expect(document.querySelector('[role="alert"]')?.textContent).toContain('Your studio was not created')
    expect(emailField(forms()[0]).value).toBe(EMAIL)
    await press(button('Try again'))
    expect(onStart).toHaveBeenCalledTimes(2)
    expect(pageText()).toContain('Check your email')
  })

  it('leads from the bar and the plans to the form at the top', async () => {
    await show()
    await press(button('Start free', document.querySelector('header')!))
    expect(document.activeElement).toBe(emailField(forms()[0]))
    await press(button('Try Studio for 30 days'))
    expect(document.activeElement).toBe(emailField(forms()[0]))
    expect(forms()[0].textContent).toContain('30 days free, then £18 a month')
  })

  it('starts the plan that was chosen', async () => {
    const onStart = vi.fn(async () => {})
    await show({ onStart })
    await press(button('Try Studio for 30 days'))
    await signUp(forms()[0], EMAIL)
    expect(onStart).toHaveBeenCalledWith(EMAIL, 'studio')
  })
})

describe('the error state', () => {
  it('shows the problem beside the kept email, and leaves with the next state', async () => {
    await show({ state: 'error' })
    expect(document.querySelectorAll('[role="alert"]')).toHaveLength(1)
    expect(emailField(forms()[0]).value).toBe(EMAIL)
    await show({ state: 'ready' })
    expect(document.querySelector('[role="alert"]')).toBeNull()
    expect(emailField(forms()[0]).value).toBe('')
  })
})

describe('the product on the page', () => {
  it('fills the kiln until it is worth firing', async () => {
    await show()
    expect(kilnFill()).toBe('59')
    expect(pageText()).toContain('Filling up')
    await press(button('Put in: Serving bowl'))
    expect(pageText()).toContain('Message to Joel')
    await press(button('Put in: Three small cups'))
    await press(button('Put in: Teapot'))
    expect(kilnFill()).toBe('93')
    expect(pageText()).toContain('Ready to fire')
  })

  it.each([
    [['Serving bowl', 'Three small cups', 'Teapot']],
    [['Serving bowl', 'Teapot', 'Three small cups']],
    [['Three small cups', 'Serving bowl', 'Teapot']],
    [['Three small cups', 'Teapot', 'Serving bowl']],
    [['Teapot', 'Serving bowl', 'Three small cups']],
    [['Teapot', 'Three small cups', 'Serving bowl']],
  ])('finds a shelf for every piece in the order %j', async (order) => {
    await show()
    for (const name of order) await press(button(`Put in: ${name}`))
    const drawing = document.querySelector('[role="img"]')!.getAttribute('aria-label')
    for (const name of order) expect(drawing).toContain(name.toLowerCase())
    expect(kilnFill()).toBe('93')
  })

  it('takes a piece out again', async () => {
    await show()
    await press(button('Put in: Teapot'))
    await press(button('Take out: Teapot'))
    expect(kilnFill()).toBe('59')
    expect(pageText()).not.toContain('Message to Priya')
  })
})

describe('the sums', () => {
  it('adds up the bill and the saving', async () => {
    await show()
    // 48% and 39% of a £8.00 shelf, each in two firings.
    const fees = [...document.querySelectorAll('tbody tr')].map((row) => row.lastElementChild?.textContent)
    expect(fees).toEqual(['£3.84', '£3.84', '£3.12', '£3.12', '£13.92'])
    // 2 firings of 62 kWh at 27p.
    expect(pageText()).toContain('£33.48 saved that week')
  })

  it('shows the price for a year', async () => {
    await show()
    const yearly = [...document.querySelectorAll<HTMLElement>('[role="radio"]')].find((option) => nameOf(option).startsWith('Yearly'))!
    await press(yearly)
    const studio = document.querySelector('[role="group"][aria-label="Studio"]')!
    expect(studio.textContent).toContain('£180')
    expect(studio.textContent).toContain('£15 a month, billed once')
  })
})
