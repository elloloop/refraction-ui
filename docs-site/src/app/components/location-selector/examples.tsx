'use client'

import { useState } from 'react'
import { LocationSelector } from '@refraction-ui/react-location-selector'

interface LocationSelectorExamplesProps {
  section: 'basic' | 'controlled' | 'lists'
}

export function LocationSelectorExamples({ section }: LocationSelectorExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-md">
          <LocationSelector defaultCountry="US" defaultLanguage="en" />
        </div>
      </div>
    )
  }

  if (section === 'lists') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div lang="de" className="max-w-md">
          <LocationSelector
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
          />
        </div>
      </div>
    )
  }

  if (section === 'controlled') {
    return <ControlledExample />
  }

  return null
}

function ControlledExample() {
  const [country, setCountry] = useState('JP')
  const [language, setLanguage] = useState('ja')

  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="max-w-md">
        <LocationSelector
          defaultCountry="JP"
          defaultLanguage="ja"
          onCountryChange={setCountry}
          onLanguageChange={setLanguage}
        />
        <p className="mt-4 text-sm text-muted-foreground">
          Selected:{' '}
          <code className="rounded-sm bg-muted px-1 font-mono text-xs text-foreground">{country}</code> /{' '}
          <code className="rounded-sm bg-muted px-1 font-mono text-xs text-foreground">{language}</code>
        </p>
      </div>
    </div>
  )
}
