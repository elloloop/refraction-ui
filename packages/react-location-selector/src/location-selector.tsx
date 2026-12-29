import * as React from 'react'
import {
  createLocationSelector,
  LOCATION_SELECTOR_DEFAULT_LABELS,
  locationSelectorClass,
  locationSelectorControlClass,
  locationSelectorFieldClass,
  locationSelectorIconClass,
  locationSelectorLabelClass,
  locationSelectorSelectClass,
  type LocationOption,
  type LocationSelectorLabels,
} from '@refraction-ui/location-selector'
import { cn } from '@refraction-ui/shared'

export interface LocationSelectorProps {
  /** The code of the country chosen at first. */
  defaultCountry?: string
  /** The code of the language chosen at first. */
  defaultLanguage?: string
  onCountryChange?: (country: string) => void
  onLanguageChange?: (language: string) => void
  /** The countries to choose from. Defaults to a list of 56. */
  countries?: readonly LocationOption[]
  /** The languages to choose from. Defaults to a list of 48. */
  languages?: readonly LocationOption[]
  /** The words over the two fields, for another language. */
  labels?: Partial<LocationSelectorLabels>
  /** Dims both fields, which cannot be used then. */
  disabled?: boolean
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
  function LocationSelector(
    {
      defaultCountry = 'US',
      defaultLanguage = 'en',
      onCountryChange,
      onLanguageChange,
      countries,
      languages,
      labels,
      disabled,
      className,
    },
    ref,
  ) {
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

  const countryOptions = countries ?? api.countries
  const languageOptions = languages ?? api.languages

  // A default that arrives later takes the place of a choice that is not offered.
  const [defaults, setDefaults] = React.useState({ country: defaultCountry, language: defaultLanguage })
  if (defaults.country !== defaultCountry || defaults.language !== defaultLanguage) {
    const offered = (options: readonly LocationOption[], code: string) => options.some((o) => o.code === code)
    if (defaults.country !== defaultCountry && !offered(countryOptions, country)) setCountry(defaultCountry)
    if (defaults.language !== defaultLanguage && !offered(languageOptions, language)) setLanguage(defaultLanguage)
    setDefaults({ country: defaultCountry, language: defaultLanguage })
  }

  const words = { ...LOCATION_SELECTOR_DEFAULT_LABELS, ...labels }
  const field = (
    fieldId: string,
    name: string,
    label: string,
    value: string,
    options: readonly LocationOption[],
    onPick: (code: string) => void,
  ) =>
    React.createElement(
      'div',
      { className: locationSelectorFieldClass },
      React.createElement('label', { htmlFor: fieldId, className: locationSelectorLabelClass }, label),
      React.createElement(
        'div',
        { className: locationSelectorControlClass },
        React.createElement(
          'select',
          {
            id: fieldId,
            name,
            value,
            disabled,
            onChange: (e: React.ChangeEvent<HTMLSelectElement>) => onPick(e.target.value),
            className: locationSelectorSelectClass,
          },
          options.map((option) => React.createElement('option', { key: option.code, value: option.code }, option.name)),
        ),
        React.createElement(Chevron),
      ),
    )

  return React.createElement(
    'div',
    { ref, className: cn(locationSelectorClass, className) },
    field(countryId, api.countryProps.name, words.country, country, countryOptions, api.setCountry),
    field(languageId, api.languageProps.name, words.language, language, languageOptions, api.setLanguage),
  )
  },
)
