import { LocationSelectorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const locationSelectorProps = [
  {
    name: 'defaultCountry',
    type: 'string',
    default: "'US'",
    description: 'Initially selected country code.',
  },
  {
    name: 'defaultLanguage',
    type: 'string',
    default: "'en'",
    description: 'Initially selected language code.',
  },
  {
    name: 'onCountryChange',
    type: '(country: string) => void',
    description: 'Called with the new country code whenever the country selection changes.',
  },
  {
    name: 'onLanguageChange',
    type: '(language: string) => void',
    description: 'Called with the new language code whenever the language selection changes.',
  },
  {
    name: 'countries',
    type: '{ code: string; name: string }[]',
    description: 'The countries to choose from. Without it there is a list of 56.',
  },
  {
    name: 'languages',
    type: '{ code: string; name: string }[]',
    description: 'The languages to choose from. Without it there is a list of 48.',
  },
  {
    name: 'labels',
    type: '{ country?: string; language?: string }',
    default: "{ country: 'Country', language: 'Language' }",
    description: 'The words over the two fields, for another language.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Dims both fields, which cannot be used then.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes applied to the wrapper.',
  },
]

const usageCode = `import { useState } from 'react'
import { LocationSelector } from '@refraction-ui/react'

export function RegionSettings() {
  const [country, setCountry] = useState('JP')
  const [language, setLanguage] = useState('ja')

  return (
    <LocationSelector
      defaultCountry={country}
      defaultLanguage={language}
      onCountryChange={setCountry}
      onLanguageChange={setLanguage}
    />
  )
}`

const astroCode = `---
import { LocationSelector } from '@refraction-ui/astro'
---

<!-- The two selects are named country and language, so a form sends both. -->
<form method="get">
  <LocationSelector defaultCountry="JP" defaultLanguage="ja" />
  <button type="submit">Save</button>
</form>`

const listsCode = `<LocationSelector
  labels={{ country: 'Land', language: 'Sprache' }}
  countries={[
    { code: 'DE', name: 'Deutschland' },
    { code: 'AT', name: 'Österreich' },
    { code: 'CH', name: 'Schweiz' },
  ]}
  languages={[
    { code: 'de', name: 'Deutsch' },
    { code: 'fr', name: 'Französisch' },
  ]}
  defaultCountry="AT"
  defaultLanguage="de"
/>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-location-selector-gap: 1.5rem;
  --rfr-location-selector-radius: 0;
  --rfr-location-selector-height: 3rem;
  --rfr-location-selector-padding-x: 1rem;
  --rfr-location-selector-border: hsl(var(--foreground));
  --rfr-location-selector-ring: hsl(var(--primary));
  --rfr-location-selector-shadow: none;
}`

export default function LocationSelectorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Location Selector</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Two labelled selects, one for a country and one for a language, with their lists built in.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The two sit side by side where each has room for a name, and one above the other in a narrow column or on a phone.
        </p>
        <LocationSelectorExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Reacting to changes</h2>
        <p className="text-sm text-muted-foreground">
          Use <code className="text-xs bg-muted px-1 rounded">onCountryChange</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">onLanguageChange</code> to keep what was chosen. Each is called with a code, such as{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">JP</code> or{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">ja</code>.
        </p>
        <LocationSelectorExamples section="controlled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own lists and words</h2>
        <p className="text-sm text-muted-foreground">
          Give it the countries and languages you serve, in the order and the language people should read them.
        </p>
        <LocationSelectorExamples section="lists" />
        <CodeBlock code={listsCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The room between the fields and their fill, outline, corners, height, type and shadow are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">locationSelectorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={locationSelectorProps} />
      </section>
    </div>
  )
}
