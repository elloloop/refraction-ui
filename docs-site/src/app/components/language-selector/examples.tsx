'use client'

import { useId, useState } from 'react'
import { LanguageSelector, type LanguageOption } from '@refraction-ui/react-language-selector'
import { OpenList } from './open-list'

interface LanguageSelectorExamplesProps {
  section: 'basic' | 'multiple' | 'states' | 'open'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

const languages: LanguageOption[] = [
  { value: 'en', label: 'English' },
  { value: 'es', label: 'Español' },
  { value: 'fr', label: 'Français' },
  { value: 'de', label: 'Deutsch' },
  { value: 'ja', label: '日本語' },
]

const welcome: Record<string, { title: string; text: string }> = {
  en: { title: 'Welcome back', text: 'Your train to Lisbon leaves at 14:20 from platform 6.' },
  es: { title: 'Hola de nuevo', text: 'Tu tren a Lisboa sale a las 14:20 del andén 6.' },
  fr: { title: 'Bon retour', text: 'Votre train pour Lisbonne part à 14 h 20, voie 6.' },
  de: { title: 'Willkommen zurück', text: 'Ihr Zug nach Lissabon fährt um 14:20 Uhr von Gleis 6 ab.' },
  ja: { title: 'おかえりなさい', text: 'リスボン行きの列車は14時20分に6番線から発車します。' },
}

const spoken: LanguageOption[] = [
  { value: 'en', label: 'English', group: 'Europe' },
  { value: 'fr', label: 'Français', group: 'Europe' },
  { value: 'pt', label: 'Português', group: 'Europe' },
  { value: 'hi', label: 'हिन्दी', group: 'Asia' },
  { value: 'ja', label: '日本語', group: 'Asia' },
]

/** The place it is made for: the page follows the language that is picked. */
function Page() {
  const label = useId()
  const [language, setLanguage] = useState('en')
  return (
    <div className={frame}>
      <div className="mx-auto max-w-xl space-y-5">
        <div className="flex flex-wrap items-center justify-end gap-2.5 border-b border-border pb-5">
          <span id={label} className="text-sm text-muted-foreground">
            Language
          </span>
          <LanguageSelector
            aria-labelledby={label}
            value={language}
            onValueChange={(next) => setLanguage(String(next))}
            options={languages}
          />
        </div>
        <div lang={language} aria-live="polite" className="space-y-1">
          <p className="text-lg font-semibold text-foreground">{welcome[language].title}</p>
          <p className="text-sm leading-relaxed text-muted-foreground">{welcome[language].text}</p>
        </div>
      </div>
    </div>
  )
}

function Spoken() {
  const label = useId()
  const [chosen, setChosen] = useState(['en', 'hi'])
  return (
    <div className={frame}>
      <div className="max-w-64 space-y-1.5">
        <span id={label} className="block text-sm font-medium text-foreground">
          Languages you speak
        </span>
        <LanguageSelector
          multiple
          aria-labelledby={label}
          value={chosen}
          onValueChange={(next) => setChosen([next].flat())}
          options={spoken}
          placeholder="Choose languages"
          className="w-full"
        />
        <p className="text-xs text-muted-foreground">Guests see these on your profile.</p>
      </div>
    </div>
  )
}

/** Every size, disabled, and with a choice missing. */
function States() {
  const error = useId()
  return (
    <div className={`${frame} flex flex-wrap items-start gap-4`}>
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <LanguageSelector key={size} size={size} defaultValue="en" options={languages} />
      ))}
      <LanguageSelector disabled defaultValue="en" options={languages} />
      <div className="space-y-1.5">
        <LanguageSelector aria-invalid aria-describedby={error} options={languages} />
        <p id={error} className="text-xs text-destructive-text">
          Choose a language to go on.
        </p>
      </div>
    </div>
  )
}

export function LanguageSelectorExamples({ section }: LanguageSelectorExamplesProps) {
  if (section === 'basic') return <Page />
  if (section === 'multiple') return <Spoken />
  if (section === 'states') return <States />
  return (
    // The open list is drawn in place, to be seen without a press.
    <div className={`${frame} grid gap-6 sm:grid-cols-2`}>
      <OpenList
        label="Languages"
        groups={{ '': languages.map((language) => language.label) }}
        chosen={['Français']}
        highlighted="Deutsch"
      />
      <OpenList
        label="Languages you speak"
        groups={{ Europe: ['English', 'Français', 'Português'], Asia: ['हिन्दी', '日本語'] }}
        chosen={['English', 'हिन्दी']}
        highlighted="Português"
      />
    </div>
  )
}
