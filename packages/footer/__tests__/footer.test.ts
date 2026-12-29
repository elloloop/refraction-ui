import { describe, it, expect } from 'vitest'
import { createFooter } from '../src/footer.js'
import * as styles from '../src/footer.styles.js'

const { footerVariants, footerBottomVariants, footerTokens } = styles

describe('createFooter', () => {
  it('provides contentinfo role', () => {
    const api = createFooter()
    expect(api.ariaProps.role).toBe('contentinfo')
  })

  it('generates default copyright with the injected year', () => {
    const api = createFooter({ year: 2026 })
    expect(api.copyrightText).toBe('© 2026 All rights reserved.')
  })

  it('uses custom copyright text', () => {
    const api = createFooter({ copyright: '© 2026 Acme Inc.' })
    expect(api.copyrightText).toBe('© 2026 Acme Inc.')
  })
})

// ── Additional tests ──

describe('createFooter - year and copyright', () => {
  it('year in copyright comes from the year prop', () => {
    const api = createFooter({ year: 2030 })
    expect(api.copyrightText).toContain('2030')
  })

  it('default copyright falls back to a 4-digit current year', () => {
    const api = createFooter()
    expect(api.copyrightText).toMatch(/^© \d{4} All rights reserved\.$/)
  })

  it('default copyright contains copyright symbol', () => {
    const api = createFooter()
    expect(api.copyrightText).toContain('©')
  })

  it('custom copyright completely overrides default', () => {
    const custom = 'Custom footer text without year'
    const api = createFooter({ copyright: custom })
    expect(api.copyrightText).toBe(custom)
    expect(api.copyrightText).not.toContain('All rights reserved')
  })

  it('custom copyright can be empty string', () => {
    const api = createFooter({ copyright: '' })
    expect(api.copyrightText).toBe('')
  })

  it('default copyright ends with period', () => {
    const api = createFooter()
    expect(api.copyrightText).toMatch(/\.$/)
  })
})

describe('createFooter - props acceptance', () => {
  it('accepts socialLinks prop', () => {
    const socialLinks = [
      { label: 'Twitter', href: 'https://twitter.com', icon: 'twitter' },
      { label: 'GitHub', href: 'https://github.com', icon: 'github' },
    ]
    const api = createFooter({ socialLinks })
    // createFooter does not expose socialLinks on the API but should not throw
    expect(api.ariaProps.role).toBe('contentinfo')
  })

  it('accepts columns prop', () => {
    const columns = [
      {
        title: 'Product',
        links: [
          { label: 'Features', href: '/features' },
          { label: 'Pricing', href: '/pricing' },
        ],
      },
      {
        title: 'Company',
        links: [
          { label: 'About', href: '/about' },
        ],
      },
    ]
    const api = createFooter({ columns })
    expect(api.ariaProps.role).toBe('contentinfo')
  })

  it('accepts all props together', () => {
    const api = createFooter({
      copyright: '© 2026 Test',
      socialLinks: [{ label: 'X', href: 'https://x.com' }],
      columns: [{ title: 'Links', links: [{ label: 'Home', href: '/' }] }],
    })
    expect(api.copyrightText).toBe('© 2026 Test')
  })
})

describe('createFooter - ARIA', () => {
  it('always provides contentinfo role', () => {
    expect(createFooter().ariaProps.role).toBe('contentinfo')
    expect(createFooter({ copyright: 'test' }).ariaProps.role).toBe('contentinfo')
  })

  it('ariaProps does not include extra unexpected keys', () => {
    const keys = Object.keys(createFooter().ariaProps)
    expect(keys).toEqual(['role', 'aria-label'])
  })
})

describe('footerVariants', () => {
  it('includes border-t', () => {
    expect(footerVariants()).toContain('border-t-[length:var(--rfr-footer-border-width')
  })

  it('includes bg-background', () => {
    expect(footerVariants()).toContain('bg-[var(--rfr-footer-bg,hsl(var(--background)))]')
  })

  it('includes vertical padding', () => {
    expect(footerVariants()).toContain('py-[var(--rfr-footer-padding-y,2rem)]')
  })
})

describe('footer look', () => {
  const classes = [
    footerVariants(),
    footerBottomVariants({ divided: 'true' }),
    ...Object.values(styles).filter((value) => typeof value === 'string'),
  ].join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(footerTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('declares every custom property it reads', () => {
    const declared = Object.values(footerTokens.tokens).map((token) => token.variable)
    for (const [name] of classes.matchAll(/--rfr-[a-z-]+/g)) expect(declared).toContain(name)
  })

  it('gives a column title its own size, whatever size the page gives its headings', () => {
    expect(styles.footerColumnTitleClass).toContain(
      'text-[length:var(--rfr-footer-title-font-size,var(--rfr-footer-font-size,var(--font-size-sm,0.875rem)))]',
    )
    expect(styles.footerColumnTitleClass).toContain('leading-normal')
  })

  it('has a line above the last row only below columns', () => {
    expect(footerBottomVariants({ divided: 'true' })).toContain('border-t-')
    expect(footerBottomVariants()).not.toContain('border-t-')
  })
})
