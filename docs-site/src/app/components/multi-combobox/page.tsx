import { MultiComboboxExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const multiComboboxProps = [
  {
    name: 'options',
    type: 'T[]',
    description:
      'Options to offer: `{ value, label, disabled? }`, extendable with your own fields. For async search pass the current results.',
  },
  {
    name: 'value',
    type: 'T[]',
    description: 'Controlled selection (compared by `value`).',
  },
  {
    name: 'defaultValue',
    type: 'T[]',
    description: 'Initial selection for uncontrolled usage.',
  },
  {
    name: 'onValueChange',
    type: '(value: T[]) => void',
    description: 'Called with the next selection.',
  },
  {
    name: 'query',
    type: 'string',
    description: 'Controlled query (the text typed in the field).',
  },
  {
    name: 'onQueryChange',
    type: '(query: string) => void',
    description: 'Called on every query change. Load async options from here.',
  },
  {
    name: 'filter',
    type: '((option: T, query: string) => boolean) | false',
    default: 'label contains query',
    description:
      'Local filter. Pass `false` when `options` are already filtered (e.g. server results).',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'Shows a loading row and sets `aria-busy` on the listbox.',
  },
  {
    name: 'onCreate',
    type: '(query: string) => T | void',
    description:
      'Enables a "Create <query>" item. Return an option to add it; return nothing to handle creation yourself.',
  },
  {
    name: 'max',
    type: 'number',
    description:
      'Maximum number of selected options. Once reached, unselected options are disabled and a note is shown.',
  },
  {
    name: 'renderOptionLeading',
    type: '(option: T) => React.ReactNode',
    description: 'Leading content for each option row, e.g. an avatar.',
  },
  {
    name: 'placeholder',
    type: 'string',
    description: 'Input placeholder.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Disables the input and the chip remove buttons.',
  },
  {
    name: 'name',
    type: 'string',
    description: 'Form field name; renders one hidden input per selected value.',
  },
  {
    name: 'inputId',
    type: 'string',
    description: 'Id for the text input so a `<label htmlFor>` can name it.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'Accessible name for the input and listbox.',
  },
  {
    name: 'aria-labelledby',
    type: 'string',
    description: 'Id(s) of the element(s) naming the input and listbox.',
  },
  {
    name: 'aria-describedby',
    type: 'string',
    description: 'Id(s) of the element(s) describing the input.',
  },
  {
    name: 'aria-invalid',
    type: 'boolean',
    description: 'Draws the outline and the focus ring in the error colour. Say what is wrong in the text `aria-describedby` points to.',
  },
  {
    name: 'messages',
    type: 'Partial<MultiComboboxMessages>',
    description:
      'Override user-facing strings: `remove`, `create`, `loading`, `empty`, `maxReached`, `added`, `removed`, `selectedCount`, `selectedListLabel`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the root element.',
  },
]

const usageCode = `import { useState } from 'react'
import { MultiCombobox } from '@refraction-ui/react'

const people = [
  { value: 'ada', label: 'Ada Lovelace' },
  { value: 'alan', label: 'Alan Turing' },
  { value: 'grace', label: 'Grace Hopper' },
]

export function InvitePeople() {
  const [invited, setInvited] = useState([people[0]])

  return (
    <>
      <label htmlFor="invite">Invite people</label>
      <MultiCombobox
        inputId="invite"
        options={people}
        value={invited}
        onValueChange={setInvited}
        placeholder="Add people…"
      />
    </>
  )
}`

const asyncCode = `const [query, setQuery] = useState('')
// Your own search: it returns options and says whether it is still loading.
const { results, isLoading } = usePeopleSearch(query)

<MultiCombobox
  aria-label="Search people by name or email"
  options={results}
  filter={false}
  loading={isLoading}
  query={query}
  onQueryChange={setQuery}
/>`

const code = (text: string) => <code className="text-xs bg-muted px-1 rounded-sm">{text}</code>

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-multi-combobox-radius: 0;
  --rfr-multi-combobox-height: 3rem;
  --rfr-multi-combobox-padding-x: 1rem;
  --rfr-multi-combobox-chip-radius: 9999px;
  --rfr-multi-combobox-chip-bg: hsl(var(--primary));
  --rfr-multi-combobox-chip-fg: hsl(var(--primary-foreground));
  --rfr-multi-combobox-icon-fg: hsl(var(--primary-foreground));

  /* The list looks like every other menu. */
  --rfr-menu-radius: 0;
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-bg-active: hsl(var(--primary));
  --rfr-menu-item-fg-active: hsl(var(--primary-foreground));
}`

export default function MultiComboboxPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Multi Combobox</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Pick several options from a list you can search. Each one becomes a chip in
          the field, with a button to remove it. Use it to invite people, choose
          reviewers or add labels.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Type to filter, use the arrow keys and Enter to toggle options, and
          Backspace on an empty field to remove the last chip. Use{' '}
          {code('renderOptionLeading')} for an avatar per option.
        </p>
        <MultiComboboxExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Async search</h2>
        <p className="text-sm text-muted-foreground">
          The component never fetches. Listen to {code('onQueryChange')}, load
          results yourself, and pass them back as {code('options')} with{' '}
          {code('loading')} and {code('filter={false}')} so they are shown as given.
        </p>
        <MultiComboboxExamples section="async" />
        <CodeBlock code={asyncCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Create from query</h2>
        <p className="text-sm text-muted-foreground">
          Passing {code('onCreate')} adds a “Create …” item when the query matches
          no existing label. Return the new option to select it.
        </p>
        <MultiComboboxExamples section="creatable" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Maximum</h2>
        <p className="text-sm text-muted-foreground">
          With {code('max')}, unselected options are disabled once the limit is
          reached and a note says so; selected options can still be removed.
        </p>
        <MultiComboboxExamples section="max" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Controlled</h2>
        <p className="text-sm text-muted-foreground">
          Control the selection with {code('value')} and {code('onValueChange')}.
          With {code('name')} the selection is submitted with a form.
        </p>
        <MultiComboboxExamples section="controlled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The input is an ARIA 1.2 {code('role="combobox"')} controlling a{' '}
            {code('role="listbox"')} with {code('aria-multiselectable="true"')}. Focus
            stays in the input; the active option is exposed with{' '}
            {code('aria-activedescendant')}.
          </li>
          <li>
            Keys: ArrowDown / ArrowUp open the list and move (wrapping), Home / End
            jump to the first / last option, Enter toggles the active option, Escape
            closes the list (or clears the query when it is closed), Backspace on an
            empty query removes the last chip. With Shift, Control or Command, the
            arrows, Home and End select and move in the text.
          </li>
          <li>
            Each chip has a remove button named “Remove &lt;label&gt;” with a 44px
            touch target and a visible focus ring.
          </li>
          <li>
            Selection changes, and attempts past the maximum, are announced through a
            polite live region. Selected options show a checkmark as well as{' '}
            {code('aria-selected')}, so selection is not conveyed by colour alone.
          </li>
          <li>
            Name the control with a visible {code('<label htmlFor>')} plus{' '}
            {code('inputId')}, or with {code('aria-label')} /{' '}
            {code('aria-labelledby')}. Animations stop under{' '}
            {code('prefers-reduced-motion')}.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height and type of the field, its chips and its list are custom properties. Each one left out follows the theme;{' '}
          {code('multiComboboxTokens')} lists those of the field, and {code('menuTokens')} those of every list.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={multiComboboxProps} />
      </section>
    </div>
  )
}
