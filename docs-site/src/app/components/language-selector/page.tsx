import { LanguageSelectorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const langSelectorProps = [
  { name: 'options', type: 'LanguageOption[]', description: 'The languages, in the order they are listed: `{ value, label, group? }`. Those with the same `group` stand under its name.' },
  { name: 'value', type: 'string | string[]', description: 'The chosen language, or a list of them with `multiple`. A new one replaces the choice made in the field.' },
  { name: 'defaultValue', type: 'string | string[]', description: 'React only. The one chosen at first, for a field that keeps the choice itself. In Astro it is `value`.' },
  { name: 'onValueChange', type: '(value: string | string[]) => void', description: 'React only. Called with the new choice, a list with `multiple`. In Astro the element sends a `change` event with `detail.value`.' },
  { name: 'multiple', type: 'boolean', default: 'false', description: 'Lets people choose several. The list stays open while they do.' },
  { name: 'placeholder', type: 'string', default: "'Select language...'", description: 'Shown while none is chosen.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'The height and the text. The default is as high as an Input.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Dims the field and keeps its list closed.' },
  { name: 'aria-label', type: 'string', default: "'Language'", description: 'Names the field and its list for assistive technology.' },
  { name: 'aria-labelledby', type: 'string', description: 'The id of a visible label that names them instead.' },
  { name: 'aria-describedby', type: 'string', description: 'The id of a hint or an error message of the field.' },
  { name: 'aria-invalid', type: "boolean | 'true' | 'false'", description: 'Shows that the choice is wrong or missing, and tells assistive technology.' },
  { name: 'className', type: 'string', description: 'Classes of the element around it. Give it a width here. In Astro it is `class`.' },
]

const usageCode = `import { useState } from 'react'
import { LanguageSelector } from '@refraction-ui/react'

const languages = [
  { value: 'en', label: 'English' },
  { value: 'es', label: 'Español' },
  { value: 'fr', label: 'Français' },
]

export function SiteLanguage() {
  const [language, setLanguage] = useState('en')
  return (
    <LanguageSelector
      value={language}
      onValueChange={(next) => setLanguage(String(next))}
      options={languages}
    />
  )
}`

const astroCode = `---
import { LanguageSelector } from '@refraction-ui/astro'

const languages = [
  { value: 'en', label: 'English' },
  { value: 'es', label: 'Español' },
  { value: 'fr', label: 'Français' },
]
---

<LanguageSelector id="site-language" value="en" options={languages} />

<script>
  document.getElementById('site-language')?.addEventListener('change', (event) => {
    location.href = \`/\${(event as CustomEvent).detail.value}/\`
  })
</script>`

const multipleCode = `const languages = [
  { value: 'en', label: 'English', group: 'Europe' },
  { value: 'fr', label: 'Français', group: 'Europe' },
  { value: 'hi', label: 'हिन्दी', group: 'Asia' },
]

<LanguageSelector
  multiple
  value={spoken}
  onValueChange={(next) => setSpoken([next].flat())}
  options={languages}
  placeholder="Choose languages"
/>`

const statesCode = `<LanguageSelector size="sm" defaultValue="en" options={languages} />
<LanguageSelector size="lg" defaultValue="en" options={languages} />
<LanguageSelector disabled defaultValue="en" options={languages} />

<LanguageSelector aria-invalid aria-describedby="language-error" options={languages} />
<p id="language-error">Choose a language to go on.</p>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-language-selector-radius: 0px;
  --rfr-language-selector-height: 3rem;
  --rfr-language-selector-padding-x: 1rem;
  --rfr-language-selector-border: hsl(var(--foreground));
  --rfr-language-selector-ring: hsl(var(--primary));
  --rfr-language-selector-shadow: none;

  /* The list looks like every other menu. */
  --rfr-menu-radius: 0px;
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-bg-active: hsl(var(--primary));
  --rfr-menu-item-fg-active: hsl(var(--primary-foreground));
}`

export default function LanguageSelectorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Language Selector</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A list to pick a language from, or several, each written the way its own speakers write it.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Pick a language and the text follows. The arrow keys, Home and End move through the list, Enter picks and
          Escape closes it.
        </p>
        <LanguageSelectorExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Several languages</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>multiple</code> the list stays open while people choose. A{' '}
          <code className={code}>group</code> puts languages under a heading.
        </p>
        <LanguageSelectorExamples section="multiple" />
        <CodeBlock code={multipleCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The open list</h2>
        <p className="text-sm text-muted-foreground">
          One chosen, and several under headings. The check marks what is chosen, the fill is where the keyboard or the
          pointer is.
        </p>
        <LanguageSelectorExamples section="open" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes and states</h2>
        <p className="text-sm text-muted-foreground">
          Three heights, the same as those of an Input. With <code className={code}>aria-invalid</code> the outline and the
          ring say that a choice is wrong or missing.
        </p>
        <LanguageSelectorExamples section="states" />
        <CodeBlock code={statesCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height, type and shadow of the field are custom properties, and so is the look of its list. Each one left out follows the theme;{' '}
          <code className={code}>languageSelectorTokens</code> lists those of the field, and{' '}
          <code className={code}>menuTokens</code> those of every list.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={langSelectorProps} />
      </section>
    </div>
  )
}
