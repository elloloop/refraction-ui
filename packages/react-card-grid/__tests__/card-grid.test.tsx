import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { CardGrid } from '../src/card-grid.js'

// SSR suite: the structural contract (data-slot, passthrough) and the number of
// columns, which reaches the stylesheet as a custom property.

describe('CardGrid (React)', () => {
  it('renders a div with the card-grid data-slot', () => {
    const html = renderToString(React.createElement(CardGrid, null, 'content'))
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="card-grid"')
    expect(html).toContain('content')
  })

  it('renders children', () => {
    const html = renderToString(
      React.createElement(
        CardGrid,
        null,
        React.createElement('article', null, 'Card A'),
        React.createElement('article', null, 'Card B'),
      ),
    )
    expect(html).toContain('Card A')
    expect(html).toContain('Card B')
    expect(html.match(/<article/g)?.length).toBe(2)
  })

  it('appends a custom className', () => {
    const html = renderToString(React.createElement(CardGrid, { className: 'my-grid' }, 'x'))
    expect(html).toContain('my-grid')
  })

  it('spreads additional HTML attributes onto the root', () => {
    const html = renderToString(
      React.createElement(CardGrid, { id: 'results', 'aria-label': 'Search results' }, 'x'),
    )
    expect(html).toContain('id="results"')
    expect(html).toContain('aria-label="Search results"')
  })

  it('accepts a columns prop and keeps the same structural contract', () => {
    const html = renderToString(React.createElement(CardGrid, { columns: 2 }, 'x'))
    expect(html).toContain('data-slot="card-grid"')
    // The prop itself never leaks into the markup.
    expect(html).not.toMatch(/ columns=/)
    expect(html).not.toContain('data-columns')
  })

  it('hands the number of columns to the grid', () => {
    expect(renderToString(React.createElement(CardGrid, { columns: 2 }, 'x'))).toContain(
      'style="--rfr-card-grid-columns:2"',
    )
    expect(renderToString(React.createElement(CardGrid, null, 'x'))).not.toContain('style=')
  })

  it('keeps a caller\'s own style beside it', () => {
    const html = renderToString(React.createElement(CardGrid, { columns: 4, style: { rowGap: 40 } }, 'x'))
    expect(html).toContain('--rfr-card-grid-columns:4')
    expect(html).toContain('row-gap:40px')
  })
})
