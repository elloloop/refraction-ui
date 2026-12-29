import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { Button } from '../src/button.js'

describe('Button (React)', () => {
  it('renders a button element', () => {
    const html = renderToString(React.createElement(Button, null, 'Click me'))
    expect(html).toContain('<button')
    expect(html).toContain('Click me')
    expect(html).toContain('type="button"')
  })

  it('applies variant classes', () => {
    const html = renderToString(
      React.createElement(Button, { variant: 'destructive' }, 'Delete'),
    )
    expect(html).toContain('bg-[var(--rfr-button-destructive-bg,hsl(var(--destructive)))]')
  })

  it('applies size classes', () => {
    const html = renderToString(
      React.createElement(Button, { size: 'sm' }, 'Small'),
    )
    expect(html).toContain('[:where(&amp;)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))]')
  })

  it('shows spinner when loading', () => {
    const html = renderToString(
      React.createElement(Button, { loading: true }, 'Loading'),
    )
    expect(html).toContain('animate-spin')
    expect(html).toContain('aria-disabled="true"')
  })

  it('sets disabled state', () => {
    const html = renderToString(
      React.createElement(Button, { disabled: true }, 'Disabled'),
    )
    expect(html).toContain('disabled')
    expect(html).toContain('aria-disabled="true"')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(Button, { className: 'my-class' }, 'Custom'),
    )
    expect(html).toContain('my-class')
  })

  it('renders as submit type', () => {
    const html = renderToString(
      React.createElement(Button, { type: 'submit' }, 'Submit'),
    )
    expect(html).toContain('type="submit"')
  })
})

describe('Button (React) - variant coverage', () => {
  it('renders default variant with bg-primary', () => {
    const html = renderToString(React.createElement(Button, { variant: 'default' }, 'Btn'))
    expect(html).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
  })

  it('renders destructive variant with bg-destructive', () => {
    const html = renderToString(React.createElement(Button, { variant: 'destructive' }, 'Btn'))
    expect(html).toContain('bg-[var(--rfr-button-destructive-bg,hsl(var(--destructive)))]')
  })

  it('renders outline variant with border', () => {
    const html = renderToString(React.createElement(Button, { variant: 'outline' }, 'Btn'))
    expect(html).toContain('border')
    expect(html).toContain('bg-[var(--rfr-button-outline-bg,hsl(var(--background)))]')
  })

  it('renders secondary variant with bg-secondary', () => {
    const html = renderToString(React.createElement(Button, { variant: 'secondary' }, 'Btn'))
    expect(html).toContain('bg-[var(--rfr-button-secondary-bg,hsl(var(--secondary)))]')
  })

  it('renders ghost variant with hover:bg-accent', () => {
    const html = renderToString(React.createElement(Button, { variant: 'ghost' }, 'Btn'))
    expect(html).toContain('hover:bg-[var(--rfr-button-ghost-bg-hover,hsl(var(--accent)))]')
  })

  it('renders link variant with underline-offset-4', () => {
    const html = renderToString(React.createElement(Button, { variant: 'link' }, 'Btn'))
    expect(html).toContain('underline-offset-4')
  })

  // Issue #201 — `primary` is an alias for `default` so muscle-memory works.
  it('renders primary variant with the same classes as default (issue #201)', () => {
    const primary = renderToString(React.createElement(Button, { variant: 'primary' }, 'Save'))
    const def = renderToString(React.createElement(Button, { variant: 'default' }, 'Save'))
    expect(primary).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(primary).toContain('text-[color:var(--rfr-button-fg,hsl(var(--primary-foreground)))]')
    // Same emphasis classes for both variants — no silent fall-through.
    expect(primary).toContain('hover:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))]')
    expect(def).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(def).toContain('hover:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))]')
  })
})

