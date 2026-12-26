import Component from './ProgressBar.astro'

const meta = {
  title: 'Astro/ProgressBar',
  component: Component,
  argTypes: {
    value: { control: 'number' },
    max: { control: 'number' },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
  },
}

export default meta

export const Default = {
  args: {
    value: 60,
    max: 100,
    size: 'md',
    'aria-label': 'Upload',
  },
}
