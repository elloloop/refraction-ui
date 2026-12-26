import Component from './StatsGrid.astro'

const meta = {
  title: 'Astro/StatsGrid',
  component: Component,
  argTypes: {
    stats: { control: 'object' },
    badges: { control: 'object' },
  },
}

export default meta

export const Default = {
  args: {
    stats: [
      { label: 'Users', value: '1,234', color: 'primary' },
      { label: 'Revenue', value: '$12.4k', color: 'success' },
      { label: 'Errors', value: 23, color: 'destructive' },
    ],
  },
}
