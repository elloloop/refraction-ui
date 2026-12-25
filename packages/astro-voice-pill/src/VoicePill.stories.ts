import Component from './VoicePill.astro'

const meta = {
  title: 'Astro/VoicePill',
  component: Component,
  argTypes: {
    speaker: { control: 'text' },
    label: { control: 'text' },
    sub: { control: 'text' },
    subtitle: { control: 'text' },
    intensity: { control: { type: 'range', min: 0, max: 1, step: 0.05 } },
    muted: { control: 'boolean' },
    position: { control: 'text' },
    showMuteButton: { control: 'boolean' },
  },
}

export default meta

export const Default = {
  args: {
    speaker: 'ai',
    label: 'Alex',
    sub: 'Listening',
    intensity: 0.6,
    muted: false,
    position: 'inline',
    showMuteButton: true,
  },
}
