import { LanguageSelector, type LanguageSelectorProps } from '@refraction-ui/react-language-selector'
import type { Examples } from '../main'

const languages = [
  { value: 'en', label: 'English' },
  { value: 'fr', label: 'Français' },
  { value: 'de', label: 'Deutsch' },
  { value: 'es', label: 'Español' },
  { value: 'pt', label: 'Português (Brasil)' },
]

const regions = [
  { value: 'en', label: 'English', group: 'Europe' },
  { value: 'fr', label: 'Français', group: 'Europe' },
  { value: 'id', label: 'Bahasa Indonesia', group: 'Asia' },
  { value: 'vi', label: 'Tiếng Việt', group: 'Asia' },
  { value: 'eo', label: 'Esperanto' },
]

const Pick = (props: Omit<LanguageSelectorProps, 'options'>) => <LanguageSelector options={languages} {...props} />

const column = 'flex w-60 flex-col items-start gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Pick aria-label="Language" />
      <Pick aria-label="Reading" defaultValue="fr" />
      <Pick aria-label="Invalid" aria-invalid />
      <Pick aria-label="Disabled" defaultValue="de" disabled />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Pick aria-label="Small" size="sm" defaultValue="en" />
      <Pick aria-label="Default" defaultValue="en" />
      <Pick aria-label="Large" size="lg" defaultValue="en" />
    </div>
  ),
  multiple: () => (
    <div className={column}>
      <Pick aria-label="Spoken" multiple defaultValue={['en', 'fr']} />
      <Pick aria-label="Written" multiple defaultValue={['en', 'fr', 'de', 'es', 'pt']} />
    </div>
  ),
  groups: () => (
    <div className={column}>
      <LanguageSelector aria-label="Region" options={regions} defaultValue="id" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Pick aria-label="Language" />
      <Pick aria-label="Reading" defaultValue="fr" />
    </div>
  ),
}
export default examples
