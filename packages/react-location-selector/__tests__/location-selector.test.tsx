// @vitest-environment jsdom
import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { LocationSelector } from '../src/location-selector.js'

describe('LocationSelector (React SSR)', () => {
  it('renders country and language selects with visible labels', () => {
    const html = renderToString(React.createElement(LocationSelector, {}))
    expect(html).toContain('name="country"')
    expect(html).toContain('name="language"')
    expect(html).toContain('>Country</label>')
    expect(html).toContain('>Language</label>')
  })

  it('associates each label with its select via matching for/id', () => {
    const html = renderToString(React.createElement(LocationSelector, {}))
    const countryFor = html.match(/for="(location-sel-country-[^"]+)"/)
    const languageFor = html.match(/for="(location-sel-language-[^"]+)"/)
    expect(countryFor).not.toBeNull()
    expect(languageFor).not.toBeNull()
    expect(html).toContain(`id="${countryFor![1]}"`)
    expect(html).toContain(`id="${languageFor![1]}"`)
  })

  it('renders i18n country options', () => {
    const html = renderToString(React.createElement(LocationSelector, {}))
    // Non-default options render plain; the default (US) carries selected.
    expect(html).toContain('<option value="GB">United Kingdom</option>')
    expect(html).toContain('<option value="IN">India</option>')
    expect(html).toContain('<option value="US" selected="">United States</option>')
  })

  it('renders i18n language options', () => {
    const html = renderToString(React.createElement(LocationSelector, {}))
    expect(html).toContain('<option value="hi">Hindi</option>')
    expect(html).toContain('<option value="fr">French</option>')
  })

  it('marks the default country and language options as selected', () => {
    // React SSR injects `selected` after `value` on the option matching the
    // controlled select's value.
    const html = renderToString(
      React.createElement(LocationSelector, { defaultCountry: 'GB', defaultLanguage: 'hi' }),
    )
    expect(html).toContain('<option value="GB" selected="">')
    expect(html).toContain('<option value="hi" selected="">')
  })

  it('puts the two side by side where each has room, whatever the window', () => {
    const html = renderToString(React.createElement(LocationSelector, {}))
    expect(html).toContain('flex flex-wrap')
    expect(html.match(/min-w-\[min\(100%,12rem\)\]/g)).toHaveLength(2)
    expect(html).not.toContain('sm:')
  })

  it('appends a custom className to the wrapper', () => {
    const html = renderToString(React.createElement(LocationSelector, { className: 'my-selector' }))
    expect(html).toContain('my-selector')
    expect(html).toContain('flex flex-wrap')
  })

  it('offers your own countries and languages', () => {
    const html = renderToString(
      React.createElement(LocationSelector, {
        countries: [{ code: 'DE', name: 'Deutschland' }],
        languages: [{ code: 'de', name: 'Deutsch' }],
        defaultCountry: 'DE',
        defaultLanguage: 'de',
      }),
    )
    expect(html.match(/<option/g)).toHaveLength(2)
    expect(html).toContain('<option value="DE" selected="">Deutschland</option>')
    expect(html).toContain('<option value="de" selected="">Deutsch</option>')
  })

  it('takes its labels in your own words', () => {
    const html = renderToString(React.createElement(LocationSelector, { labels: { country: 'Land' } }))
    expect(html).toContain('>Land</label>')
    expect(html).toContain('>Language</label>')
  })

  it('disables both fields', () => {
    const html = renderToString(React.createElement(LocationSelector, { disabled: true }))
    expect(html.match(/<select[^>]* disabled=""/g)).toHaveLength(2)
  })

  it('takes a default that arrives later, where the choice is not offered', () => {
    Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
    const countries = [
      { code: 'FR', name: 'France' },
      { code: 'JP', name: 'Japan' },
    ]
    const container = document.createElement('div')
    const root = createRoot(container)
    const chosen = () => container.querySelector('select')!.value
    act(() => root.render(<LocationSelector countries={countries} />))
    act(() => root.render(<LocationSelector countries={countries} defaultCountry="JP" />))
    expect(chosen()).toBe('JP')
    // One that is offered stays.
    act(() => root.render(<LocationSelector countries={countries} defaultCountry="FR" />))
    expect(chosen()).toBe('JP')
    act(() => root.unmount())
  })
})
