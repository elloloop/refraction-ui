import Component from './PresenceIndicator.astro'

const meta = {
  title: 'Astro/PresenceIndicator',
  component: Component,
  argTypes: {
    status: { control: 'select', options: ['online', 'away', 'busy', 'dnd', 'offline'] },
    showLabel: { control: 'boolean' },
    label: { control: 'text' },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
  },
}

export default meta

export const Default = {
  args: {
    status: 'online',
    showLabel: true,
    size: 'md',
  },
}
