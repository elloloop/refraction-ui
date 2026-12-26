import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { Mascot } from '../src/mascot.js'

const render = (props: Record<string, any> = {}) =>
  renderToString(React.createElement(Mascot, props))

describe('Mascot (SSR)', () => {
  it('renders an SVG with the mascot class and correct role', () => {
    const html = render()
    expect(html).toContain('<svg')
    expect(html).toContain('class="mascot')
    expect(html).toContain('role="img"')
    expect(html).toContain('aria-label="Mascot, happy"')
  })

  it('renders thinking eyes and mouth when mood is think', () => {
    const html = render({ mood: 'think' })
    expect(html).toContain('class="mascot-face-think"')
    expect(html).toContain('aria-label="Mascot, thinking"')
  })

  it('renders waving arm when mood is wave', () => {
    const html = render({ mood: 'wave' })
    expect(html).toContain('class="m-wave"')
    expect(html).toContain('aria-label="Mascot, waving"')
  })

  it('injects core CSS variables in style attribute', () => {
    const html = render({ mood: 'think' })
    expect(html).toContain('style="')
    expect(html).toContain('--rfr-mascot-shell:250 65% 55%')
  })

  it('does not hide the colours of the theme from what it draws', () => {
    const html = render()
    expect(html).not.toMatch(/--primary:/)
    expect(html).toContain('data-brand-colour')
  })

  it('takes a label of its own', () => {
    expect(render({ 'aria-label': 'Nothing to review' })).toContain('aria-label="Nothing to review"')
  })

  it('passes forward data attributes and HTML props', () => {
    const html = render({ 'data-testid': 'mascot-element', id: 'custom-mascot' })
    expect(html).toContain('data-testid="mascot-element"')
    expect(html).toContain('id="custom-mascot"')
  })
})
