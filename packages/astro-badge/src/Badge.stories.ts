import Badge from './Badge.astro'

const meta = {
  title: 'Astro/Badge',
  component: Badge,
}

export default meta

export const Default = {
  args: {
    default: 'In review',
    variant: 'default',
    size: 'md'
  }
}
