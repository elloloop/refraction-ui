import Component from './BadgeDisplay.astro'

const meta = {
  title: 'Astro/BadgeDisplay',
  component: Component,
  argTypes: {
    badges: { control: 'object' },
  },
}

export default meta

export const Default = {
  args: {
    badges: [
      { name: 'Early Adopter', description: 'Joined in the first month', icon: '🌟', isUnlocked: true },
      { name: 'Top Contributor', description: 'Ten accepted changes', icon: '🏆', isUnlocked: true },
      { name: 'Beta Tester', description: 'Tried a feature early', icon: '🧪', isUnlocked: false },
    ],
  },
}
