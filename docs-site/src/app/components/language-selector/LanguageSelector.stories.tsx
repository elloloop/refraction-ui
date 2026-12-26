import { useEffect, useRef, useState, type CSSProperties } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Input } from '@refraction-ui/react-input'
import { LanguageSelector, type LanguageOption } from '@refraction-ui/react-language-selector'
import { LanguageSelectorExamples } from './examples'
import { OpenList } from './open-list'

const meta: Meta<typeof LanguageSelector> = {
  title: 'Inputs/LanguageSelector',
  component: LanguageSelector,
  args: {
    options: [
      { value: 'en', label: 'English' },
      { value: 'es', label: 'Spanish' },
      { value: 'fr', label: 'French' },
      { value: 'de', label: 'German' },
      { value: 'ja', label: 'Japanese' },
    ],
  },
  argTypes: {
    options: { control: 'object' },
    onValueChange: { action: 'value changed' },
  },
}
export default meta

type Story = StoryObj<typeof LanguageSelector>

export const Default: Story = {
  render: (args) => {
    const [lang, setLang] = useState('en')
    return (
      <div className="space-y-2">
        <span className="block text-xs font-medium text-muted-foreground">Single Select</span>
        <LanguageSelector
          {...args}
          value={args.value ?? lang}
          onValueChange={(v) => {
            setLang(v as string)
            args.onValueChange?.(v)
          }}
        />
      </div>
    )
  },
}

const grouped: LanguageOption[] = [
  { value: 'en', label: 'English', group: 'Europe' },
  { value: 'fr', label: 'Français', group: 'Europe' },
  { value: 'pt', label: 'Português', group: 'Europe' },
  { value: 'ja', label: '日本語', group: 'Asia' },
  { value: 'hi', label: 'हिन्दी', group: 'Asia' },
  { value: 'eo', label: 'Esperanto' },
]
const longName = 'A language whose name is much longer than the room there is for it'

/** A real one that opens itself: its list opens at the choice. */
function OpensItself() {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => ref.current?.querySelector('button')?.click(), [])
  return <LanguageSelector ref={ref} multiple value={['fr', 'ja']} options={grouped} className="w-60" />
}

/** Beside an Input, empty, chosen, several chosen, long, and the list open. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-8">
      <div className="pb-60">
        <OpensItself />
      </div>
      <div className="grid grid-cols-4 items-start gap-4">
        <Input aria-label="An input beside it" defaultValue="An input beside it" />
        <LanguageSelector options={grouped} className="w-full" />
        <LanguageSelector value="pt" options={grouped} className="w-full" />
        <LanguageSelector multiple value={['en', 'fr', 'pt', 'ja', 'hi']} options={grouped} className="w-full" />
        <LanguageSelector value="long" options={[{ value: 'long', label: longName }]} className="w-full" />
        <LanguageSelector placeholder={longName} options={grouped} className="w-full" />
        <LanguageSelector value="en" options={grouped} />
      </div>
      <div className="grid grid-cols-4 items-start gap-4">
        <OpenList label="One chosen" groups={{ '': ['English', 'Français', 'Português'] }} chosen={['Français']} highlighted="Português" />
        <OpenList
          label="Several chosen"
          groups={{ Europe: ['English', 'Français'], Asia: ['日本語', 'हिन्दी'] }}
          chosen={['English', '日本語']}
          highlighted="日本語"
        />
        <OpenList label="Long rows" groups={{ [longName]: [longName, 'English'] }} chosen={[longName]} />
        <OpenList label="Many" groups={{ '': ['Dansk', 'Deutsch', 'Eesti', 'English', 'Español', 'Français'] }} chosen={['Eesti']} className="max-h-36" />
      </div>
    </div>
  ),
}

/** Every size, disabled, and with a choice missing. */
export const States: Story = {
  render: () => <LanguageSelectorExamples section="states" />,
}

/** A brand's own language selector, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex w-[36rem] items-start gap-3"
      style={{
        '--rfr-language-selector-radius': '9999px',
        '--rfr-language-selector-height': '3rem',
        '--rfr-language-selector-padding-x': '1.25rem',
        '--rfr-language-selector-bg': 'hsl(var(--foreground))',
        '--rfr-language-selector-fg': 'hsl(var(--background))',
        '--rfr-language-selector-icon-fg': 'hsl(var(--background))',
        '--rfr-language-selector-border': 'transparent',
        '--rfr-language-selector-border-hover': 'transparent',
        '--rfr-language-selector-shadow': 'none',
        '--rfr-menu-bg': 'hsl(var(--foreground))',
        '--rfr-menu-fg': 'hsl(var(--background))',
        '--rfr-menu-border': 'hsl(var(--foreground))',
        '--rfr-menu-radius': '1.5rem',
        '--rfr-menu-padding-x': '0.5rem',
        '--rfr-menu-padding-y': '0.5rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--background))',
        '--rfr-menu-item-fg-active': 'hsl(var(--foreground))',
        '--rfr-menu-icon-fg': 'currentColor',
      } as CSSProperties}
    >
      <LanguageSelector value="fr" options={grouped} className="w-1/2" />
      <OpenList label="Languages" groups={{ '': ['English', 'Français', 'Português'] }} chosen={['Français']} highlighted="Português" className="w-1/2!" />
    </div>
  ),
}
