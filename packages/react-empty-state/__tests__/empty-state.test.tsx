import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { EmptyState, ConfirmationCard } from '../src/empty-state.js'

describe('EmptyState (React)', () => {
  it('renders title and description', () => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'No results',
        description: 'Try a different search',
      }),
    )
    expect(html).toContain('No results')
    expect(html).toContain('Try a different search')
  })

  it('writes its title as the heading level that is asked for, and as h3 without one', () => {
    const heading = (html: string) => /<(h\d)[^>]*>No results<\/\1>/.exec(html)?.[1]
    expect(heading(renderToString(<EmptyState title="No results" />))).toBe('h3')
    expect(heading(renderToString(<EmptyState as="h1" title="No results" />))).toBe('h1')
    expect(heading(renderToString(<ConfirmationCard as="h2" title="No results" />))).toBe('h2')
  })

  it('renders the icon', () => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'Empty',
        icon: React.createElement('svg', { 'data-testid': 'icon' }),
      }),
    )
    expect(html).toContain('data-testid="icon"')
  })

  it('applies neutral tone chip classes by default', () => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'Empty',
        icon: React.createElement('span', null, 'i'),
      }),
    )
    expect(html).toContain('bg-[var(--rfr-empty-state-icon-bg,')
    expect(html).toContain('data-tone="neutral"')
  })

  it.each([
    ['success', 'bg-[var(--rfr-empty-state-success-icon-bg,'],
    ['warning', 'bg-[var(--rfr-empty-state-warning-icon-bg,'],
    ['danger', 'bg-[var(--rfr-empty-state-danger-icon-bg,'],
  ] as const)('applies %s tone chip class', (tone, klass) => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'Empty',
        tone,
        icon: React.createElement('span', null, 'i'),
      }),
    )
    expect(html).toContain(klass)
  })

  it('renders actions', () => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'Empty',
        actions: React.createElement('button', null, 'Retry'),
      }),
    )
    expect(html).toContain('Retry')
  })

  it('keeps no room for a part whose condition does not hold', () => {
    const never = false
    expect(
      renderToString(
        <EmptyState
          title="Empty"
          icon={never && <svg />}
          description={never && 'Nothing here'}
          actions={never && <button>Retry</button>}
        />,
      ),
    ).toBe(renderToString(<EmptyState title="Empty" />))
  })

  it('adds border class when bordered', () => {
    const html = renderToString(
      React.createElement(EmptyState, { title: 'Empty', bordered: true }),
    )
    expect(html).toContain('border-[color:var(--rfr-empty-state-border,')
  })

  it('is not bordered by default', () => {
    const html = renderToString(
      React.createElement(EmptyState, { title: 'Empty' }),
    )
    expect(html).not.toContain('border-[color:var(--rfr-empty-state-border,')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(EmptyState, {
        title: 'Empty',
        className: 'my-empty',
      }),
    )
    expect(html).toContain('my-empty')
  })
})

describe('ConfirmationCard (React)', () => {
  it('renders bordered by default', () => {
    const html = renderToString(
      React.createElement(ConfirmationCard, { title: 'Check your email' }),
    )
    expect(html).toContain('border-[color:var(--rfr-empty-state-border,')
    expect(html).toContain('Check your email')
  })

  it('can opt out of bordered', () => {
    const html = renderToString(
      React.createElement(ConfirmationCard, {
        title: 'Plain',
        bordered: false,
      }),
    )
    expect(html).not.toContain('border-[color:var(--rfr-empty-state-border,')
  })
})
