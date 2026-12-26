import Component from './Sheet.astro'

const meta = {
  title: 'Astro/Sheet',
  component: Component,
}

export default meta

export const Default = {
  args: {
    default: '<span>Default Slot Content</span>',
    defaultOpen: false,
    modal: false
  }
}
