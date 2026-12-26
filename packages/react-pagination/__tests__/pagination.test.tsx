import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { Pagination } from '../src/pagination.js'

const render = (props: Record<string, unknown>) =>
  renderToString(React.createElement(Pagination, props))

describe('Pagination (SSR)', () => {
  it('renders a navigation landmark with prev/next and every page for small totals', () => {
    const html = render({ totalPages: 5 })
    expect(html).toContain('role="navigation"')
    expect(html).toContain('aria-label="Pagination"')
    expect(html).toContain('Previous')
    expect(html).toContain('Next')
    for (const n of [1, 2, 3, 4, 5]) expect(html).toContain(`>${n}</button>`)
    expect(html).not.toContain('…')
  })

  it('marks the current page and disables previous on page 1', () => {
    const html = render({ page: 1, totalPages: 5 })
    expect((html.match(/aria-current="page"/g) ?? []).length).toBe(1)
    expect(html).toContain('aria-label="Previous page" disabled=""')
    expect(html).not.toContain('aria-label="Next page" disabled=""')
  })

  it('disables next on the last page', () => {
    const html = render({ page: 5, totalPages: 5 })
    expect(html).toContain('aria-label="Next page" disabled=""')
  })

  it('renders ellipses for large totals', () => {
    const html = render({ page: 5, totalPages: 20 })
    expect((html.match(/…/g) ?? []).length).toBe(2)
    expect(html).toContain('>1</button>')
    expect(html).toContain('>20</button>')
    expect(html).not.toContain('>3</button>')
  })

  it('names a page for a screen reader', () => {
    expect(render({ totalPages: 3 })).toContain('aria-label="Page 2"')
    expect(render({ totalPages: 3, pageLabel: (page: number) => `Seite ${page}` })).toContain('aria-label="Seite 2"')
  })

  it('shows as many pages at the ends as it is told', () => {
    const html = render({ page: 10, totalPages: 20, boundaryCount: 2 })
    for (const n of [1, 2, 19, 20]) expect(html).toContain(`>${n}</button>`)
    expect(render({ page: 10, totalPages: 20 })).not.toContain('>19</button>')
  })

  it('leaves previous and next out', () => {
    const html = render({ totalPages: 5, showControls: false })
    expect(html).not.toContain('Previous')
    expect(html).not.toContain('Next')
    expect((html.match(/<button/g) ?? []).length).toBe(5)
  })

  it('calls previous and next by the text they are given', () => {
    const html = render({ totalPages: 5, previousLabel: 'Zurück', nextLabel: 'Weiter' })
    expect(html).toContain('Zurück</button>')
    expect(html).toContain('>Weiter<svg')
    expect(html).not.toContain('aria-label="Previous page"')
  })

  it('shows an arrow alone, which still has a name', () => {
    const html = render({ page: 2, totalPages: 5, previousLabel: null, nextLabel: '' })
    expect(html).not.toContain('Previous<')
    expect(html).not.toContain('Next<')
    expect(html).toContain('aria-label="Previous page"')
    expect(html).toContain('aria-label="Next page"')
  })

  it('takes arrows and dots of the page', () => {
    const html = render({
      page: 10,
      totalPages: 20,
      previousIcon: React.createElement('i', null, 'back'),
      nextIcon: React.createElement('i', null, 'on'),
      ellipsisIcon: React.createElement('i', null, 'more'),
    })
    expect(html).toContain('<i>back</i>Previous')
    expect(html).toContain('Next<i>on</i>')
    expect((html.match(/<i>more<\/i>/g) ?? []).length).toBe(2)
    expect(html).not.toContain('<svg')
    expect(html).not.toContain('…')
  })

  it('draws nothing while there are no pages', () => {
    expect(render({ totalPages: 0 })).toBe('')
  })

  it('renders children instead of the generated controls when provided', () => {
    const html = renderToString(
      React.createElement(
        Pagination,
        { totalPages: 5 },
        React.createElement('button', null, 'Custom'),
      ),
    )
    expect(html).toContain('Custom')
    expect(html).not.toContain('Previous')
    expect(html).toContain('role="navigation"')
  })
})
