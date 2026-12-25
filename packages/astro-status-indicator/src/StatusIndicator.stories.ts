import Component from './StatusIndicator.astro'

const meta = {
  title: 'Astro/StatusIndicator',
  component: Component,
  argTypes: {
    type: { control: 'select', options: ['success', 'error', 'warning', 'info', 'pending', 'neutral'] },
    label: { control: 'text' },
    pulse: { control: 'boolean' },
    showLabel: { control: 'boolean' },
  },
}

export default meta

export const Default = {
  args: {
    type: 'success',
    label: 'All systems normal',
    pulse: false,
    showLabel: true,
  },
}
