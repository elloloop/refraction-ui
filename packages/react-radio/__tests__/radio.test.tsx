import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { RadioGroup, RadioItem } from '../src/radio.js'

describe('RadioGroup (SSR)', () => {
  it('renders radio group with items', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { defaultValue: 'a' },
        React.createElement(RadioItem, { value: 'a' }, 'Option A'),
        React.createElement(RadioItem, { value: 'b' }, 'Option B'),
      ),
    )
    expect(html).toContain('role="radiogroup"')
    expect(html).toContain('Option A')
    expect(html).toContain('Option B')
  })

  it('marks selected item as checked', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { defaultValue: 'b' },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
        React.createElement(RadioItem, { value: 'b' }, 'B'),
      ),
    )
    expect(html).toContain('aria-checked="true"')
    expect(html).toContain('data-state="checked"')
  })

  it('renders vertical orientation by default', () => {
    const html = renderToString(
      React.createElement(RadioGroup, null,
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    expect(html).toContain('flex-col')
  })

  it('renders horizontal orientation', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { orientation: 'horizontal' },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    expect(html).toContain('flex-row')
  })

  it('puts the words of the page on the group, and says that it is invalid', () => {
    const html = renderToString(
      React.createElement(
        RadioGroup,
        { 'aria-labelledby': 'question', 'aria-describedby': 'question-error', 'aria-invalid': true, 'aria-required': true },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    const group = html.match(/<div[^>]*role="radiogroup"[^>]*>/)![0]
    expect(group).toContain('aria-labelledby="question"')
    expect(group).toContain('aria-describedby="question-error"')
    expect(group).toContain('aria-invalid="true"')
    expect(group).toContain('aria-required="true"')
    expect(html).toContain('--rfr-radio-border-invalid')
  })

  it('disabled group disables items', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { disabled: true },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    expect(html).toContain('aria-disabled="true"')
    expect(html).toContain('disabled')
  })

  it('renders inner dot for checked item', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { defaultValue: 'a' },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    expect(html).toContain('bg-[var(--rfr-radio-dot-bg,hsl(var(--primary-foreground)))]')
  })

  it('puts a description under the text, in the name of the option', () => {
    const html = renderToString(
      React.createElement(RadioGroup, null,
        React.createElement(RadioItem, { value: 'a', description: 'Nobody else can see it.' }, 'Only you'),
      ),
    )
    expect(html).toMatch(/<label[^>]*>.*Only you<span class="[^"]*--rfr-radio-description-fg[^"]*">Nobody else can see it\.<\/span>.*<\/label>/)
  })

  it('gives a finger more room for a circle without text', () => {
    const touch = (children?: string) =>
      renderToString(React.createElement(RadioGroup, null, React.createElement(RadioItem, { value: 'a' }, children)))
        .match(/<button[^>]*>/)![0].includes('after:min-h-[max(44px,2.75rem)]')
    expect(touch()).toBe(true)
    expect(touch('Text')).toBe(false)
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(RadioGroup, { className: 'my-radio' },
        React.createElement(RadioItem, { value: 'a' }, 'A'),
      ),
    )
    expect(html).toContain('my-radio')
  })
})
