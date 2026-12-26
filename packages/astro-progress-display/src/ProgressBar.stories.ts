import Component from './ProgressBar.astro'

const meta = {
  title: 'Astro/ProgressBar',
  component: Component,
  argTypes: {
    value: { control: 'number' },
    max: { control: 'number' },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    type: { control: 'select', options: ['linear', 'circular'] },
    label: { control: 'text' },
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

export const Circle = {
  args: {
    value: 45,
    type: 'circular',
    label: 'Processing',
  },
}
