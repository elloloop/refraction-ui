import { useState, type CSSProperties } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { LocationSelector } from '@refraction-ui/react-location-selector'

const meta: Meta<typeof LocationSelector> = {
  title: 'Inputs/LocationSelector',
  component: LocationSelector,
  args: {
    defaultCountry: 'US',
    defaultLanguage: 'en',
  },
  argTypes: {
    defaultCountry: { control: 'text' },
    defaultLanguage: { control: 'text' },
    onCountryChange: { action: 'country changed' },
    onLanguageChange: { action: 'language changed' },
  },
}
export default meta

type Story = StoryObj<typeof LocationSelector>

export const Uncontrolled: Story = {
  render: (args) => (
    <div className="max-w-md w-full">
      <LocationSelector {...args} />
    </div>
  ),
}

export const Controlled: Story = {
  render: (args) => {
    const [country, setCountry] = useState('US')
    const [language, setLanguage] = useState('en')
    return (
      <div className="max-w-md w-full">
        <LocationSelector
          {...args}
          defaultCountry={country}
          defaultLanguage={language}
          onCountryChange={(c) => {
            setCountry(c)
            args.onCountryChange?.(c)
          }}
          onLanguageChange={(l) => {
            setLanguage(l)
            args.onLanguageChange?.(l)
          }}
        />
        <p className="mt-4 text-sm text-muted-foreground">
          Selected:{' '}
          <code className="rounded-sm bg-muted px-1 font-mono text-xs">{country}</code> /{' '}
          <code className="rounded-sm bg-muted px-1 font-mono text-xs">{language}</code>
        </p>
      </div>
    )
  },
}

/** Side by side, in a narrow column, and with each field short of room. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-8">
      <LocationSelector className="w-[28rem]" />
      <LocationSelector defaultCountry="GB" defaultLanguage="es" className="w-[28rem]" />
      <LocationSelector defaultCountry="FR" defaultLanguage="fr" className="w-60" />
      <LocationSelector defaultCountry="GB" className="w-52" />
      <LocationSelector disabled className="w-[28rem]" />
    </div>
  ),
}

/** A brand's own fields, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="w-[36rem]"
      style={{
        '--rfr-location-selector-gap': '2rem',
        '--rfr-location-selector-radius': '0px',
        '--rfr-location-selector-height': '3rem',
        '--rfr-location-selector-padding-x': '1rem',
        '--rfr-location-selector-font-size': '1rem',
        '--rfr-location-selector-border': 'hsl(var(--foreground))',
        '--rfr-location-selector-border-width': '2px',
        '--rfr-location-selector-icon-fg': 'hsl(var(--foreground))',
        '--rfr-location-selector-shadow': 'none',
      } as CSSProperties}
    >
      <LocationSelector />
    </div>
  ),
}
