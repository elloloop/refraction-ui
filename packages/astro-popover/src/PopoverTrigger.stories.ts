import Component from './PopoverTrigger.astro'

const meta = {
  title: 'Astro/PopoverTrigger',
  component: Component,
  argTypes: {
    asChild: { control: 'boolean' },
    default: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    default: '<span>default content</span>',
  }
}
