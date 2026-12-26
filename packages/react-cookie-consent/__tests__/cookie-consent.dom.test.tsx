// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import type { TokenContract } from '@refraction-ui/shared'
import {
  COOKIE_CONSENT_DEFAULT_LABELS,
  CookieConsent,
  cookieConsentTokens,
  useCookieConsent,
  type CookieConsentConfig,
  type CookieConsentLabels,
  type CookieConsentProps,
  type UseCookieConsentResult,
} from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root
let consent: UseCookieConsentResult

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

function Page({ config, ...banner }: { config?: CookieConsentConfig } & Omit<CookieConsentProps, 'consent'>) {
  consent = useCookieConsent({ storage: undefined, ...config })
  return <CookieConsent consent={consent} {...banner} />
}

const draw = (config?: CookieConsentConfig) => act(() => root.render(<Page config={config} />))
const banner = () => container.querySelector<HTMLDivElement>('[role="dialog"]')
const button = (name: string) => [...container.querySelectorAll('button')].find((candidate) => (candidate.getAttribute('aria-label') ?? candidate.textContent) === name)!
const press = (name: string) => act(() => button(name).click())

describe('CookieConsent in a browser', () => {
  it('goes away with everything allowed, or with only what is required', () => {
    const onChange = vi.fn()
    draw({ onChange })
    press('Accept all')
    expect(banner()).toBeNull()
    expect(onChange).toHaveBeenLastCalledWith({ necessary: true, preferences: true, analytics: true, marketing: true })
    act(() => consent.reset())
    press('Reject all')
    expect(banner()).toBeNull()
    expect(onChange).toHaveBeenLastCalledWith({ necessary: true, preferences: false, analytics: false, marketing: false })
  })

  it('has a switch for each category but the required one, and saves what they say', () => {
    const onChange = vi.fn()
    draw({ onChange })
    press('Customize')
    expect(banner()!.textContent).toContain('Cookie preferences')
    expect(banner()!.textContent).toContain('Always on')
    expect(banner()!.querySelectorAll('[role="switch"]')).toHaveLength(3)

    const analytics = button('Analytics')
    expect(analytics.getAttribute('aria-checked')).toBe('false')
    expect(document.getElementById(analytics.getAttribute('aria-describedby')!)!.textContent).toBe('Helps us understand how the site is used.')
    expect(analytics.className).toContain('bg-[var(--rfr-switch-bg,')
    press('Analytics')
    expect(button('Analytics').getAttribute('aria-checked')).toBe('true')
    expect(button('Analytics').className).toContain('bg-[var(--rfr-switch-bg-checked,')

    press('Save preferences')
    expect(banner()).toBeNull()
    expect(onChange).toHaveBeenLastCalledWith({ necessary: true, preferences: false, analytics: true, marketing: false })
  })

  it('takes the focus along between its two views, and none when it appears', () => {
    draw()
    expect(document.activeElement).toBe(document.body)
    press('Customize')
    expect(document.activeElement!.textContent).toBe('Cookie preferences')
    press('← Back')
    expect(document.activeElement).toBe(button('Customize'))
  })

  it('says every word it is given, and keeps the English ones for the rest', () => {
    const labels = Object.fromEntries(
      Object.keys(COOKIE_CONSENT_DEFAULT_LABELS).map((name) => [name, `my ${name}`]),
    ) as unknown as CookieConsentLabels
    const categories = [{ id: 'necessary', label: 'Signing in', required: true }]
    act(() => root.render(<Page config={{ categories }} labels={labels} />))
    expect(banner()!.getAttribute('aria-label')).toBe('my banner')
    const prompt = banner()!.textContent
    press('my customize')
    const said = `${prompt}${banner()!.textContent}`
    for (const [name, label] of Object.entries(labels)) if (name !== 'banner') expect(said).toContain(label)
    for (const label of Object.values(COOKIE_CONSENT_DEFAULT_LABELS)) expect(said).not.toContain(label)

    press('my back')
    act(() => root.render(<Page labels={{ customize: 'Choose' }} />))
    expect(button('Choose')).toBeDefined()
    expect(button('Reject all')).toBeDefined()
  })

  it('hands out its custom properties like every other component', () => {
    const contract: TokenContract = cookieConsentTokens
    expect(contract.name).toBe('cookie-consent')
  })
})
