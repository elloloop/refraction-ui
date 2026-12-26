import type { Meta, StoryObj } from '@storybook/react'
import { useState, type CSSProperties } from 'react'
import { Input } from '@refraction-ui/react-input'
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
  type ComboboxFieldProps,
  type ComboboxOption,
  type ComboboxTriggerProps,
} from '@refraction-ui/react-combobox'
import { OpenList } from './open-list'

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
        Selected: <code className="rounded-sm bg-muted px-1 font-mono">{value ?? 'none'}</code>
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
                <span className="text-xs tabular-nums text-muted-foreground [[data-highlighted]>&]:text-inherit">{topic.books}</span>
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
    options: frameworks,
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

const longText = 'A choice that is much longer than the room there is for it in this field'
const sizes = ['sm', 'default', 'lg'] as const

/** A closed Combobox; what stands in the field is the label of its one option. */
function Closed({
  text,
  typed = false,
  disabled,
  ...field
}: { text?: string; typed?: boolean; disabled?: boolean } & ComboboxTriggerProps & Pick<ComboboxFieldProps, 'size'>) {
  return (
    <Combobox options={[{ value: 'one', label: text ?? 'An option' }]} defaultValue={text ? 'one' : undefined} disabled={disabled}>
      {typed ? (
        <ComboboxField size={field.size} placeholder={field.placeholder} aria-label={field['aria-label']} aria-invalid={field['aria-invalid']} />
      ) : (
        <ComboboxTrigger {...field} />
      )}
      <ComboboxContent />
    </Combobox>
  )
}

/** Every size beside an Input, every state of both fields, and the panel open. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-8">
      <div className="w-60 pb-64">
        <Combobox options={frameworks} defaultValue="astro" defaultOpen>
          <ComboboxTrigger aria-label="Framework" />
          <ComboboxContent portal={false} />
        </Combobox>
      </div>
      {sizes.map((size) => (
        <div key={size} className="grid grid-cols-4 gap-4">
          <Input size={size} aria-label="An input beside it" defaultValue="An input beside it" />
          <Closed size={size} aria-label="Empty" placeholder="Select a city…" />
          <Closed size={size} aria-label="Chosen" text="Barcelona" />
          <Closed size={size} aria-label="Long choice" text={longText} />
          <Closed size={size} aria-label="Invalid" aria-invalid placeholder="Required" />
          <Closed size={size} aria-label="Disabled" disabled text="Barcelona" />
          <Closed typed size={size} aria-label="To type in" placeholder="Search cities…" />
          <Closed typed size={size} aria-label="To type in, chosen" text="Barcelona" />
          <Closed typed size={size} aria-label="To type in, long" text={longText} />
          <Closed typed size={size} aria-label="To type in, invalid" aria-invalid placeholder="Required" />
          <Closed typed size={size} aria-label="To type in, disabled" disabled text="Barcelona" />
        </div>
      ))}
      <div className="grid grid-cols-4 items-start gap-4">
        <OpenList
          label="Cities"
          search={{ placeholder: 'Search cities…' }}
          options={['Amsterdam', 'Barcelona', 'Copenhagen', { label: 'Dublin', disabled: true }]}
          chosen="Barcelona"
          highlighted="Amsterdam"
        />
        <OpenList
          label="Topics"
          options={topics.map(({ label, books }) => ({
            label,
            end: <span className="text-xs tabular-nums text-muted-foreground [[data-highlighted]>&]:text-inherit">{books}</span>,
          }))}
          chosen="Botany"
          highlighted="Botany"
        />
        <OpenList label="Nothing" search={{ placeholder: 'Search cities…', text: 'Atlantis' }} options={[]} empty="No city matches." />
        <OpenList
          label="Long rows"
          search={{ placeholder: longText }}
          options={[longText, 'Amsterdam', 'Barcelona', 'Copenhagen', 'Dublin', 'Edinburgh', 'Florence']}
          chosen={longText}
          style={{ maxHeight: '12rem' }}
        />
      </div>
    </div>
  ),
}

/** A brand's own combobox, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="flex w-[36rem] items-start gap-3"
      style={{
        '--rfr-combobox-radius': '1.5rem',
        '--rfr-combobox-height': '3rem',
        '--rfr-combobox-padding-x': '1.25rem',
        '--rfr-combobox-bg': 'hsl(var(--muted))',
        '--rfr-combobox-border': 'transparent',
        '--rfr-combobox-shadow': 'none',
        '--rfr-menu-radius': '1.5rem',
        '--rfr-menu-padding-x': '0.5rem',
        '--rfr-menu-padding-y': '0.5rem',
        '--rfr-menu-item-height': '2.5rem',
        '--rfr-menu-item-padding-x': '0.75rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--primary))',
        '--rfr-menu-item-fg-active': 'hsl(var(--primary-foreground))',
      } as CSSProperties}
    >
      <div className="w-1/2">
        <Closed aria-label="City" text="Barcelona" />
      </div>
      <OpenList
        label="Cities"
        search={{ placeholder: 'Search cities…' }}
        options={['Amsterdam', 'Barcelona', 'Copenhagen']}
        chosen="Barcelona"
        highlighted="Amsterdam"
        className="w-1/2"
      />
    </div>
  ),
}
