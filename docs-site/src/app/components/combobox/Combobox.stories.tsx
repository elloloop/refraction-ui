import type { Meta, StoryObj } from '@storybook/react'
import { useState } from 'react'
import {
  Combobox,
  ComboboxTrigger,
  ComboboxField,
  ComboboxContent,
  ComboboxInput,
  ComboboxList,
  ComboboxItem,
  ComboboxMatch,
  ComboboxEmpty,
  type ComboboxOption,
} from '@refraction-ui/react-combobox'

const meta: Meta<typeof Combobox> = {
  title: 'Inputs/Combobox',
  component: Combobox,
  args: {},
}
export default meta

type Story = StoryObj<typeof Combobox>

const frameworks: ComboboxOption[] = [
  { value: 'next', label: 'Next.js' },
  { value: 'remix', label: 'Remix' },
  { value: 'astro', label: 'Astro' },
  { value: 'nuxt', label: 'Nuxt' },
  { value: 'svelte', label: 'SvelteKit' },
  { value: 'solid', label: 'SolidStart', disabled: true },
]

const ComboboxOptionsWrapper = (args: any) => {
  const [value, setValue] = useState<string | undefined>(args.value)
  return (
    <div className="max-w-xs space-y-3">
      <Combobox {...args} value={value} onValueChange={setValue}>
        <ComboboxTrigger aria-label="Framework" placeholder="Select a framework..." />
        <ComboboxContent />
      </Combobox>
      <p className="text-xs text-muted-foreground">
        Selected: <code className="bg-muted px-1 rounded">{value ?? 'none'}</code>
      </p>
    </div>
  )
}

export const OptionsProp: Story = {
  args: {
    options: frameworks,
  },
  render: (args) => <ComboboxOptionsWrapper {...args} />,
}

const topics = [
  { value: 'astronomy', label: 'Astronomy', books: 96 },
  { value: 'botany', label: 'Botany', books: 57 },
  { value: 'cooking', label: 'Cooking', books: 318 },
  { value: 'photography', label: 'Photography', books: 112 },
]

export const Field: Story = {
  args: {
    options: topics,
    defaultValue: 'botany',
  },
  render: (args) => (
    <div className="max-w-xs">
      <Combobox {...args}>
        <ComboboxField aria-label="Topic" placeholder="Search topics..." />
        <ComboboxContent>
          <ComboboxList>
            {topics.map((topic) => (
              <ComboboxItem
                key={topic.value}
                value={topic.value}
                label={topic.label}
                className="justify-between gap-4"
              >
                <ComboboxMatch text={topic.label} />
                <span className="text-xs tabular-nums text-muted-foreground">{topic.books}</span>
              </ComboboxItem>
            ))}
          </ComboboxList>
          <ComboboxEmpty>No topic matches.</ComboboxEmpty>
        </ComboboxContent>
      </Combobox>
    </div>
  ),
}

export const Composed: Story = {
  args: {
    defaultValue: 'remix',
  },
  render: (args) => (
    <div className="max-w-xs">
      <Combobox {...args}>
        <ComboboxTrigger aria-label="Framework" placeholder="Select a framework..." />
        <ComboboxContent>
          <ComboboxInput placeholder="Search..." />
          <ComboboxList>
            <ComboboxItem value="next" label="Next.js">Next.js</ComboboxItem>
            <ComboboxItem value="remix" label="Remix">Remix</ComboboxItem>
            <ComboboxItem value="astro" label="Astro">Astro</ComboboxItem>
          </ComboboxList>
          <ComboboxEmpty>No match.</ComboboxEmpty>
        </ComboboxContent>
      </Combobox>
    </div>
  ),
}
