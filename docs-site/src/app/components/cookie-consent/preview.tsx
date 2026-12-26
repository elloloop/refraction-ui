'use client'

import type * as React from 'react'
import { CookieConsent, useCookieConsent } from '@refraction-ui/react-cookie-consent'
import { Scenery } from '../scenery'

/** What the components page shows for Cookie Consent: the banner on a small page, which keeps no choice. */
export default function Preview() {
  const consent = useCookieConsent({ storage: undefined })
  return (
    <div
      className="relative h-52 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background [transform:translateZ(0)]"
      style={{
        '--rfr-cookie-consent-duration': '0s',
        '--rfr-cookie-consent-inset': '0.5rem',
        '--rfr-cookie-consent-padding': '0.875rem',
        '--rfr-cookie-consent-gap': '0.75rem',
        '--rfr-button-height': '2rem',
        '--rfr-button-font-size': '0.75rem',
      } as React.CSSProperties}
    >
      <Scenery scene="dunes" className="absolute inset-0 size-full" />
      <CookieConsent consent={consent} description="They keep you signed in." />
    </div>
  )
}
