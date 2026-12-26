import Component from './SkipToContent.astro'

const meta = {
  title: 'Astro/SkipToContent',
  component: Component,
  argTypes: {
    targetId: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    default: 'Skip to main content',
    targetId: 'main-content',
  },
}
