import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  Card,
  CardHeader,
  CardTitle,
  CardDescription,
  CardContent,
  CardFooter,
} from '../src/card.js'

describe('Card (React)', () => {
  it('renders a div element', () => {
    const html = renderToString(React.createElement(Card, null, 'Content'))
    expect(html).toContain('<div')
    expect(html).toContain('Content')
  })

  it('has data-slot card', () => {
    const html = renderToString(React.createElement(Card))
    expect(html).toContain('data-slot="card"')
  })

  it('applies base card classes', () => {
    const html = renderToString(React.createElement(Card))
    expect(html).toContain('rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))]')
    expect(html).toContain('border-[color:var(--rfr-card-border,hsl(var(--border)))]')
    expect(html).toContain('bg-[var(--rfr-card-bg,hsl(var(--card)))]')
    expect(html).toContain('text-[color:var(--rfr-card-fg,hsl(var(--card-foreground)))]')
    expect(html).toContain('[box-shadow:var(--rfr-card-shadow,var(--card-shadow,var(--shadow-sm)))]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(Card, { className: 'my-card' }))
    expect(html).toContain('my-card')
  })
})

describe('CardHeader (React)', () => {
  it('renders a div element', () => {
    const html = renderToString(React.createElement(CardHeader, null, 'Header'))
    expect(html).toContain('<div')
    expect(html).toContain('Header')
  })

  it('has data-slot card-header', () => {
    const html = renderToString(React.createElement(CardHeader))
    expect(html).toContain('data-slot="card-header"')
  })

  it('applies header classes', () => {
    const html = renderToString(React.createElement(CardHeader))
    expect(html).toContain('flex')
    expect(html).toContain('flex-col')
    expect(html).toContain('p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(CardHeader, { className: 'my-header' }))
    expect(html).toContain('my-header')
  })
})

describe('CardTitle (React)', () => {
  it('renders an h3 element', () => {
    const html = renderToString(React.createElement(CardTitle, null, 'Title'))
    expect(html).toContain('<h3')
    expect(html).toContain('Title')
  })

  it('has data-slot card-title', () => {
    const html = renderToString(React.createElement(CardTitle))
    expect(html).toContain('data-slot="card-title"')
  })

  it('applies title classes', () => {
    const html = renderToString(React.createElement(CardTitle))
    expect(html).toContain('[font-weight:var(--rfr-card-title-font-weight,var(--heading-weight,600))]')
    expect(html).toContain('tracking-[var(--heading-letter-spacing,-0.02em)]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(CardTitle, { className: 'my-title' }))
    expect(html).toContain('my-title')
  })
})

describe('CardDescription (React)', () => {
  it('renders a p element', () => {
    const html = renderToString(React.createElement(CardDescription, null, 'Desc'))
    expect(html).toContain('<p')
    expect(html).toContain('Desc')
  })

  it('has data-slot card-description', () => {
    const html = renderToString(React.createElement(CardDescription))
    expect(html).toContain('data-slot="card-description"')
  })

  it('applies description classes', () => {
    const html = renderToString(React.createElement(CardDescription))
    expect(html).toContain('text-[length:var(--rfr-card-description-font-size,var(--font-size-sm,0.875rem))]')
    expect(html).toContain('text-[color:var(--rfr-card-description-fg,hsl(var(--muted-foreground)))]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(CardDescription, { className: 'my-desc' }))
    expect(html).toContain('my-desc')
  })
})

describe('CardContent (React)', () => {
  it('renders a div element', () => {
    const html = renderToString(React.createElement(CardContent, null, 'Body'))
    expect(html).toContain('<div')
    expect(html).toContain('Body')
  })

  it('has data-slot card-content', () => {
    const html = renderToString(React.createElement(CardContent))
    expect(html).toContain('data-slot="card-content"')
  })

  it('applies content classes', () => {
    const html = renderToString(React.createElement(CardContent))
    expect(html).toContain('px-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(html).toContain('pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(html).toContain(':first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(CardContent, { className: 'my-content' }))
    expect(html).toContain('my-content')
  })
})

describe('CardFooter (React)', () => {
  it('renders a div element', () => {
    const html = renderToString(React.createElement(CardFooter, null, 'Footer'))
    expect(html).toContain('<div')
    expect(html).toContain('Footer')
  })

  it('has data-slot card-footer', () => {
    const html = renderToString(React.createElement(CardFooter))
    expect(html).toContain('data-slot="card-footer"')
  })

  it('applies footer classes', () => {
    const html = renderToString(React.createElement(CardFooter))
    expect(html).toContain('flex')
    expect(html).toContain('items-center')
    expect(html).toContain('px-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(html).toContain('pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(html).toContain(':first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })

  it('applies custom className', () => {
    const html = renderToString(React.createElement(CardFooter, { className: 'my-footer' }))
    expect(html).toContain('my-footer')
  })
})

describe('Card compound components', () => {
  it('renders full card structure', () => {
    const html = renderToString(
      React.createElement(
        Card,
        null,
        React.createElement(
          CardHeader,
          null,
          React.createElement(CardTitle, null, 'My Title'),
          React.createElement(CardDescription, null, 'My Description'),
        ),
        React.createElement(CardContent, null, 'Content here'),
        React.createElement(CardFooter, null, 'Footer here'),
      ),
    )
    expect(html).toContain('My Title')
    expect(html).toContain('My Description')
    expect(html).toContain('Content here')
    expect(html).toContain('Footer here')
    expect(html).toContain('data-slot="card"')
    expect(html).toContain('data-slot="card-header"')
    expect(html).toContain('data-slot="card-title"')
    expect(html).toContain('data-slot="card-description"')
    expect(html).toContain('data-slot="card-content"')
    expect(html).toContain('data-slot="card-footer"')
  })
})

describe('Card asChild (React)', () => {
  it('renders the child element with card classes, data-slot, and forwarded props', () => {
    const html = renderToString(
      React.createElement(
        Card,
        { asChild: true },
        React.createElement('a', { href: '/settings' }, 'Open settings'),
      ),
    )
    expect(html).toContain('<a')
    expect(html).toContain('href="/settings"')
    expect(html).toContain('Open settings')
    expect(html).toContain('data-slot="card"')
    expect(html).toContain('rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))]')
    expect(html).not.toContain('<div')
  })

  it('merges the child className with card classes', () => {
    const html = renderToString(
      React.createElement(
        Card,
        { asChild: true, className: 'my-card' },
        React.createElement('a', { href: '/x', className: 'child-class' }, 'x'),
      ),
    )
    expect(html).toContain('rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))]')
    expect(html).toContain('my-card')
    expect(html).toContain('child-class')
  })

  it('keeps the default render when asChild is absent', () => {
    const html = renderToString(React.createElement(Card, null, 'Content'))
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="card"')
    expect(html).not.toContain('<a')
  })
})

describe('Card padding + CardTitle level (React)', () => {
  it('applies the padding variant', () => {
    expect(renderToString(React.createElement(Card, { padding: 'default' }, 'x'))).toContain('p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(renderToString(React.createElement(Card, { padding: 'compact' }, 'x'))).toContain('p-[var(--rfr-card-padding-compact,calc(var(--card-padding,1.5rem)/1.5))]')
    expect(renderToString(React.createElement(Card, null, 'x'))).not.toMatch(/\bp-\[/)
  })

  it('renders CardTitle as h3 by default and honours as', () => {
    expect(renderToString(React.createElement(CardTitle, null, 'T'))).toMatch(/^<h3/)
    expect(renderToString(React.createElement(CardTitle, { as: 'h2' }, 'T'))).toMatch(/^<h2/)
  })

  it('sets the text size of CardTitle apart from its heading level', () => {
    const small = renderToString(React.createElement(CardTitle, { as: 'h2', size: 'sm' }, 'T'))
    expect(small).toMatch(/^<h2/)
    expect(small).toContain('--rfr-card-title-font-size-sm')
    expect(small).not.toContain('size="sm"')
    expect(renderToString(React.createElement(CardTitle, { size: 'lg' }, 'T'))).toContain('--rfr-card-title-font-size-lg')
  })
})
