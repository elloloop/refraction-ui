import { describe, it, expect, vi } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { calloutIconPaths } from '@refraction-ui/callout'
import {
  Callout,
  CalloutIcon,
  CalloutContent,
  CalloutTitle,
  CalloutDescription,
  CalloutAction,
} from '../src/callout.js'

describe('Callout (React)', () => {
  it('has a title of the level the page needs', () => {
    const title = (props: React.ComponentProps<typeof CalloutTitle>) =>
      renderToString(React.createElement(CalloutTitle, props, 'Payment failed'))
    expect(title({})).toMatch(/^<h5 .*<\/h5>$/)
    expect(title({ as: 'h2' })).toBe(title({}).replaceAll('h5', 'h2'))
  })

  it('renders the callout data-slot and base classes with no unnamed landmark', () => {
    const html = renderToString(React.createElement(Callout, null, 'Body'))
    expect(html).not.toContain('role="region"')
    expect(html).toContain('data-slot="callout"')
    expect(html).toContain('rounded-[var(--rfr-callout-radius,')
    expect(html).toContain('border-[length:var(--rfr-callout-border-width,')
    expect(html).toContain('px-[var(--rfr-callout-padding-x,')
    expect(html).toContain('Body')
  })

  it('renders the default variant classes', () => {
    const html = renderToString(React.createElement(Callout, null, 'x'))
    expect(html).toContain('bg-[var(--rfr-callout-bg,hsl(var(--muted)/0.5))]')
    expect(html).toContain('border-[color:var(--rfr-callout-border,hsl(var(--border)))]')
  })

  it('destructive variant uses role="alert" and destructive classes', () => {
    const html = renderToString(React.createElement(Callout, { variant: 'destructive' }, 'Boom'))
    expect(html).toContain('role="alert"')
    expect(html).toContain('bg-[var(--rfr-callout-destructive-bg,')
    expect(html).toContain('text-[color:var(--rfr-callout-destructive-fg,')
  })

  it('non-destructive variants have no landmark role unless labelled', () => {
    for (const variant of ['success', 'warning', 'info'] as const) {
      const html = renderToString(React.createElement(Callout, { variant }, 'x'))
      expect(html).not.toContain('role=')
      const named = renderToString(
        React.createElement(Callout, { variant, 'aria-label': 'Heads up' }, 'x'),
      )
      expect(named).toContain('role="region"')
    }
  })

  it('a caller role wins', () => {
    const html = renderToString(React.createElement(Callout, { role: 'note' }, 'x'))
    expect(html).toContain('role="note"')
  })

  it('applies variant-specific classes', () => {
    expect(renderToString(React.createElement(Callout, { variant: 'success' }, 'x'))).toContain('bg-[var(--rfr-callout-success-bg,')
    expect(renderToString(React.createElement(Callout, { variant: 'warning' }, 'x'))).toContain('bg-[var(--rfr-callout-warning-bg,')
    expect(renderToString(React.createElement(Callout, { variant: 'info' }, 'x'))).toContain('bg-[var(--rfr-callout-info-bg,')
  })

  it('appends a custom className', () => {
    const html = renderToString(React.createElement(Callout, { className: 'my-callout' }, 'x'))
    expect(html).toContain('my-callout')
    expect(html).toContain('rounded-[var(--rfr-callout-radius,')
  })

  it('spreads additional HTML attributes onto the root', () => {
    const html = renderToString(
      React.createElement(Callout, { id: 'notice', 'aria-label': 'Site notice' } as React.ComponentProps<typeof Callout>, 'x'),
    )
    expect(html).toContain('id="notice"')
    expect(html).toContain('aria-label="Site notice"')
  })
})

describe('Callout composition (React)', () => {
  it('renders icon/content/title/description slots with data-slot hooks', () => {
    const html = renderToString(
      React.createElement(
        Callout,
        null,
        React.createElement(CalloutIcon, null, '!'),
        React.createElement(
          CalloutContent,
          null,
          React.createElement(CalloutTitle, null, 'Heads up'),
          React.createElement(CalloutDescription, null, 'Something happened.'),
        ),
      ),
    )
    expect(html).toContain('data-slot="callout-icon"')
    expect(html).toContain('data-slot="callout-content"')
    expect(html).toContain('data-slot="callout-title"')
    expect(html).toContain('data-slot="callout-description"')
    expect(html).toContain('Heads up')
    expect(html).toContain('Something happened.')
  })

  it('has an action after the text, for a button or a link', () => {
    const ref = vi.fn()
    const html = renderToString(
      React.createElement(
        Callout,
        { variant: 'warning' },
        React.createElement(CalloutContent, null, 'Your trial ends in 3 days.'),
        React.createElement(CalloutAction, { ref, id: 'do', className: 'mine' }, React.createElement('button', { type: 'button' }, 'Choose a plan')),
      ),
    )
    expect(html).toMatch(/3 days\.<\/div><div class="ms-auto [^"]*mine" data-slot="callout-action" id="do"><button type="button">Choose a plan<\/button><\/div><\/div>$/)
  })

  it('renders the title as an h5 heading', () => {
    const html = renderToString(React.createElement(CalloutTitle, null, 'Title'))
    expect(html).toContain('<h5')
    expect(html).toContain('[font-weight:var(--rfr-callout-title-font-weight,600)]')
  })

  it('renders the description with muted styling hook', () => {
    const html = renderToString(React.createElement(CalloutDescription, null, 'Desc'))
    expect(html).toContain('text-[color:var(--rfr-callout-description-fg,hsl(var(--foreground)/0.8))]')
  })
})

