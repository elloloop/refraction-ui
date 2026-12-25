import * as React from 'react'
import {
  createLocationSelector,
  locationSelectorClass,
  locationSelectorControlClass,
  locationSelectorFieldClass,
  locationSelectorIconClass,
  locationSelectorLabelClass,
  locationSelectorSelectClass,
} from '@refraction-ui/location-selector'
import { cn } from '@refraction-ui/shared'

export interface LocationSelectorProps {
  defaultCountry?: string
  defaultLanguage?: string
  onCountryChange?: (country: string) => void
  onLanguageChange?: (language: string) => void
  className?: string
}

/** The arrow over a select, in place of the platform's own. */
function Chevron() {
  return React.createElement(
    'svg',
    {
      className: locationSelectorIconClass,
      xmlns: 'http://www.w3.org/2000/svg',
      viewBox: '0 0 24 24',
      fill: 'none',
      stroke: 'currentColor',
      strokeWidth: 2,
      strokeLinecap: 'round',
      strokeLinejoin: 'round',
      'aria-hidden': 'true',
    },
    React.createElement('path', { d: 'm6 9 6 6 6-6' }),
  )
}

export const LocationSelector = React.forwardRef<HTMLDivElement, LocationSelectorProps>(
  function LocationSelector({ defaultCountry = 'US', defaultLanguage = 'en', onCountryChange, onLanguageChange, className }, ref) {
  const [country, setCountry] = React.useState(defaultCountry)
  const [language, setLanguage] = React.useState(defaultLanguage)

  // The same on the server and after every render, unlike the core's counter.
  const id = React.useId()
  const countryId = `location-sel-country-${id}`
  const languageId = `location-sel-language-${id}`

  const handleCountryChange = React.useCallback(
    (c: string) => {
      setCountry(c)
      onCountryChange?.(c)
    },
    [onCountryChange],
  )

  const handleLanguageChange = React.useCallback(
    (l: string) => {
      setLanguage(l)
      onLanguageChange?.(l)
    },
    [onLanguageChange],
  )

  const api = React.useMemo(
    () =>
      createLocationSelector({
        defaultCountry,
        defaultLanguage,
        onCountryChange: handleCountryChange,
        onLanguageChange: handleLanguageChange,
      }),
    [defaultCountry, defaultLanguage, handleCountryChange, handleLanguageChange],
  )

  return React.createElement(
    'div',
    { ref, className: cn(locationSelectorClass, className) },
    React.createElement(
      'div',
      { className: locationSelectorFieldClass },
      React.createElement('label', { htmlFor: countryId, className: locationSelectorLabelClass }, 'Country'),
      React.createElement(
        'div',
        { className: locationSelectorControlClass },
        React.createElement(
          'select',
          {
            id: countryId,
            name: api.countryProps.name,
            value: country,
            onChange: (e: React.ChangeEvent<HTMLSelectElement>) => api.setCountry(e.target.value),
            className: locationSelectorSelectClass,
          },
          api.countries.map((c: any) =>
            React.createElement('option', { key: c.code || c.id || c, value: c.code || c.id || c }, c.name || c.label || c)
          ),
        ),
        React.createElement(Chevron),
      ),
    ),
    React.createElement(
      'div',
      { className: locationSelectorFieldClass },
      React.createElement('label', { htmlFor: languageId, className: locationSelectorLabelClass }, 'Language'),
      React.createElement(
        'div',
        { className: locationSelectorControlClass },
        React.createElement(
          'select',
          {
            id: languageId,
            name: api.languageProps.name,
            value: language,
            onChange: (e: React.ChangeEvent<HTMLSelectElement>) => api.setLanguage(e.target.value),
            className: locationSelectorSelectClass,
          },
          api.languages.map((l: any) =>
            React.createElement('option', { key: l.code || l.id || l, value: l.code || l.id || l }, l.name || l.label || l)
          ),
        ),
        React.createElement(Chevron),
      ),
    ),
  )
  },
)
