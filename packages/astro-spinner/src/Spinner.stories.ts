import Component from './Spinner.astro'

const meta = {
  title: 'Astro/Spinner',
  component: Component,
  argTypes: {
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    label: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    size: 'md',
    label: 'Loading',
  },
}
