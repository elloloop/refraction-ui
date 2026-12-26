'use client'

import { Button } from '@refraction-ui/react-button'
import {
  useCookieConsent,
  CookieConsent,
  type CookieConsentConfig,
  type CookieConsentProps,
} from '@refraction-ui/react-cookie-consent'

interface CookieConsentExamplesProps {
  section: 'basic' | 'custom'
}

const categories: CookieConsentConfig['categories'] = [
  { id: 'necessary', label: 'Signing in', description: 'Keeps you signed in.', required: true },
  { id: 'analytics', label: 'Statistics', description: 'Shows us which pages are read.' },
]

export function CookieConsentExamples({ section }: CookieConsentExamplesProps) {
  if (section === 'basic') return <Site policyUrl="#" />
  if (section === 'custom') {
    return (
      <Site
        config={{ categories }}
        position="top"
        title="Your privacy"
        description="One cookie keeps you signed in. Another one counts visits, if you let it."
        policyUrl="#"
        policyLabel="Read our policy"
        labels={{ customize: 'Choose', acceptAll: 'Allow both' }}
      />
    )
  }
  return null
}

/** A page with the banner at one of its edges; the moved box is what `fixed` sticks to. */
function Site({ config, ...banner }: { config?: CookieConsentConfig } & Omit<CookieConsentProps, 'consent'>) {
  // Without a storage it forgets the choice when the page is left.
  const consent = useCookieConsent({ ...config, storage: undefined })
  const { categories, consented, preferences } = consent.state
  const allowed = categories.filter(({ id }) => preferences[id]).map(({ label }) => label.toLowerCase())
  return (
    <div
      className={`relative flex min-h-[29rem] flex-col overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)] ${banner.position === 'top' ? 'justify-end' : ''}`}
    >
      <div className="space-y-4 p-6 sm:p-8">
        <p className="text-base font-semibold text-foreground">Harbor Books</p>
        <p className="max-w-prose text-sm text-muted-foreground">
          New this week: three novels set at sea, and a history of maps. Order before noon and pick them up in the shop
          the same day.
        </p>
        <div className="flex flex-wrap items-center gap-3">
          <Button variant="outline" size="sm" onClick={() => consent.reset()} disabled={!consented}>
            Ask again
          </Button>
          <p className="text-sm text-muted-foreground" aria-live="polite">
            {consented ? `You allowed: ${allowed.join(', ')}.` : 'Nothing chosen yet.'}
          </p>
        </div>
      </div>
      <CookieConsent consent={consent} {...banner} />
    </div>
  )
}
