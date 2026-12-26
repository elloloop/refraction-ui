import Component from './ShortcutListener.astro'

const meta = {
  title: 'Astro/ShortcutListener',
  component: Component,
}

export default meta

export const Default = {
  args: {
    keys: ['Mod', 'K'],
    enabled: true,
    preventDefault: true
  }
}
