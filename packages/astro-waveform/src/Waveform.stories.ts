import Component from './Waveform.astro'

const meta = {
  title: 'Astro/Waveform',
  component: Component,
  argTypes: {
    samples: { control: 'object' },
    intensity: { control: { type: 'range', min: 0, max: 1, step: 0.05 } },
    amplitude: { control: { type: 'range', min: 0, max: 1, step: 0.05 } },
    variant: { control: 'select', options: ['bars', 'line', 'rings'] },
    height: { control: 'number' },
    width: { control: 'text' },
    barCount: { control: 'number' },
    color: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    intensity: 0.8,
    variant: 'bars',
    height: 80,
    barCount: 48,
  },
}
