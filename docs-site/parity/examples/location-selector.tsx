import { LocationSelector } from '@refraction-ui/react-location-selector'
import type { Examples } from '../main'

const examples: Examples = {
  basic: () => <LocationSelector />,
  chosen: () => <LocationSelector defaultCountry="IN" defaultLanguage="hi" />,
  own: () => (
    <LocationSelector
      defaultCountry="long"
      defaultLanguage="fr"
      countries={[
        { code: 'long', name: 'The United Kingdom of Great Britain and Northern Ireland' },
        { code: 'fr', name: 'France' },
      ]}
      languages={[
        { code: 'fr', name: 'Français' },
        { code: 'de', name: 'Deutsch' },
      ]}
      labels={{ country: 'Where you live', language: 'The language you would like to read in' }}
    />
  ),
  disabled: () => <LocationSelector disabled />,
  narrow: () => (
    <div className="w-60">
      <LocationSelector />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <LocationSelector />
    </div>
  ),
}

export default examples
