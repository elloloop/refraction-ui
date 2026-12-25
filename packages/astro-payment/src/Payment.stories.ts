import Component from './Payment.astro'

const meta = {
  title: 'Astro/Payment',
  component: Component,
  argTypes: {
    stripeKey: { control: 'text' },
    disabled: { control: 'boolean' },
  },
}

export default meta

export const Default = {
  args: {
    stripeKey: '',
    disabled: false,
  },
}