describe('Callout icon (React)', () => {
  const statuses = ['destructive', 'success', 'warning', 'info'] as const
  const html = (props: React.ComponentProps<typeof Callout>) => renderToString(React.createElement(Callout, props, 'Body'))

  it('draws the shape of each status in front of the text, hidden from assistive technology', () => {
    for (const variant of statuses) {
      const drawn = html({ variant })
      expect(drawn).toContain(`<path d="${calloutIconPaths[variant]}"`)
      expect(drawn).toMatch(/<span class="[^"]*" aria-hidden="true" data-slot="callout-icon"><svg/)
      expect(drawn.indexOf('<svg')).toBeLessThan(drawn.indexOf('Body'))
    }
  })

  it('draws none for a callout without a status', () => {
    expect(html({})).not.toContain('callout-icon')
    expect(html({ variant: 'default' })).not.toContain('callout-icon')
  })

  it('draws the icon it is given in place of the one of the variant', () => {
    for (const variant of ['default', 'info'] as const) {
      const drawn = html({ variant, icon: React.createElement('b', null, '★') })
      expect(drawn).toContain('<b>★</b></span>')
      expect(drawn).not.toContain('<svg')
    }
  })

  it('draws none when the caller drops it', () => {
    for (const icon of [false, null]) expect(html({ variant: 'warning', icon })).not.toContain('callout-icon')
  })

  it('does not ask for keys on the content beside it', () => {
    const error = vi.spyOn(console, 'error').mockImplementation(() => {})
    renderToString(
      React.createElement(
        Callout,
        { variant: 'info' },
        React.createElement(CalloutTitle, null, 'Title'),
        React.createElement(CalloutDescription, null, 'Text'),
      ),
    )
    expect(error).not.toHaveBeenCalled()
    error.mockRestore()
  })

  it('goes into the child of asChild, before its content', () => {
    const drawn = renderToString(
      React.createElement(
        Callout,
        { asChild: true, variant: 'info' },
        React.createElement('section', null, React.createElement('b', null, 'One'), 'Two'),
      ),
    )
    expect(drawn).toMatch(/^<section[^>]*><span[^>]*data-slot="callout-icon"><svg.*<\/svg><\/span><b>One<\/b>Two<\/section>$/)
  })

  it('leaves content alone that is ready-made HTML', () => {
    const own = renderToString(
      React.createElement(Callout, { variant: 'info', dangerouslySetInnerHTML: { __html: '<i>Ready</i>' } }),
    )
    expect(own).toContain('><i>Ready</i></div>')

    const drawn = renderToString(
      React.createElement(
        Callout,
        { asChild: true, variant: 'info' },
        React.createElement('section', { dangerouslySetInnerHTML: { __html: '<i>Ready</i>' } }),
      ),
    )
    expect(drawn).toContain('><i>Ready</i></section>')
  })
})

describe('Callout asChild (React)', () => {
  it('renders the child element with callout classes, role, and data-slot', () => {
    const html = renderToString(
      React.createElement(
        Callout,
        { asChild: true },
        React.createElement('section', null, 'Body'),
      ),
    )
    expect(html).toContain('<section')
    expect(html).not.toContain('role="region"')
    expect(html).toContain('data-slot="callout"')
    expect(html).toContain('rounded-[var(--rfr-callout-radius,')
    expect(html).toContain('border-[length:var(--rfr-callout-border-width,')
    expect(html).toContain('px-[var(--rfr-callout-padding-x,')
    expect(html).toContain('Body')
    expect(html).not.toContain('<div')
  })

  it('destructive variant forwards role="alert" to the child', () => {
    const html = renderToString(
      React.createElement(
        Callout,
        { asChild: true, variant: 'destructive' },
        React.createElement('section', null, 'Boom'),
      ),
    )
    expect(html).toContain('role="alert"')
    expect(html).toContain('bg-[var(--rfr-callout-destructive-bg,')
  })

  it('merges the child className with callout classes', () => {
    const html = renderToString(
      React.createElement(
        Callout,
        { asChild: true, className: 'my-callout' },
        React.createElement('section', { className: 'child-class' }, 'x'),
      ),
    )
    expect(html).toContain('rounded-[var(--rfr-callout-radius,')
    expect(html).toContain('my-callout')
    expect(html).toContain('child-class')
  })

  it('keeps the default render when asChild is absent', () => {
    const html = renderToString(React.createElement(Callout, null, 'Body'))
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="callout"')
  })
})
