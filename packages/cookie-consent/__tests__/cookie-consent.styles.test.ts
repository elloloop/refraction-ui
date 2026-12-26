import { describe, expect, it } from 'vitest'
import * as consent from '../src/index.js'

const classes = Object.entries(consent)
  .filter(([name]) => name.endsWith('Class'))
  .flatMap(([, value]) => (typeof value === 'string' ? [value] : Object.values(value as Record<string, string>)))
  .join(' ')

describe('cookie consent classes', () => {
  it('read every custom property they declare, with the fallback they declare', () => {
    for (const { variable, fallback } of Object.values(consent.cookieConsentTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })

  it('draw buttons, switches and the badge from those components\' own custom properties', () => {
    expect(consent.cookieConsentPrimaryButtonClass).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(consent.cookieConsentOutlineButtonClass).toContain('bg-[var(--rfr-button-outline-bg,hsl(var(--background)))]')
    expect(consent.cookieConsentQuietButtonClass).toContain('bg-[var(--rfr-button-ghost-bg,transparent)]')
    expect(consent.cookieConsentSwitchClass.on).toContain('bg-[var(--rfr-switch-bg-checked,hsl(var(--primary)))]')
    expect(consent.cookieConsentSwitchClass.off).toContain('bg-[var(--rfr-switch-bg,hsl(var(--muted-foreground)/0.8))]')
    expect(consent.cookieConsentBadgeClass).toContain('bg-[var(--rfr-badge-secondary-bg,hsl(var(--secondary)))]')
  })

  it('keep one gap beside the text everywhere, and the cookie half as large as its chip', () => {
    for (const each of [consent.cookieConsentPromptClass, consent.cookieConsentHeaderClass, consent.cookieConsentCategoryClass]) {
      expect(each).toContain('gap-[var(--rfr-cookie-consent-gap,1rem)]')
    }
    expect(consent.cookieConsentIconClass).toContain('text-[length:calc(var(--rfr-cookie-consent-icon-size,2.5rem)/2)]')
  })

  it('keep the banner and its views away while they carry hidden', () => {
    for (const each of [consent.cookieConsentClass, consent.cookieConsentPromptClass, consent.cookieConsentSettingsClass]) {
      expect(each).toContain('[&[hidden]]:hidden')
    }
  })

  it('let the pointer through beside the banner, and keep a tall one within the window', () => {
    expect(consent.cookieConsentClass).toContain('pointer-events-none')
    expect(consent.cookieConsentPanelClass).toContain('pointer-events-auto')
    expect(consent.cookieConsentPanelClass).toContain('overflow-y-auto')
  })
})
