import Component from './Separator.astro'

const meta = {
  title: 'Astro/Separator',
  component: Component,
  argTypes: {
    orientation: { control: 'select', options: ['horizontal', 'vertical'] },
    tone: { control: 'select', options: ['default', 'subtle'] },
    label: { control: 'text' },
    decorative: { control: 'boolean' },
    default: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    orientation: 'horizontal',
    tone: 'default',
    label: 'or',
    decorative: true,
  }
}
