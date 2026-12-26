import Component from './SocialAuthButton.astro'

const meta = {
  title: 'Astro/SocialAuthButton',
  component: Component,
  argTypes: {
    provider: { control: 'select', options: ['google', 'github', 'microsoft', 'apple'] },
    lastUsed: { control: 'boolean' },
    loading: { control: 'boolean' },
    loadingLabel: { control: 'text' },
    disabled: { control: 'boolean' },
  },
}

export default meta

export const Default = {
  args: {
    provider: 'google',
    lastUsed: false,
    loading: false,
    disabled: false,
  },
}
