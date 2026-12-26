import Component from './Skeleton.astro'

const meta = {
  title: 'Astro/Skeleton',
  component: Component,
  argTypes: {
    shape: { control: 'select', options: ['text', 'circular', 'rectangular', 'rounded'] },
    width: { control: 'number' },
    height: { control: 'number' },
    animate: { control: 'boolean' },
  },
}

export default meta

export const Default = {
  args: {
    shape: 'rounded',
    width: 240,
    height: 96,
    animate: true,
  },
}
