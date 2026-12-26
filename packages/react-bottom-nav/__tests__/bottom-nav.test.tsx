import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { BottomNav } from '../src/bottom-nav.js'

describe('BottomNav (React)', () => {
  it('renders a nav element', () => {
    const html = renderToString(React.createElement(BottomNav))
    expect(html).toContain('<nav')
  })

  it('applies navigation ARIA props', () => {
    const html = renderToString(React.createElement(BottomNav))
    expect(html).toContain('role="navigation"')
    expect(html).toContain('aria-label="Main navigation"')
  })

  it('renders tab items', () => {
    const tabs = [
      { label: 'Home', href: '/' },
      { label: 'Search', href: '/search' },
    ]
    const html = renderToString(React.createElement(BottomNav, { tabs }))
    expect(html).toContain('Home')
    expect(html).toContain('Search')
  })

  it('applies active state to current tab', () => {
    const tabs = [
      { label: 'Home', href: '/' },
      { label: 'Search', href: '/search' },
    ]
    const html = renderToString(
      React.createElement(BottomNav, { tabs, currentPath: '/search' }),
    )
    expect(html).toContain('aria-current="page"')
  })

  it('applies md:hidden for mobile-only display', () => {
    const html = renderToString(React.createElement(BottomNav))
    expect(html).toContain('md:hidden')
  })

  it('renders tab with icon', () => {
    const tabs = [{ label: 'Home', href: '/', icon: 'H' }]
    const html = renderToString(React.createElement(BottomNav, { tabs }))
    expect(html).toContain('H')
    expect(html).toContain('aria-hidden="true"')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(BottomNav, { className: 'my-nav' }),
    )
    expect(html).toContain('my-nav')
  })
})

describe('BottomNav – count, position and router links', () => {
  const tabs = [
    { label: 'Home', href: '/', icon: 'H' },
    { label: 'Inbox', href: '/inbox', icon: 'I', count: 3 },
  ]

  it('shows a count and says it with the name of the tab', () => {
    const html = renderToString(<BottomNav tabs={tabs} currentPath="/inbox" />)
    expect(html).toContain('aria-label="Inbox, 3 unread"')
    expect(html).toMatch(/<span aria-hidden="true"[^>]*>3<\/span>/)
    expect(html).not.toContain('aria-label="Home')
  })

  it('shows the count of a tab without an icon', () => {
    const html = renderToString(<BottomNav tabs={[{ label: 'Inbox', href: '/inbox', count: 3 }]} />)
    expect(html).toMatch(/<span aria-hidden="true"[^>]*>3<\/span>/)
  })

  it('draws icons only, and still has the names for a screen reader', () => {
    const html = renderToString(<BottomNav tabs={[...tabs, { label: 'More', href: '/more' }]} showLabels={false} />)
    expect(html).toMatch(/<span class="sr-only">Home<\/span>/)
    // A tab without an icon would be empty.
    expect(html).not.toMatch(/<span class="sr-only">More<\/span>/)
    expect(renderToString(<BottomNav tabs={tabs} />)).not.toContain('sr-only')
  })

  it('stands in its place on the page', () => {
    const barClasses = (html: string) => /<nav[^>]*class="([^"]*)"/.exec(html)![1].split(' ')
    expect(barClasses(renderToString(<BottomNav />))).toContain('fixed')
    expect(barClasses(renderToString(<BottomNav position="static" />))).not.toContain('fixed')
  })

  it('draws every tab with renderLink, which gets all that a link needs', () => {
    const html = renderToString(
      <BottomNav tabs={tabs} currentPath="/inbox" renderLink={(props) => <a data-router="" {...props} />} />,
    )
    expect(html.match(/data-router=""/g)).toHaveLength(2)
    expect(html).toMatch(/<a data-router="" href="\/inbox"[^>]*aria-current="page"[^>]*>/)
    expect(html).toContain('Home')
  })
})
