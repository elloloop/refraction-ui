import { LocationSelector } from '@refraction-ui/react-location-selector'

export default function Example() {
  return (
    <LocationSelector
      disabled
      labels={{ country: 'Land' }}
      countries={[
        { code: 'DE', name: 'Deutschland' },
        { code: 'AT', name: 'Österreich' },
      ]}
      languages={[{ code: 'de', name: 'Deutsch' }]}
      defaultCountry="AT"
      defaultLanguage="de"
    />
  )
}
