import { describe, it, expect } from 'vitest'
import {
  createSocialAuthButton,
  PROVIDER_LABELS,
  type SocialProvider,
} from '../src/social-auth-button.js'
import {
  socialAuthButtonTokens,
  socialAuthControlClass,
  socialAuthRowVariants,
  lastUsedBadgeVariants,
  socialAuthButtonVariants,
} from '../src/social-auth-button.styles.js'
import { PROVIDER_MARKS } from '../src/index.js'

const PROVIDERS: SocialProvider[] = ['google', 'github', 'microsoft', 'apple']

describe('PROVIDER_LABELS', () => {
  it('maps each provider to its "Continue with" label', () => {
    expect(PROVIDER_LABELS.google).toBe('Continue with Google')
    expect(PROVIDER_LABELS.github).toBe('Continue with GitHub')
    expect(PROVIDER_LABELS.microsoft).toBe('Continue with Microsoft')
    expect(PROVIDER_LABELS.apple).toBe('Continue with Apple')
  })
})

describe('createSocialAuthButton', () => {
  it.each(PROVIDERS)('sets data-provider for %s', (provider) => {
    const api = createSocialAuthButton({ provider })
    expect(api.dataAttributes['data-provider']).toBe(provider)
  })

  it('returns the provider label', () => {
    expect(createSocialAuthButton({ provider: 'google' }).label).toBe(
      'Continue with Google',
    )
  })

  it('marks github and apple monochrome, google and microsoft colored', () => {
    expect(createSocialAuthButton({ provider: 'github' }).mono).toBe(true)
    expect(createSocialAuthButton({ provider: 'apple' }).mono).toBe(true)
    expect(createSocialAuthButton({ provider: 'google' }).mono).toBe(false)
    expect(createSocialAuthButton({ provider: 'microsoft' }).mono).toBe(false)
  })
})

describe('PROVIDER_MARKS', () => {
  const fills = (provider: SocialProvider) => PROVIDER_MARKS[provider].paths.map((path) => path.fill)

  it('draws Google and Microsoft in all four of their colours', () => {
    expect(fills('google')).toEqual(['#4285F4', '#34A853', '#FBBC05', '#EA4335'])
    expect(fills('microsoft')).toEqual(['#F25022', '#7FBA00', '#00A4EF', '#FFB900'])
  })

  it('draws GitHub and Apple in the text colour', () => {
    expect(fills('github')).toEqual(['currentColor'])
    expect(fills('apple')).toEqual(['currentColor'])
  })

  it('comes with the button of each provider', () => {
    for (const provider of PROVIDERS) {
      expect(createSocialAuthButton({ provider }).mark).toBe(PROVIDER_MARKS[provider])
    }
  })
})

describe('variants', () => {
  it('row has two columns where two buttons fit in it, not by the width of the window', () => {
    const classes = socialAuthRowVariants()
    expect(classes).toContain('grid')
    expect(classes).toContain('minmax(min(100%,max(var(--rfr-social-auth-button-row-min-width,14.625rem),')
    expect(classes).not.toMatch(/(^| )(sm|md|lg):/)
    expect(classes).toContain('gap-[var(--rfr-social-auth-button-row-gap,0.75rem)]')
  })

  it('lastUsed badge is a floating pill', () => {
    const classes = lastUsedBadgeVariants()
    // Centred on the top edge, inside the end corner in both directions.
    expect(classes).toContain('top-0 -translate-y-1/2')
    expect(classes).toContain('end-3')
    expect(classes).toContain('var(--badge-radius,9999px)')
    expect(classes).toContain('hsl(var(--primary))')
  })

  it('lifts the badge clear of the label of a small button', () => {
    const classes = lastUsedBadgeVariants({ small: 'true' })
    expect(classes).toContain('top-0 -translate-y-3/4')
    expect(classes).not.toContain('-translate-y-1/2')
  })

  it('lets a press on the badge reach the button', () => {
    expect(lastUsedBadgeVariants()).toContain('pointer-events-none')
  })

  it('sizes the mark and the spinner alike, so loading never moves the label', () => {
    expect(socialAuthControlClass).toContain('[&_svg]:h-[var(--rfr-social-auth-button-icon-size,1.125rem)]')
    expect(socialAuthControlClass).toContain('[&_svg]:w-[var(--rfr-social-auth-button-icon-size,1.125rem)]')
  })

  it('reads every custom property it declares, and declares every one it reads', () => {
    const all = [socialAuthControlClass, socialAuthRowVariants(), lastUsedBadgeVariants()].join(' ')
    const read = new Set([...all.matchAll(/var\((--rfr-social-auth-button-[a-z-]+)/g)].map((match) => match[1]))
    const declared = Object.values(socialAuthButtonTokens.tokens).map((token) => token.variable)
    expect([...read].sort()).toEqual([...declared].sort())
  })

  it('button wrapper is relatively positioned', () => {
    expect(socialAuthButtonVariants().split(' ')).toEqual(expect.arrayContaining(['relative', 'flex']))
  })
})
