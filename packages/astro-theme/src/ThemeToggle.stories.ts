import Component from './ThemeToggle.astro'

const meta = {
  title: 'Astro/ThemeToggle',
  component: Component,
  argTypes: {
    variant: { control: 'select', options: ['segmented', 'dropdown'] },
    storageKey: { control: 'text' },
    attribute: { control: 'select', options: ['class', 'data-theme'] },
  },
}

export default meta

export const Default = {
  args: {
    variant: 'segmented',
    storageKey: 'rfr-theme',
    attribute: 'class',
  },
}

export const Dropdown = {
  args: { ...Default.args, variant: 'dropdown' },
}

export const Translated = {
  args: { ...Dropdown.args, labels: { theme: 'Thème', toggle: 'Changer de thème', light: 'Clair', dark: 'Sombre', system: 'Système' } },
}
