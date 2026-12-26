import Component from './SearchBar.astro'

const meta = {
  title: 'Astro/SearchBar',
  component: Component,
  argTypes: {
    placeholder: { control: 'text' },
    size: { control: 'select', options: ['sm', 'default', 'lg'] },
    loading: { control: 'boolean' },
    debounceMs: { control: 'number' },
    default: { control: 'text' },
  },
}

export default meta

export const Default = {
  args: {
    placeholder: '',
    size: 'default',
    loading: false,
    debounceMs: 0,
    default: '<span>default content</span>',
  }
}
