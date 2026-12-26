// @vitest-environment jsdom
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { renderToString } from 'react-dom/server'
import { hydrateRoot, type Root } from 'react-dom/client'
import type { CookieConsentConfig, CookieStorage } from '@refraction-ui/cookie-consent'
import { CookieConsent, useCookieConsent } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const KEY = 'rfr-cookie-consent'
const answered = JSON.stringify({ preferences: { necessary: true, analytics: true } })

const seen: boolean[] = []

function App({ config }: { config?: CookieConsentConfig }) {
  const consent = useCookieConsent(config)
  seen.push(consent.state.consented)
  return <main><p>Page</p><CookieConsent consent={consent} /></main>
}

let container: HTMLElement
let root: Root | undefined
let stored: Map<string, string>

/** The page as the server sends it: there is no localStorage there. */
function drawOnServer(ui: React.ReactElement): string {
  vi.stubGlobal('localStorage', undefined)
  const html = renderToString(ui)
  vi.stubGlobal('localStorage', {
    getItem: (key: string) => stored.get(key) ?? null,
    setItem: (key: string, value: string) => void stored.set(key, value),
    removeItem: (key: string) => void stored.delete(key),
  })
  return html
}

/** Hydrates it and returns everything React complained about. */
async function hydrate(html: string, ui: React.ReactElement): Promise<unknown[]> {
  const complaints: unknown[] = []
  const errors = vi.spyOn(console, 'error').mockImplementation((...args) => void complaints.push(args))
  container.innerHTML = html
  seen.length = 0
  await act(async () => {
    root = hydrateRoot(container, ui, { onRecoverableError: (error) => complaints.push(error) })
  })
  errors.mockRestore()
  return complaints
}

const banner = () => container.querySelector('[role="dialog"]')

beforeEach(() => {
  stored = new Map()
  container = document.createElement('div')
  document.body.appendChild(container)
})

afterEach(async () => {
  if (root) await act(async () => root!.unmount())
  root = undefined
  container.remove()
  vi.unstubAllGlobals()
})

it('starts from what the server drew, and applies the stored choice after it', async () => {
  const html = drawOnServer(<App />)
  expect(html).toContain('role="dialog"')
  stored.set(KEY, answered)

  expect(await hydrate(html, <App />)).toEqual([])
  expect(seen[0]).toBe(false)
  expect(seen.at(-1)).toBe(true)
  expect(banner()).toBeNull()
  expect(container.textContent).toBe('Page')
})

it('keeps asking who has not answered yet', async () => {
  const html = drawOnServer(<App />)

  expect(await hydrate(html, <App />)).toEqual([])
  expect(banner()).not.toBeNull()
  const accept = Array.from(container.querySelectorAll('button')).find((button) => button.textContent === 'Accept all')!
  await act(async () => accept.click())
  expect(banner()).toBeNull()
  expect(JSON.parse(stored.get(KEY)!).preferences.analytics).toBe(true)
})

it('draws no banner at all where a storage of your own knows the answer on the server', async () => {
  const storage: CookieStorage = { get: () => answered, set: () => {}, remove: () => {} }
  const html = drawOnServer(<App config={{ storage }} />)
  expect(html).not.toContain('role="dialog"')

  expect(await hydrate(html, <App config={{ storage }} />)).toEqual([])
  expect(seen).not.toContain(false)
  expect(banner()).toBeNull()
})
