import { LanguageSelector } from '@refraction-ui/react-language-selector'
import { OpenList } from './open-list'

const languages = ['English', 'Français', 'Português', '日本語']

/** What the components page shows for LanguageSelector: its list drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-56 flex-col gap-1">
      <LanguageSelector
        value="Français"
        options={languages.map((language) => ({ value: language, label: language }))}
        className="w-full"
      />
      <OpenList label="Languages" groups={{ '': languages }} chosen={['Français']} highlighted="Português" />
    </div>
  )
}
