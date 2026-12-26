import { COUNTRIES, LANGUAGES } from '@refraction-ui/i18n'
import { generateId } from '@refraction-ui/shared'

/** A country or a language to choose. */
export interface LocationOption {
  /** What tells it from the others, such as `US`. */
  code: string
  /** The name shown. */
  name: string
}

/** The words of a location selector. */
export interface LocationSelectorLabels {
  /** The label of the first field. */
  country: string
  /** The label of the second field. */
  language: string
}

export const LOCATION_SELECTOR_DEFAULT_LABELS: LocationSelectorLabels = {
  country: 'Country',
  language: 'Language',
}

export interface LocationSelectorState {
  country: string
  language: string
}

export interface LocationSelectorOptions {
  defaultCountry?: string
  defaultLanguage?: string
  onCountryChange?: (country: string) => void
  onLanguageChange?: (language: string) => void
}

export function createLocationSelector(options: LocationSelectorOptions = {}) {
  const {
    defaultCountry = 'US',
    defaultLanguage = 'en',
    onCountryChange,
    onLanguageChange,
  } = options

  const state: LocationSelectorState = {
    country: defaultCountry,
    language: defaultLanguage,
  }

  const countryId = generateId('location-sel-country')
  const languageId = generateId('location-sel-language')

  function setCountry(country: string) {
    state.country = country
    onCountryChange?.(country)
  }

  function setLanguage(language: string) {
    state.language = language
    onLanguageChange?.(language)
  }

  const countries = Array.isArray(COUNTRIES) ? COUNTRIES : Object.values(COUNTRIES)
  const languages = Array.isArray(LANGUAGES) ? LANGUAGES : Object.values(LANGUAGES)

  return {
    state,
    setCountry,
    setLanguage,
    countries,
    languages,
    countryProps: {
      id: countryId,
      name: 'country',
    },
    languageProps: {
      id: languageId,
      name: 'language',
    },
  }
}