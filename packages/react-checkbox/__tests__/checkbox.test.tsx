import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { Checkbox } from '../src/checkbox.js'

describe('Checkbox (React)', () => {
  it('renders a button element', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain('<button')
    expect(html).toContain('type="button"')
  })

  it('has role checkbox', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain('role="checkbox"')
  })

  it('aria-checked is false by default', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain('aria-checked="false"')
  })

  it('aria-checked is true when checked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: true }))
    expect(html).toContain('aria-checked="true"')
  })

  it('aria-checked is mixed when indeterminate', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: 'indeterminate' }))
    expect(html).toContain('aria-checked="mixed"')
  })

  it('data-state is unchecked by default', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain('data-state="unchecked"')
  })

  it('data-state is checked when checked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: true }))
    expect(html).toContain('data-state="checked"')
  })

  it('data-state is indeterminate when indeterminate', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: 'indeterminate' }))
    expect(html).toContain('data-state="indeterminate"')
  })

  it('disabled sets disabled attribute', () => {
    const html = renderToString(React.createElement(Checkbox, { disabled: true }))
    expect(html).toContain('disabled')
    expect(html).toContain('aria-disabled="true"')
  })

  it('renders checkmark SVG when checked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: true }))
    expect(html).toContain('<svg')
    expect(html).toContain('M20 6L9 17l-5-5')
  })

  it('does not render SVG when unchecked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: false }))
    expect(html).not.toContain('<svg')
  })

  it('renders dash SVG when indeterminate', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: 'indeterminate' }))
    expect(html).toContain('<svg')
    expect(html).toContain('M5 12h14')
  })

  it('applies the primary fill when checked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: true }))
    expect(html).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
  })

  it('applies the background fill when unchecked', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: false }))
    expect(html).toContain('bg-[var(--rfr-checkbox-bg,hsl(var(--background)))]')
  })

  it('applies the primary fill when indeterminate', () => {
    const html = renderToString(React.createElement(Checkbox, { checked: 'indeterminate' }))
    expect(html).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
  })

  it('default size is 1rem', () => {
    const html = renderToString(React.createElement(Checkbox, { size: 'default' }))
    expect(html).toContain('size-[var(--rfr-checkbox-size,1rem)]')
  })

  it('sm size is 0.875rem', () => {
    const html = renderToString(React.createElement(Checkbox, { size: 'sm' }))
    expect(html).toContain('size-[var(--rfr-checkbox-size-sm,0.875rem)]')
  })

  it('lg size is 1.25rem', () => {
    const html = renderToString(React.createElement(Checkbox, { size: 'lg' }))
    expect(html).toContain('size-[var(--rfr-checkbox-size-lg,1.25rem)]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(Checkbox, { className: 'my-check' }))
    expect(html).toContain('my-check')
  })

  it('base classes include the corners', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain('rounded-[var(--rfr-checkbox-radius,')
  })

  it('base classes include the primary outline under the pointer', () => {
    const html = renderToString(React.createElement(Checkbox))
    expect(html).toContain(':border-[color:var(--rfr-checkbox-border-hover,hsl(var(--primary)))]')
  })

  it('tells a screen reader that it is invalid', () => {
    const html = renderToString(React.createElement(Checkbox, { 'aria-invalid': true }))
    expect(html).toContain('aria-invalid="true"')
  })
})
