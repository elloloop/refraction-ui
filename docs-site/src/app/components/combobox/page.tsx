import { ComboboxExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const comboboxProps = [
  {
    name: 'options',
    type: 'ComboboxOption[]',
    description:
      'Array of `{ value, label, disabled? }`. A `ComboboxList` without children lists them, and the selected label is known before the first opening.',
  },
  {
    name: 'value',
    type: 'string',
    description: 'Controlled selected value. Pair with `onValueChange`.',
  },
  {
    name: 'defaultValue',
    type: 'string',
    description: 'Initial value for uncontrolled usage.',
  },
  {
    name: 'onValueChange',
    type: '(value: string) => void',
    description: 'Called when the selection changes.',
  },
  {
    name: 'open / defaultOpen',
    type: 'boolean',
    description: 'Controlled / uncontrolled open state of the popover.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the popover opens or closes.',
  },
  {
    name: 'filter',
    type: '(option: ComboboxOption, query: string) => boolean',
    description: 'Custom filter predicate. Defaults to case-insensitive label substring match.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Disables the whole combobox.',
  },
]

const fieldProps = [
  {
    name: 'size',
    type: "'sm' | 'default' | 'lg'",
    default: "'default'",
    description: 'Height and text size, the same as those of `ComboboxTrigger`.',
  },
  {
    name: 'placeholder',
    type: 'string',
    default: "'Search…'",
    description: 'Shown while the field is empty.',
  },
  {
    name: 'className',
    type: 'string',
    description:
      'Classes for the box. The ref and every other prop, such as `id`, `aria-label` and `onChange`, go to its input.',
  },
]

const contentProps = [
  {
    name: 'align',
    type: "'start' | 'center' | 'end'",
    default: "'start'",
    description: 'Horizontal alignment to the trigger or field.',
  },
  {
    name: 'sideOffset',
    type: 'number',
    default: '4',
    description: 'Gap between the trigger or field and the list, in px.',
  },
  {
    name: 'portal',
    type: 'boolean',
    default: 'true',
    description: 'Render in `document.body`. With `false` the list stays in place in the DOM.',
  },
]

const itemProps = [
  {
    name: 'value',
    type: 'string',
    description: 'The value this item selects.',
  },
  {
    name: 'label',
    type: 'string',
    description:
      'Text to filter by and to show once selected. Needed when the children are more than plain text.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Shows the item, but it cannot be chosen.',
  },
]

const matchProps = [
  {
    name: 'text',
    type: 'string',
    description: 'The text to show, with the letters that match what is typed marked.',
  },
  {
    name: 'markClassName',
    type: 'string',
    description: 'Extra classes for each mark. The other `HighlightText` props work too.',
  },
]

const fieldCode = `import {
  Combobox,
  ComboboxField,
  ComboboxContent,
  ComboboxList,
  ComboboxItem,
  ComboboxMatch,
  ComboboxEmpty,
} from '@refraction-ui/react'

const topics = [
  { value: 'astronomy', label: 'Astronomy', books: 96 },
  { value: 'cooking', label: 'Cooking', books: 318 },
]

export function TopicPicker() {
  return (
    <>
      <label htmlFor="topic">Topic</label>
      <Combobox options={topics}>
        <ComboboxField id="topic" placeholder="Search topics..." />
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
                <span>{topic.books}</span>
              </ComboboxItem>
            ))}
          </ComboboxList>
          <ComboboxEmpty>No topic matches.</ComboboxEmpty>
        </ComboboxContent>
      </Combobox>
    </>
  )
}`

const usageCode = `import {
  Combobox,
  ComboboxTrigger,
  ComboboxContent,
  ComboboxInput,
  ComboboxList,
  ComboboxEmpty,
} from '@refraction-ui/react'

const options = [
  { value: 'next', label: 'Next.js' },
  { value: 'astro', label: 'Astro' },
]

export function FrameworkPicker() {
  return (
    <Combobox options={options}>
      <ComboboxTrigger aria-label="Framework" placeholder="Select a framework..." />
      <ComboboxContent>
        <ComboboxInput placeholder="Search..." />
        <ComboboxList />
        <ComboboxEmpty>No framework found.</ComboboxEmpty>
      </ComboboxContent>
    </Combobox>
  )
}`

export default function ComboboxPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Combobox</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A searchable select with text-based filtering. Supports both controlled and uncontrolled
          modes, and either an <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">options</code> prop
          or fully composed <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">ComboboxItem</code> children.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Options prop</h2>
        <p className="text-sm text-muted-foreground">
          Pass an <code className="text-xs bg-muted px-1 rounded">options</code> array and items render
          automatically. Disabled options are skipped during keyboard navigation.
        </p>
        <ComboboxExamples section="options" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Field to type in</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">ComboboxField</code> takes the place of the
          trigger and its search input. It shows the selected label, empties for typing when it is
          focused or clicked, and brings the label back when it is left without a choice.{' '}
          <code className="text-xs bg-muted px-1 rounded">ComboboxMatch</code> marks the letters that match.
        </p>
        <ComboboxExamples section="field" />
        <CodeBlock frameworks={{ react: fieldCode, astro: '<!-- Astro implementation pending -->' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Composed items</h2>
        <p className="text-sm text-muted-foreground">
          For full control, compose <code className="text-xs bg-muted px-1 rounded">ComboboxItem</code> children
          inside <code className="text-xs bg-muted px-1 rounded">ComboboxList</code>. This one has{' '}
          <code className="text-xs bg-muted px-1 rounded">portal={'{false}'}</code>: its list stays next to
          the trigger in the DOM, and still opens over the page.
        </p>
        <ComboboxExamples section="composed" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: '<!-- Astro implementation pending -->' }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Combobox props</h2>
        <PropsTable props={comboboxProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ComboboxField props</h2>
        <PropsTable props={fieldProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ComboboxContent props</h2>
        <PropsTable props={contentProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ComboboxItem props</h2>
        <PropsTable props={itemProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ComboboxMatch props</h2>
        <PropsTable props={matchProps} />
      </section>
    </div>
  )
}
