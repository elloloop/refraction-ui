import { ComboboxExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const comboboxProps = [
  {
    name: 'options',
    type: 'ComboboxOption[]',
    description:
      'What can be chosen: `{ value, label, disabled? }` each. A `ComboboxList` without children lists them. With children of your own, give it too: the trigger then knows the name of the chosen one before the list was ever open.',
  },
  {
    name: 'value',
    type: 'string',
    description: 'The chosen value, when you keep it yourself. Goes with `onValueChange`.',
  },
  {
    name: 'defaultValue',
    type: 'string',
    description: 'The value chosen at the start, when the combobox keeps it.',
  },
  {
    name: 'onValueChange',
    type: '(value: string) => void',
    description: 'Called with the value that was chosen.',
  },
  {
    name: 'open / defaultOpen',
    type: 'boolean',
    description: 'Whether the list is open, kept by you or only at the start.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the list opens or closes.',
  },
  {
    name: 'filter',
    type: '(option: ComboboxOption, query: string) => boolean',
    description: 'Whether an option matches what is typed. By default its label has to contain it, in capitals or not. Spaces before and after it do not count.',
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

const triggerProps = [
  {
    name: 'size',
    type: "'sm' | 'default' | 'lg'",
    default: "'default'",
    description: 'Height and text size.',
  },
  {
    name: 'placeholder',
    type: 'string',
    default: "'Select…'",
    description: 'Shown while nothing is chosen.',
  },
  {
    name: 'children',
    type: 'ReactNode',
    description: 'Shown in place of the chosen label, such as a face and a name.',
  },
]

const contentProps = [
  {
    name: 'align',
    type: "'start' | 'center' | 'end'",
    default: "'start'",
    description: 'Horizontal alignment to the trigger or field. Where the text runs from right to left, `start` is the right edge.',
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
    description: 'Render in `document.body`. With `false` the list stays in place in the DOM. Space what is around it with `gap` then: `space-y-*` would add a margin while the list is open.',
  },
]

const itemProps = [
  {
    name: 'value',
    type: 'string',
    description: 'Required. The value this item stands for.',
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
    description: 'Required. The text to show, with the letters that match what is typed marked.',
  },
  {
    name: 'markClassName',
    type: 'string',
    description: 'Extra classes for each mark. The other `HighlightText` props work too.',
  },
]

const usageCode = `import {
  Combobox,
  ComboboxContent,
  ComboboxEmpty,
  ComboboxInput,
  ComboboxList,
  ComboboxTrigger,
} from '@refraction-ui/react'

const cities = [
  { value: 'amsterdam', label: 'Amsterdam' },
  { value: 'barcelona', label: 'Barcelona' },
  { value: 'geneva', label: 'Geneva', disabled: true },
]

export function CityPicker() {
  return (
    <>
      <span id="city-label">City</span>
      <Combobox options={cities} onValueChange={(city) => console.log(city)}>
        <ComboboxTrigger aria-labelledby="city-label" placeholder="Choose a city" />
        <ComboboxContent>
          <ComboboxInput placeholder="Search cities…" />
          <ComboboxList />
          <ComboboxEmpty>No city matches.</ComboboxEmpty>
        </ComboboxContent>
      </Combobox>
    </>
  )
}`

const fieldCode = `<label htmlFor="topic">Topic</label>
<Combobox options={topics}>
  <ComboboxField id="topic" placeholder="Search topics…" />
  <ComboboxContent>
    <ComboboxList>
      {topics.map((topic) => (
        <ComboboxItem key={topic.value} value={topic.value} label={topic.label} className="justify-between gap-4">
          <ComboboxMatch text={topic.label} />
          <span className="text-xs">{topic.books}</span>
        </ComboboxItem>
      ))}
    </ComboboxList>
    <ComboboxEmpty>No topic matches.</ComboboxEmpty>
  </ComboboxContent>
</Combobox>`

const composedCode = `<Combobox options={people} value={person} onValueChange={setPerson}>
  <ComboboxTrigger aria-labelledby="reviewer-label">
    <span className="flex items-center gap-2">
      <Face of={chosen} />
      <span className="truncate">{chosen.label}</span>
    </span>
  </ComboboxTrigger>
  <ComboboxContent>
    <ComboboxInput placeholder="Search people…" />
    <ComboboxList>
      {people.map((person) => (
        <ComboboxItem key={person.value} value={person.value} label={person.label}>
          <Face of={person} />
          <span className="flex-1 truncate">
            <ComboboxMatch text={person.label} />
          </span>
          <span className="text-xs">{person.team}</span>
        </ComboboxItem>
      ))}
    </ComboboxList>
    <ComboboxEmpty>Nobody by that name.</ComboboxEmpty>
  </ComboboxContent>
</Combobox>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-combobox-radius: 0;
  --rfr-combobox-height: 3rem;
  --rfr-combobox-padding-x: 1rem;
  --rfr-combobox-border: hsl(var(--foreground));
  --rfr-combobox-ring: hsl(var(--primary));
  --rfr-combobox-shadow: none;

  /* The list looks like every other menu. */
  --rfr-menu-radius: 0;
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-bg-active: hsl(var(--primary));
  --rfr-menu-item-fg-active: hsl(var(--primary-foreground));
}`

export default function ComboboxPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Combobox</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A select with a search in it, for a list too long to look through. Type a few letters, and only what matches is
          left.
        </p>
      </div>

      <section className="space-y-4">
        <ComboboxExamples section="options" />
        <p className="text-sm text-muted-foreground">
          The arrow keys, Home and End move through the list, Enter chooses and Escape closes. An option that cannot be
          chosen is passed over. With Shift, Ctrl or Command those keys select in what is typed, as in any field.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Field to type in</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">ComboboxField</code> takes the place of the trigger and of the
          search in the list. It shows the chosen label, empties when it is focused, and brings the label back when it is
          left without a choice. <code className="text-xs bg-muted px-1 rounded">ComboboxMatch</code> marks the letters
          that match.
        </p>
        <ComboboxExamples section="field" />
        <CodeBlock code={fieldCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Rows of your own</h2>
        <p className="text-sm text-muted-foreground">
          A <code className="text-xs bg-muted px-1 rounded">ComboboxItem</code> holds anything, and so does the trigger. Its{' '}
          <code className="text-xs bg-muted px-1 rounded">label</code> is what the search looks through.
        </p>
        <ComboboxExamples section="composed" />
        <CodeBlock code={composedCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes and states</h2>
        <p className="text-sm text-muted-foreground">
          The sizes are those of an input, so the two line up in a form. Mark a wrong one with{' '}
          <code className="text-xs bg-muted px-1 rounded">aria-invalid</code>.
        </p>
        <ComboboxExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height, type and shadow of the trigger and the field are custom properties, and so is the
          look of the list. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">comboboxTokens</code> lists those of the trigger and the field, and{' '}
          <code className="text-xs bg-muted px-1 rounded">menuTokens</code> those of every list.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">Combobox</h3>
        <PropsTable props={comboboxProps} />
      </section>

      <section className="space-y-4">
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ComboboxTrigger</h3>
        <PropsTable props={triggerProps} />
      </section>

      <section className="space-y-4">
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ComboboxField</h3>
        <PropsTable props={fieldProps} />
      </section>

      <section className="space-y-4">
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ComboboxContent</h3>
        <PropsTable props={contentProps} />
      </section>

      <section className="space-y-4">
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ComboboxItem</h3>
        <PropsTable props={itemProps} />
      </section>

      <section className="space-y-4">
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ComboboxMatch</h3>
        <PropsTable props={matchProps} />
      </section>
    </div>
  )
}
