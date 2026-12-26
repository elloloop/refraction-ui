import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { describe, expect, it } from 'vitest'
import { Spinner } from '../src/index.js'

const render = (props: React.ComponentProps<typeof Spinner> = {}) =>
  renderToString(React.createElement(Spinner, props))

describe('Spinner (React)', () => {
  it('says "Loading" to a screen reader and hides its drawing', () => {
    const html = render()
    expect(html).toContain('role="status"')
    expect(html).toContain('<span class="sr-only">Loading</span>')
    expect(html).toMatch(/<svg[^>]*aria-hidden="true"/)
  })

  it('says what it is told to', () => {
    expect(render({ label: 'Saving the plan' })).toContain('>Saving the plan</span>')
  })

  it('takes an aria-label for its words, and says them once', () => {
    const html = render({ 'aria-label': 'Saving the plan' })
    expect(html).toContain('>Saving the plan</span>')
    expect(html).not.toContain('Loading')
    expect(html).not.toContain('aria-label')
  })

  it('says nothing beside words of your own', () => {
    const html = render({ label: '' })
    expect(html).toMatch(/^<span[^>]*aria-hidden="true"/)
    expect(html).not.toContain('role="status"')
    expect(html).not.toContain('sr-only')
  })

  it('says an aria-label that a page gives to one without words', () => {
    expect(render({ label: '', 'aria-label': 'Saving the plan' })).toContain('>Saving the plan</span>')
  })

  it('has three sizes and takes a class', () => {
    expect(render({ size: 'sm' })).toContain('--rfr-spinner-size-sm')
    expect(render()).toContain('--rfr-spinner-size-md')
    expect(render({ size: 'lg', className: 'my-spinner' })).toMatch(/--rfr-spinner-size-lg[^"]* my-spinner"/)
  })

  it('stands still under reduced motion', () => {
    expect(render()).toContain('motion-reduce:animate-none')
  })
})
