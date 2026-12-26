import { CookieConsentExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const props = [
  { name: 'consent', type: 'UseCookieConsentResult', description: 'The choices and what can be done with them, from `useCookieConsent()`.' },
  { name: 'position', type: "'bottom' | 'top'", default: "'bottom'", description: 'The edge of the window the banner sits at.' },
  { name: 'title', type: 'string', default: "'We use cookies'", description: 'The heading.' },
  { name: 'description', type: 'ReactNode', description: 'The text below it. Left out, it says what cookies are for.' },
  { name: 'policyUrl', type: 'string', description: 'Address of the full policy. Left out, there is no link.' },
  { name: 'policyLabel', type: 'string', default: "'Cookie policy'", description: 'Text of that link.' },
  { name: 'labels', type: 'Partial<CookieConsentLabels>', description: 'The other words: `banner` (its name for a screen reader), `customize`, `rejectAll`, `acceptAll`, `settingsTitle`, `settingsDescription`, `alwaysOn`, `back` and `save`. What is left out stays English.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const hookOptions = [
  { name: 'categories', type: 'CookieCategory[]', description: 'What can be allowed: `id`, `label`, `description`, and `required` for what is always on. Four usual ones are the default.' },
  { name: 'version', type: 'string', description: 'A new one asks everybody again.' },
  { name: 'onChange', type: '(preferences: Record<string, boolean>) => void', description: 'Called when a choice is saved.' },
  { name: 'storage', type: 'CookieStorage', default: 'localStorage', description: 'Where the choice is kept: anything with `get`, `set` and `remove`. It is read while the page is drawn, on the server too, and must give the same answer there as in the browser.' },
  { name: 'storageKey', type: 'string', default: "'rfr-cookie-consent'", description: 'The name it is kept under.' },
]

const usageCode = `import { useCookieConsent, CookieConsent } from '@refraction-ui/react'

export function App() {
  const consent = useCookieConsent({
    version: '2026-01', // a new one asks everybody again
    onChange: (prefs) => {
      if (prefs.analytics) loadAnalytics()
    },
  })
  return (
    <>
      {/* your app */}
      <CookieConsent consent={consent} policyUrl="/cookies" />
    </>
  )
}`

const astroCode = `---
import { CookieConsent } from '@refraction-ui/astro'
---

<CookieConsent version="2026-01" policyUrl="/cookies" />

<script>
  document.addEventListener('rfr:cookie-consent', (event) => {
    if (event.detail.analytics) loadAnalytics()
  })
</script>`

const customCode = `const consent = useCookieConsent({
  categories: [
    { id: 'necessary', label: 'Signing in', description: 'Keeps you signed in.', required: true },
    { id: 'analytics', label: 'Statistics', description: 'Shows us which pages are read.' },
  ],
})

<CookieConsent
  consent={consent}
  position="top"
  title="Your privacy"
  description="One cookie keeps you signed in. Another one counts visits, if you let it."
  policyUrl="/privacy"
  policyLabel="Read our policy"
  labels={{ customize: 'Choose', acceptAll: 'Allow both' }}
/>`

const customAstroCode = `---
const categories = [
  { id: 'necessary', label: 'Signing in', description: 'Keeps you signed in.', required: true },
  { id: 'analytics', label: 'Statistics', description: 'Shows us which pages are read.' },
]
---

<CookieConsent
  categories={categories}
  position="top"
  title="Your privacy"
  description="One cookie keeps you signed in. Another one counts visits, if you let it."
  policyUrl="/privacy"
  policyLabel="Read our policy"
  labels={{ customize: 'Choose', acceptAll: 'Allow both' }}
/>`

const brandCode = `/* Once for the whole app. Buttons and switches follow --rfr-button-* and --rfr-switch-*. */
:root {
  --rfr-cookie-consent-width: 26rem;
  --rfr-cookie-consent-radius: 1.75rem;
  --rfr-cookie-consent-inset: 1.5rem;
  --rfr-cookie-consent-padding: 1.75rem;
  --rfr-cookie-consent-icon-bg: hsl(var(--primary-soft));
}`

export default function CookieConsentPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Cookie Consent</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          A banner that asks which cookies a visitor allows, all, none or by category, and remembers the answer until your
          policy changes.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          In your app the banner sits at the edge of the window. Here it stays inside the box, and forgets your choice when
          you leave. Customize shows the categories.
        </p>
        <CookieConsentExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
        <p className="text-sm text-muted-foreground">
          Let visitors change their mind: in React, a link in your footer that calls{' '}
          <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">consent.openSettings()</code> shows the banner
          again with their choice.
        </p>
        <p className="text-sm text-muted-foreground">
          A server cannot read <code className="text-xs bg-muted px-1 rounded-sm">localStorage</code>, so a page it draws
          has the banner in it until your script runs, also for a visitor who has answered. To leave it out from the
          start, keep the choice in a cookie: pass a{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">storage</code> that reads the cookie of the request on the
          server. In Astro the banner is hidden until its script has looked.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own words and categories</h2>
        <p className="text-sm text-muted-foreground">
          At the top of the window, with two categories, a text of its own and other names on two of its buttons.
        </p>
        <CookieConsentExamples section="custom" />
        <CodeBlock frameworks={{ react: customCode, astro: customAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Color, corners, width, room and type of the banner are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">cookieConsentTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">CookieConsent props</h2>
        <PropsTable props={props} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">useCookieConsent options</h2>
        <p className="text-sm text-muted-foreground">
          In Astro, <code className="text-xs bg-muted px-1 rounded-sm">categories</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">version</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">storageKey</code> are props of the banner itself.
        </p>
        <PropsTable props={hookOptions} />
      </section>
    </div>
  )
}
