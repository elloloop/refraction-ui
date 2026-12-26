import { LanguageSelector } from '@refraction-ui/react-language-selector'

const languages = [
  { value: 'en', label: 'English', group: 'Europe' },
  { value: 'fr', label: 'Français', group: 'Europe' },
  { value: 'hi', label: 'हिन्दी', group: 'Asia' },
]

export default function Example() {
  return (
    <div>
      <LanguageSelector size="sm" defaultValue="fr" options={languages} />
      <LanguageSelector size="lg" multiple defaultValue={['en', 'hi']} options={languages} />
      <LanguageSelector disabled defaultValue="en" options={languages} />
      <LanguageSelector aria-invalid="true" aria-describedby="language-error" options={languages} />
    </div>
  )
}
