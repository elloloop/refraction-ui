import Component from './RichEditor.astro'

const meta = {
  title: 'Astro/RichEditor',
  component: Component,
  argTypes: {
    defaultValue: { control: 'text' },
    placeholder: { control: 'text' },
    readOnly: { control: 'boolean' },
    maxLength: { control: 'number' },
    showToolbar: { control: 'boolean' },
    showCount: { control: 'boolean' },
    name: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    defaultValue: '<p>Two loaves, <strong>sliced</strong>.</p>',
    showCount: true,
  },
}
