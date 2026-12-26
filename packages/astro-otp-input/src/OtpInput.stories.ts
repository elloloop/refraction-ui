import Component from './OtpInput.astro'

const meta = {
  title: 'Astro/OtpInput',
  component: Component,
  argTypes: {
    length: { control: 'number' },
    value: { control: 'text' },
    autoFocus: { control: 'boolean' },
    type: { control: 'select', options: ['number', 'text'] },
    disabled: { control: 'boolean' },
    size: { control: 'select', options: ['sm', 'default', 'lg'] },
    name: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    length: 6,
    value: '',
    autoFocus: false,
    type: 'number',
    disabled: false,
    size: 'default',
    name: '',
  },
}