describe('Button (React) - size coverage', () => {
  it('renders xs size with h-7', () => {
    const html = renderToString(React.createElement(Button, { size: 'xs' }, 'Btn'))
    expect(html).toContain('[:where(&amp;)]:h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))]')
  })

  it('renders sm size with h-8', () => {
    const html = renderToString(React.createElement(Button, { size: 'sm' }, 'Btn'))
    expect(html).toContain('[:where(&amp;)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))]')
  })

  it('renders the default size as high as a field', () => {
    const html = renderToString(React.createElement(Button, { size: 'default' }, 'Btn'))
    expect(html).toContain('[:where(&amp;)]:h-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })

  it('renders lg size with h-10', () => {
    const html = renderToString(React.createElement(Button, { size: 'lg' }, 'Btn'))
    expect(html).toContain('[:where(&amp;)]:h-[var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]')
  })

  it('renders icon size with w-9', () => {
    const html = renderToString(React.createElement(Button, { size: 'icon' }, 'Btn'))
    expect(html).toContain('[:where(&amp;)]:w-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })
})

describe('Button (React) - loading behavior', () => {
  it('loading shows spinner SVG with animate-spin class', () => {
    const html = renderToString(React.createElement(Button, { loading: true }, 'Wait'))
    expect(html).toContain('<svg')
    expect(html).toContain('animate-spin')
  })

  it('loading leaves the button focusable and says that it is busy', () => {
    const html = renderToString(React.createElement(Button, { loading: true }, 'Wait'))
    expect(html).not.toContain(' disabled=""')
    expect(html).toContain('aria-busy="true"')
  })

  it('loading sets aria-disabled="true"', () => {
    const html = renderToString(React.createElement(Button, { loading: true }, 'Wait'))
    expect(html).toContain('aria-disabled="true"')
  })

  it('loading keeps the words as its name, unseen', () => {
    const html = renderToString(<Button loading>Save</Button>)
    expect(html).toContain('[-webkit-text-fill-color:transparent]')
    expect(html).toMatch(/Save<span data-button-spinner=""/)
    expect(html).not.toContain('aria-label')
    expect(renderToString(<Button>Save</Button>)).not.toContain('[-webkit-text-fill-color:transparent]')
  })

  it('loading shows its own words, which are its name', () => {
    const html = renderToString(
      <Button loading loadingLabel="Saving…" aria-label="Save the plan">
        Save
      </Button>,
    )
    expect(html).toContain('aria-label="Saving…"')
    expect(html).not.toContain('Save the plan')
    expect(html).not.toContain('[-webkit-text-fill-color:transparent]')
    expect(html).toMatch(/class="[^"]*invisible"[^>]*>Save<\/span>/)
    expect(html).toMatch(/<\/svg><span class="truncate">Saving…<\/span>/)
  })

  it('its loading words are not there before', () => {
    const html = renderToString(<Button loadingLabel="Saving…">Save</Button>)
    expect(html).toContain('Save')
    expect(html).not.toContain('Saving…')
  })

  it('a square takes the words as its name only', () => {
    const html = renderToString(
      <Button size="icon" loading loadingLabel="Sending…" aria-label="Send">
        <svg />
      </Button>,
    )
    expect(html).toContain('aria-label="Sending…"')
    expect(html).not.toMatch(/>Sending…/)
  })

  it('shows the spinner in a link too', () => {
    const html = renderToString(
      <Button asChild loading loadingLabel="Opening…">
        <a href="/plans">Plans</a>
      </Button>,
    )
    expect(html).toMatch(/^<a /)
    expect(html).toContain('animate-spin')
    expect(html).toContain('Opening…')
  })

  it('loading sets data-loading attribute', () => {
    const html = renderToString(React.createElement(Button, { loading: true }, 'Wait'))
    expect(html).toContain('data-loading')
  })
})

describe('Button (React) - className handling', () => {
  it('custom className is appended, not replaced', () => {
    const html = renderToString(React.createElement(Button, { className: 'extra-class' }, 'Btn'))
    // Should contain both the default variant class AND the custom class
    expect(html).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(html).toContain('extra-class')
  })
})

describe('Button (React) - children rendering', () => {
  it('children text renders inside button', () => {
    const html = renderToString(React.createElement(Button, null, 'Hello World'))
    expect(html).toContain('Hello World')
  })

  it('children element renders inside button', () => {
    const html = renderToString(
      React.createElement(Button, null, React.createElement('span', null, 'Inner')),
    )
    expect(html).toContain('<span')
    expect(html).toContain('Inner')
  })
})

describe('Button (React) - type attribute', () => {
  it('type="submit" renders correctly', () => {
    const html = renderToString(React.createElement(Button, { type: 'submit' }, 'Go'))
    expect(html).toContain('type="submit"')
  })

  it('type="reset" renders correctly', () => {
    const html = renderToString(React.createElement(Button, { type: 'reset' }, 'Reset'))
    expect(html).toContain('type="reset"')
  })

  it('default type is "button"', () => {
    const html = renderToString(React.createElement(Button, null, 'Btn'))
    expect(html).toContain('type="button"')
  })
})

describe('Button asChild type attribute', () => {
  it('does not force type onto a non-button child', () => {
    const html = renderToString(
      React.createElement(Button, { asChild: true }, React.createElement('a', { href: '/docs' }, 'Docs')),
    )
    expect(html).toContain('<a')
    expect(html).not.toContain('type=')
  })

  it('keeps type="button" on a button child', () => {
    const html = renderToString(
      React.createElement(Button, { asChild: true }, React.createElement('button', null, 'Go')),
    )
    expect(html).toContain('type="button"')
  })
})
