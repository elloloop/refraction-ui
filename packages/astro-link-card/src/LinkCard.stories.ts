import Component from './LinkCard.astro'

const meta = {
  title: 'Astro/LinkCard',
  component: Component,
}

export default meta

export const Default = {
  args: {
    href: '#documentation',
    title: 'Documentation',
    description: 'Guides, API references, and examples for getting started.',
    url: 'docs.example.com',
  },
}

export const Disabled = {
  args: { title: 'Billing', description: 'Only the owner can open it.', disabled: true },
}
