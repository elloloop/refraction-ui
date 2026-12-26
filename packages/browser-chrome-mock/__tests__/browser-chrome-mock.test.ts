import { describe, it, expect } from 'vitest'
import { browserChromeMockTokens, splitUrl, createBrowserChromeMock } from '../src/index.js'
import * as styles from '../src/browser-chrome-mock.styles.js'

describe('splitUrl', () => {
  it('splits a URL with a path into domain and path', () => {
    const { domain, path } = splitUrl('app.example.com/r/7k2f')
    expect(domain).toBe('app.example.com')
    expect(path).toBe('/r/7k2f')
  })

  it('returns empty path when no slash is present', () => {
    const { domain, path } = splitUrl('app.example.com')
    expect(domain).toBe('app.example.com')
    expect(path).toBe('')
  })

  it('handles a bare slash (root path)', () => {
    const { domain, path } = splitUrl('app.example.com/')
    expect(domain).toBe('app.example.com')
    expect(path).toBe('/')
  })
})

describe('splitUrl with more than a host and a path', () => {
  it('keeps the scheme with the domain', () => {
    expect(splitUrl('https://app.example.com/r/7k2f')).toEqual({
      domain: 'https://app.example.com',
      path: '/r/7k2f',
    })
    expect(splitUrl('http://localhost:3000')).toEqual({ domain: 'http://localhost:3000', path: '' })
  })

  it('starts the path at a query or a fragment as well', () => {
    expect(splitUrl('app.example.com?tab=1')).toEqual({ domain: 'app.example.com', path: '?tab=1' })
    expect(splitUrl('app.example.com#top')).toEqual({ domain: 'app.example.com', path: '#top' })
  })

  it('takes an empty address', () => {
    expect(splitUrl('')).toEqual({ domain: '', path: '' })
  })
})

describe('browserChromeMockTokens', () => {
  it('lists exactly the custom properties the classes read', () => {
    const classes = Object.values(styles)
      .flatMap((value) => {
        if (typeof value === 'string') return [value]
        if (typeof value !== 'function') return []
        return [
          styles.browserChromeMockVariants(),
          ...(['close', 'minimize', 'zoom'] as const).map((button) => styles.trafficDotVariants({ button })),
          ...(['live', 'rec'] as const).map((status) => styles.statusBadgeVariants({ status })),
        ]
      })
      .join(' ')
    const read = new Set(classes.match(/--rfr-browser-chrome-mock-[\w-]+/g))
    const listed = Object.values(browserChromeMockTokens.tokens).map((token) => token.variable)
    expect([...read].sort()).toEqual([...listed].sort())
  })
})

describe('status', () => {
  it('tints a recording with the colour of its text, which shows on a dark theme too', () => {
    expect(styles.statusBadgeVariants({ status: 'rec' })).toContain('hsl(var(--destructive-text,var(--destructive))/0.08)')
  })

  it('lays the tint over the colour of the page, not over the bar', () => {
    for (const status of ['live', 'rec'] as const) {
      const classes = styles.statusBadgeVariants({ status })
      expect(classes).toContain('bg-[hsl(var(--background))]')
      expect(classes).toContain(`[background-image:linear-gradient(var(--rfr-browser-chrome-mock-badge-${status}-bg,`)
    }
  })
})

describe('createBrowserChromeMock', () => {
  it('always returns role=group and aria-label=Browser preview', () => {
    const { ariaProps } = createBrowserChromeMock()
    expect(ariaProps.role).toBe('group')
    expect(ariaProps['aria-label']).toBe('Browser preview')
  })

  it('omits data-status when no status is provided', () => {
    const { dataAttributes } = createBrowserChromeMock()
    expect(dataAttributes['data-status']).toBeUndefined()
  })

  it('sets data-status=live when status is live', () => {
    const { dataAttributes } = createBrowserChromeMock({ status: 'live' })
    expect(dataAttributes['data-status']).toBe('live')
  })

  it('sets data-status=rec when status is rec', () => {
    const { dataAttributes } = createBrowserChromeMock({ status: 'rec' })
    expect(dataAttributes['data-status']).toBe('rec')
  })
})
